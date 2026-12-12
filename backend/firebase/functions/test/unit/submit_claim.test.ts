import { readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import type { Ctx } from '../../src/core/context.js';
import type { JobQueue } from '../../src/core/jobQueue.js';
import {
  composeMiddleware,
  resetEntitlementCache,
  withAuth,
  withEntitlement,
  withIdempotency,
  withRateLimit,
  withValidation,
} from '../../src/core/middleware/chain.js';
import { SubmitClaimInput } from '../../src/modules/claims/schemas.js';
import {
  handleSubmitClaim,
  type StorageBucketLike,
  type StorageFileLike,
} from '../../src/modules/claims/submitClaim.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

const claimFormJson = JSON.parse(
  readFileSync(
    resolve(
      __dirname,
      '../../../../../apps/mobile/assets/forms/claim_form.v1.json',
    ),
    'utf8',
  ),
);

function createMockDb(initialDocs: Record<string, Record<string, unknown>> = {}) {
  const store = new Map<string, Record<string, unknown>>(
    Object.entries(initialDocs).map(([k, v]) => [k, { ...v }]),
  );
  let autoIdCounter = 1;

  function makeDocRef(path: string): any {
    return {
      id: path.split('/').pop(),
      path,
      collection(sub: string) {
        return makeCollectionRef(`${path}/${sub}`);
      },
      async get() {
        const data = store.get(path);
        return {
          exists: data !== undefined,
          data: () => (data ? { ...data } : undefined),
        };
      },
      async set(val: Record<string, unknown>, opts?: { merge?: boolean }) {
        if (opts?.merge && store.has(path)) {
          store.set(path, { ...store.get(path)!, ...val });
        } else {
          store.set(path, { ...val });
        }
      },
      async update(val: Record<string, unknown>) {
        if (!store.has(path)) {
          throw new Error(`Document missing at ${path}`);
        }
        store.set(path, { ...store.get(path)!, ...val });
      },
      async delete() {
        store.delete(path);
      },
    };
  }

  function makeCollectionRef(prefix: string): any {
    return {
      doc(id?: string) {
        const docId = id ?? `auto_${autoIdCounter++}`;
        return makeDocRef(`${prefix}/${docId}`);
      },
      async add(val: Record<string, unknown>) {
        const docId = `auto_${autoIdCounter++}`;
        const p = `${prefix}/${docId}`;
        store.set(p, { ...val });
        return makeDocRef(p);
      },
    };
  }

  const db: any = {
    collection: (name: string) => makeCollectionRef(name),
    runTransaction: async (fn: (tx: any) => Promise<unknown>) => {
      const tx = {
        get: async (ref: any) => ref.get(),
        set: (ref: any, val: any, opts?: any) => {
          void ref.set(val, opts);
        },
        update: (ref: any, val: any) => {
          void ref.update(val);
        },
      };
      return fn(tx);
    },
  };

  return { db, store };
}

function makeFakeBucket(opts: { sha256?: string; size?: number; contentType?: string } = {}) {
  const files = new Map<string, { data: Record<string, unknown> }>();
  const sha = opts.sha256 ?? 'b'.repeat(64);
  const size = opts.size ?? 1024;
  const contentType = opts.contentType ?? 'image/webp';
  const deletedPaths: string[] = [];
  const copiedPaths: string[] = [];

  const fileFor = (path: string): StorageFileLike => ({
    async exists() {
      return [path.startsWith('staging/') || files.has(path)];
    },
    async getMetadata() {
      return [
        {
          size,
          contentType,
          metadata: { sha256: sha },
        },
      ];
    },
    async copy(destination: any) {
      copiedPaths.push(String(destination.__path ?? 'dest'));
      files.set(String(destination.__path ?? 'dest'), { data: {} });
    },
    async delete() {
      deletedPaths.push(path);
      files.delete(path);
    },
  });

  const bucket: StorageBucketLike = {
    file(path: string) {
      const f = fileFor(path) as any;
      f.__path = path;
      return f;
    },
  };

  return { bucket, deletedPaths, copiedPaths };
}

function makeValidPayload(uid = 'usr_driver_01') {
  const mkEv = (evidenceId: string, slotKey: string, type: string) => ({
    evidenceId,
    slotKey,
    type,
    stagingPath: `staging/${uid}/${evidenceId}.webp`,
    thumbStagingPath: `staging/${uid}/${evidenceId}_thumb.webp`,
    sha256: 'b'.repeat(64),
    originalSha256: 'a'.repeat(64),
    width: 1600,
    height: 1200,
    sizeBytes: 120_000,
    capturedAt: '2026-06-15T13:00:00.000Z',
    gps: { lat: 36.7538, lng: 3.0588, accuracyM: 10 },
  });

  return {
    clientRequestId: 'aaaaaaaa-bbbb-4ccc-8ddd-eeeeeeeeeeee',
    schemaId: 'claim_default',
    schemaVersion: 1,
    vehicleId: 'veh_01',
    answers: {
      vehicle: 'veh_01',
      party_side: 'A',
      accident_at: '2026-06-15 13:00',
      accident_location: { lat: 36.7538, lng: 3.0588, address: 'Algiers' },
      other_damage: false,
      insured_name: 'Karim Benali',
      insured_address: '12 Rue Didouche Mourad',
      insured_phone: '0550123456',
      insurer_name: 'Assurances Atlas',
      policy_number: 'POL-2026-01',
      certificate_valid_from: '2026-01-01',
      certificate_valid_to: '2026-12-31',
      driver_is_insured: true,
      licence_number: 'LIC-16-9988',
      licence_issued_on: '2020-05-10',
      licence_issued_wilaya: '16',
      licence_category: 'B',
      driver_birth_date: '1992-03-14',
      driver_habitual: true,
      driver_lives_with_insured: true,
      no_other_vehicle: true,
      circumstances: ['1'],
      vehicle_kind: 'car',
      gendarmerie_report: false,
      police_report: false,
      injuries: false,
      garage_place: 'Algiers',
      inspection_place: 'Atlas Bab Ezzouar',
      inspection_at: '2026-06-16 10:00',
      inspection_phone: '0550123456',
      vehicle_stolen: false,
      vehicle_pledged: false,
      heavy_vehicle: false,
      towing_other: false,
      additional_notes: '  Kept verbatim!  ',
      declaration_accepted: true,
      signature: {
        v: 1,
        w: 320,
        h: 180,
        strokes: [[[10, 20], [50, 40]]],
      },
    },
    groups: {},
    evidence: [
      mkEv('11111111-1111-4111-8111-111111111111', 'plate_closeup', 'plate'),
      mkEv('11111111-1111-4111-8111-111111111112', 'scene_photos', 'scene'),
      mkEv('11111111-1111-4111-8111-111111111113', 'scene_photos', 'scene'),
      mkEv('11111111-1111-4111-8111-111111111114', 'damage_photos', 'damage'),
      mkEv('11111111-1111-4111-8111-111111111115', 'damage_photos', 'damage'),
      mkEv('11111111-1111-4111-8111-111111111116', 'constat_front', 'constat'),
      mkEv('11111111-1111-4111-8111-111111111117', 'constat_back', 'constat'),
    ],
    declaration: {
      acceptedAt: '2026-06-15T14:29:00.000Z',
      textVersion: 'v1',
    },
  };
}

describe('submitClaim & Production Middleware (S6.5)', () => {
  beforeEach(() => {
    resetEntitlementCache();
    vi.clearAllMocks();
  });

  it('allocates ACC-YYYY-NNNNNN, writes light claim + sections + evidence + event, cleans staging, and is idempotent', async () => {
    const fixedNow = new Date('2026-06-15T14:30:00.000Z');
    const { db, store } = createMockDb({
      'config/app': { subscriptionEnforcement: 'soft' },
      'users/usr_driver_01': { displayName: 'Karim Benali', role: 'driver' },
      'insurers/ins_atlas': {
        name: 'Assurances Atlas',
        declarationDeadlineDays: 7,
      },
      'vehicles/veh_01': {
        ownerUid: 'usr_driver_01',
        insurerId: 'ins_atlas',
        branchId: 'br_atlas_01',
        plate: '12345-116-16',
        make: 'Renault',
        model: 'Clio',
        year: 2021,
        policyNumber: 'POL-2026-01',
        verificationStatus: 'unverified',
      },
      'formSchemas/claim_default': { currentVersion: 1, status: 'active' },
      'formSchemas/claim_default/versions/1': {
        status: 'active',
        schema: claimFormJson,
      },
    });

    const { bucket, deletedPaths, copiedPaths } = makeFakeBucket();
    const enqueuedVerify: string[] = [];
    const jobQueue: JobQueue = {
      enqueueVerifyEvidence: async (p) => {
        enqueuedVerify.push(p.evidenceId);
      },
      enqueueNotification: vi.fn().mockResolvedValue(undefined),
    };

    const payload = makeValidPayload();
    const pipeline = composeMiddleware(
      [
        withAuth(['driver']),
        withRateLimit('submitClaim', { limit: 5, windowSec: 3600 }),
        withEntitlement('claims'),
        withValidation(SubmitClaimInput),
        withIdempotency(),
      ],
      (c) => handleSubmitClaim(c, { bucket, jobQueue }),
    );

    const ctx1: Ctx = {
      req: { data: payload } as any,
      uid: 'usr_driver_01',
      role: 'driver',
      claims: { role: 'driver' },
      db,
      clock: { now: () => fixedNow },
    };

    const res1 = (await pipeline(ctx1)) as Record<string, unknown>;
    expect(res1.claimNumber).toBe('ACC-2026-000001');
    expect(res1.status).toBe('submitted');

    const claimId = String(res1.claimId);
    expect(store.get(`claims/${claimId}`)?.claimNumber).toBe('ACC-2026-000001');
    expect(store.get(`claims/${claimId}/sections/answers`)?.notes).toBe('  Kept verbatim!  ');
    expect(copiedPaths).toHaveLength(14); // 7 main + 7 thumb
    expect(deletedPaths).toHaveLength(14);
    expect(enqueuedVerify).toHaveLength(7);

    // Repeat call with identical clientRequestId returns cached result (idempotent!).
    const ctx2: Ctx = {
      req: { data: payload } as any,
      uid: 'usr_driver_01',
      role: 'driver',
      claims: { role: 'driver' },
      db,
      clock: { now: () => fixedNow },
    };
    const res2 = (await pipeline(ctx2)) as Record<string, unknown>;
    expect(res2).toEqual(res1);
    expect(copiedPaths).toHaveLength(14);
    expect(store.get('counters/claims_2026')?.seq).toBe(1);
  });

  it('rejects unentitled driver only in hard mode (off/soft pass)', async () => {
    const fixedNow = new Date('2026-06-15T14:30:00.000Z');
    const { db, store } = createMockDb({
      'config/app': { subscriptionEnforcement: 'hard' },
    });

    const mw = withEntitlement('claims')(async () => ({ ok: true }));
    const ctx: Ctx = {
      req: {} as any,
      uid: 'usr_driver_01',
      role: 'driver',
      claims: {},
      db,
      clock: { now: () => fixedNow },
    };

    await expect(mw(ctx)).rejects.toMatchObject({
      code: 'failed-precondition',
      details: { code: 'entitlement_required', feature: 'claims' },
    });

    // Grant active subscription with claims entitlement -> succeeds.
    store.set('users/usr_driver_01/subscription/current', {
      status: 'active',
      validUntil: new Date('2026-12-31T00:00:00Z'),
      entitlements: { features: ['claims'] },
    });
    await expect(mw(ctx)).resolves.toEqual({ ok: true });
  });

  it('rejects staging hash mismatch and outdated pinned schemas', async () => {
    const fixedNow = new Date('2026-06-15T14:30:00.000Z');
    const { db, store } = createMockDb({
      'vehicles/veh_01': { ownerUid: 'usr_driver_01', insurerId: 'ins_atlas' },
      'formSchemas/claim_default/versions/1': {
        status: 'retired',
        schema: claimFormJson,
      },
    });
    const ctx: Ctx = {
      req: {} as any,
      uid: 'usr_driver_01',
      role: 'driver',
      claims: {},
      db,
      clock: { now: () => fixedNow },
      input: makeValidPayload(),
    };

    const { bucket } = makeFakeBucket({ sha256: 'f'.repeat(64) });
    await expect(handleSubmitClaim(ctx, { bucket })).rejects.toMatchObject({
      code: 'failed-precondition',
      details: { code: 'schema_outdated' },
    });

    store.set('formSchemas/claim_default/versions/1', {
      status: 'active',
      schema: claimFormJson,
    });

    await expect(handleSubmitClaim(ctx, { bucket })).rejects.toMatchObject({
      code: 'failed-precondition',
      details: { code: 'evidence_hash_mismatch' },
    });
  });
});
