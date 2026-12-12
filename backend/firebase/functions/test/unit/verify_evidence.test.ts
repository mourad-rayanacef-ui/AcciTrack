import { createHash } from 'node:crypto';
import { Readable } from 'node:stream';
import { describe, expect, it } from 'vitest';
import {
  verifyEvidenceTaskHandler,
  type ReadableStorageBucketLike,
} from '../../src/modules/evidence/verifyEvidenceJob.js';
import { applyClaimTransition } from '../../src/modules/claims/transitionEngine.js';

function createStatefulMockDb(initialDocs: Record<string, Record<string, unknown>>) {
  const store = new Map<string, Record<string, unknown>>(
    Object.entries(initialDocs).map(([k, v]) => [k, { ...v }]),
  );
  let seq = 1;

  const makeDocRef = (path: string): any => ({
    id: path.split('/').pop(),
    path,
    collection: (sub: string) => makeCollectionRef(`${path}/${sub}`),
    async get() {
      const val = store.get(path);
      return {
        exists: val !== undefined,
        data: () => (val ? { ...val } : undefined),
      };
    },
    async set(val: Record<string, unknown>, opts?: { merge?: boolean }) {
      store.set(
        path,
        opts?.merge && store.has(path)
          ? { ...store.get(path)!, ...val }
          : { ...val },
      );
    },
    async update(val: Record<string, unknown>) {
      if (!store.has(path)) throw new Error(`Missing ${path}`);
      store.set(path, { ...store.get(path)!, ...val });
    },
  });

  const makeCollectionRef = (prefix: string): any => ({
    doc: (id?: string) => makeDocRef(`${prefix}/${id ?? `id_${seq++}`}`),
    async add(val: Record<string, unknown>) {
      const id = `auto_${seq++}`;
      const ref = makeDocRef(`${prefix}/${id}`);
      store.set(`${prefix}/${id}`, { ...val });
      return ref;
    },
    async get() {
      const docs = Array.from(store.entries())
        .filter(([k]) => {
          if (!k.startsWith(`${prefix}/`)) return false;
          const rest = k.slice(prefix.length + 1);
          return !rest.includes('/');
        })
        .map(([k, v]) => ({
          id: k.split('/').pop(),
          data: () => ({ ...v }),
        }));
      return { docs };
    },
  });

  const db: any = {
    collection: (name: string) => makeCollectionRef(name),
    runTransaction: async (fn: (tx: any) => Promise<unknown>) => {
      const tx = {
        get: async (ref: any) => ref.get(),
        set: (ref: any, val: any, opts?: any) => ref.set(val, opts),
        update: (ref: any, val: any) => ref.update(val),
      };
      return fn(tx);
    },
  };

  return { db, store };
}

function makeByteBucket(files: Record<string, Uint8Array>): ReadableStorageBucketLike {
  return {
    file(path: string) {
      return {
        createReadStream() {
          const bytes = files[path];
          if (!bytes) {
            return new Readable({
              read() {
                this.destroy(new Error(`Missing ${path}`));
              },
            });
          }
          return Readable.from(Buffer.from(bytes));
        },
      };
    },
  };
}

describe('verifyEvidenceJob & transitionEngine (S6.6)', () => {
  it('verifies hashes, waits until all evidence checked, then transitions submitted -> awaiting_review', async () => {
    const bytes1 = Uint8Array.from([1, 2, 3, 4]);
    const bytes2 = Uint8Array.from([5, 6, 7, 8]);
    const sha1 = createHash('sha256').update(bytes1).digest('hex');
    const sha2 = createHash('sha256').update(bytes2).digest('hex');

    const { db, store } = createStatefulMockDb({
      'claims/clm_1': { status: 'submitted', driverUid: 'usr_1' },
      'claims/clm_1/evidence/ev_1': {
        storagePath: 'claims/clm_1/evidence/ev_1.webp',
        sha256: sha1,
        integrity: { status: 'pending' },
      },
      'claims/clm_1/evidence/ev_2': {
        storagePath: 'claims/clm_1/evidence/ev_2.webp',
        sha256: sha2,
        integrity: { status: 'pending' },
      },
    });

    const bucket = makeByteBucket({
      'claims/clm_1/evidence/ev_1.webp': bytes1,
      'claims/clm_1/evidence/ev_2.webp': bytes2,
    });

    const r1 = await verifyEvidenceTaskHandler(
      {
        claimId: 'clm_1',
        evidenceId: 'ev_1',
        storagePath: 'claims/clm_1/evidence/ev_1.webp',
        expectedSha256: sha1,
      },
      { db, bucket },
    );
    expect(r1.status).toBe('ok');
    expect(r1.transitionedToAwaitingReview).toBe(false);
    expect(store.get('claims/clm_1')?.status).toBe('submitted');

    const r2 = await verifyEvidenceTaskHandler(
      {
        claimId: 'clm_1',
        evidenceId: 'ev_2',
        storagePath: 'claims/clm_1/evidence/ev_2.webp',
        expectedSha256: sha2,
      },
      { db, bucket },
    );
    expect(r2.status).toBe('ok');
    expect(r2.transitionedToAwaitingReview).toBe(true);
    expect(store.get('claims/clm_1')?.status).toBe('awaiting_review');
  });

  it('flags hash mismatch with event + badge without auto-rejecting', async () => {
    const corruptedBytes = Uint8Array.from([9, 9, 9]);
    const expectedSha = createHash('sha256')
      .update(Uint8Array.from([1, 2, 3]))
      .digest('hex');

    const { db, store } = createStatefulMockDb({
      'claims/clm_2': { status: 'submitted', driverUid: 'usr_1' },
      'claims/clm_2/evidence/ev_bad': {
        storagePath: 'claims/clm_2/evidence/ev_bad.webp',
        sha256: expectedSha,
        integrity: { status: 'pending' },
      },
    });

    const bucket = makeByteBucket({
      'claims/clm_2/evidence/ev_bad.webp': corruptedBytes,
    });

    const res = await verifyEvidenceTaskHandler(
      {
        claimId: 'clm_2',
        evidenceId: 'ev_bad',
        storagePath: 'claims/clm_2/evidence/ev_bad.webp',
        expectedSha256: expectedSha,
      },
      { db, bucket },
    );

    expect(res.status).toBe('mismatch');
    expect(res.transitionedToAwaitingReview).toBe(true);
    expect(store.get('claims/clm_2')?.status).toBe('awaiting_review');
    expect(store.get('claims/clm_2')?.hasIntegrityMismatch).toBe(true);
    expect(
      (store.get('claims/clm_2/evidence/ev_bad')?.integrity as any)?.status,
    ).toBe('mismatch');
  });

  it('transitionEngine rejects illegal transitions', async () => {
    const { db } = createStatefulMockDb({
      'claims/clm_3': { status: 'submitted' },
    });

    await expect(
      applyClaimTransition(db, {
        claimId: 'clm_3',
        to: 'approved',
        actorUid: 'adj_1',
        actorRole: 'adjuster',
        guards: { office_visit_scheduled: true },
      }),
    ).rejects.toMatchObject({
      code: 'failed-precondition',
      details: { code: 'illegal_transition' },
    });
  });
});
