import { describe, expect, it, vi } from 'vitest';
import type { Ctx } from '../../src/core/context.js';
import {
  handleGetEvidenceUrls,
  type SignedUrlBucketLike,
} from '../../src/modules/evidence/getEvidenceUrls.js';
import { GetEvidenceUrlsInput } from '../../src/modules/evidence/schemas.js';

function createMockContext(opts: {
  uid: string;
  role: 'driver' | 'adjuster' | 'admin' | 'tow_driver';
  insurerId?: string;
  claim?: Record<string, unknown> | null;
  evidenceDocs?: Record<string, Record<string, unknown>>;
  input: unknown;
}) {
  const auditWrites: Array<Record<string, unknown>> = [];
  const evidenceDocs = opts.evidenceDocs ?? {};

  const db = {
    collection: (name: string) => {
      if (name === 'auditLogs') {
        return {
          add: async (data: Record<string, unknown>) => {
            auditWrites.push(data);
            return { id: 'aud_1' };
          },
        };
      }
      if (name === 'claims') {
        return {
          doc: (claimId: string) => ({
            get: async () => ({
              exists: opts.claim !== null,
              id: claimId,
              data: () => opts.claim,
            }),
            collection: (sub: string) => ({
              doc: (eid: string) => ({
                id: eid,
                path: `claims/${claimId}/${sub}/${eid}`,
                get: async () => ({
                  exists: Boolean(evidenceDocs[eid]),
                  id: eid,
                  data: () => evidenceDocs[eid],
                }),
              }),
            }),
          }),
        };
      }
      throw new Error(`Unexpected collection ${name}`);
    },
    getAll: async (
      ...refs: Array<{ id: string; get: () => Promise<unknown> }>
    ) => Promise.all(refs.map((r) => r.get())),
  };

  const ctx = {
    uid: opts.uid,
    role: opts.role,
    claims: { role: opts.role, insurerId: opts.insurerId },
    db: db as unknown as Ctx['db'],
    clock: { now: () => new Date('2026-12-06T12:00:00.000Z') },
    input: opts.input,
  } as unknown as Ctx;

  return { ctx, auditWrites };
}

describe('getEvidenceUrls (S7.2)', () => {
  it('validates strict Zod schema (max 20 evidenceIds, rejects unknown keys)', () => {
    expect(
      GetEvidenceUrlsInput.safeParse({
        claimId: 'clm_1',
        evidenceIds: Array.from({ length: 21 }, (_, i) => `ev_${i}`),
      }).success,
    ).toBe(false);

    expect(
      GetEvidenceUrlsInput.safeParse({
        claimId: 'clm_1',
        evidenceIds: ['ev_1'],
        extraField: true,
      }).success,
    ).toBe(false);

    expect(
      GetEvidenceUrlsInput.safeParse({
        claimId: 'clm_1',
        evidenceIds: ['ev_1', 'ev_2'],
      }).success,
    ).toBe(true);
  });

  it('denies unrelated driver and cross-insurer staff/admin', async () => {
    const bucket: SignedUrlBucketLike = {
      name: 'demo-accitrack.appspot.com',
      file: () => ({
        getSignedUrl: async () => ['https://signed.example/file'],
      }),
    };

    const { ctx: otherDriverCtx } = createMockContext({
      uid: 'drv_other',
      role: 'driver',
      claim: { driverUid: 'drv_owner', insurerId: 'ins_atlas' },
      input: { claimId: 'clm_1', evidenceIds: ['ev_1'] },
    });

    await expect(
      handleGetEvidenceUrls(otherDriverCtx, { bucket, isEmulator: true }),
    ).rejects.toThrow(/own claims/i);

    const { ctx: otherAdminCtx } = createMockContext({
      uid: 'adm_saa',
      role: 'admin',
      insurerId: 'ins_saa',
      claim: { driverUid: 'drv_owner', insurerId: 'ins_atlas' },
      input: { claimId: 'clm_1', evidenceIds: ['ev_1'] },
    });

    await expect(
      handleGetEvidenceUrls(otherAdminCtx, { bucket, isEmulator: true }),
    ).rejects.toThrow(/Tenant mismatch/i);
  });

  it('returns emulator media URLs in emulator mode and writes evidence.view audit', async () => {
    const bucket: SignedUrlBucketLike = {
      name: 'demo-accitrack.appspot.com',
      file: () => ({
        getSignedUrl: async () => ['https://unused'],
      }),
    };

    const { ctx, auditWrites } = createMockContext({
      uid: 'drv_owner',
      role: 'driver',
      claim: { driverUid: 'drv_owner', insurerId: 'ins_atlas' },
      evidenceDocs: {
        ev_1: {
          storagePath: 'claims/clm_1/evidence/ev_1.webp',
          thumbPath: 'claims/clm_1/evidence/ev_1_thumb.webp',
        },
        ev_2: {
          storagePath: 'claims/clm_1/evidence/ev_2.webp',
          thumbPath: 'claims/clm_1/evidence/ev_2_thumb.webp',
        },
      },
      input: { claimId: 'clm_1', evidenceIds: ['ev_1', 'ev_2'] },
    });

    const res = await handleGetEvidenceUrls(ctx, { bucket, isEmulator: true });

    expect(res.expiresInSeconds).toBe(600);
    expect(res.urls.ev_1.url).toBe(
      'http://localhost:9199/v0/b/demo-accitrack.appspot.com/o/claims%2Fclm_1%2Fevidence%2Fev_1.webp?alt=media',
    );
    expect(res.urls.ev_1.thumbUrl).toBe(
      'http://localhost:9199/v0/b/demo-accitrack.appspot.com/o/claims%2Fclm_1%2Fevidence%2Fev_1_thumb.webp?alt=media',
    );
    expect(res.urls.ev_1.expiresAt).toBe('2026-12-06T12:10:00.000Z');
    expect(res.urls.ev_2.url).toContain('ev_2.webp');
    expect(auditWrites).toHaveLength(1);
    expect(auditWrites[0].action).toBe('evidence.view');
    expect(auditWrites[0].entityId).toBe('clm_1');
  });

  it('issues 10-minute V4 signed URLs in non-emulator environments with identical shape', async () => {
    const getSignedUrl = vi.fn(async () => ['https://storage.googleapis.com/v4/signed']);
    const bucket: SignedUrlBucketLike = {
      name: 'accitrack-prod.appspot.com',
      file: () => ({ getSignedUrl }),
    };

    const { ctx } = createMockContext({
      uid: 'adj_atlas',
      role: 'adjuster',
      insurerId: 'ins_atlas',
      claim: { driverUid: 'drv_owner', insurerId: 'ins_atlas' },
      evidenceDocs: {
        ev_1: {
          storagePath: 'claims/clm_1/evidence/ev_1.webp',
          thumbPath: 'claims/clm_1/evidence/ev_1_thumb.webp',
        },
      },
      input: { claimId: 'clm_1', evidenceIds: ['ev_1'] },
    });

    const res = await handleGetEvidenceUrls(ctx, { bucket, isEmulator: false });

    expect(res.expiresInSeconds).toBe(600);
    expect(res.urls.ev_1.url).toBe('https://storage.googleapis.com/v4/signed');
    expect(res.urls.ev_1.thumbUrl).toBe(
      'https://storage.googleapis.com/v4/signed',
    );
    expect(getSignedUrl).toHaveBeenCalledTimes(2);
    expect(getSignedUrl).toHaveBeenCalledWith({
      action: 'read',
      expires: new Date('2026-12-06T12:10:00.000Z').getTime(),
      version: 'v4',
    });
  });

  it('allows same-insurer admin and writes evidence.view audit (S8.4)', async () => {
    const bucket: SignedUrlBucketLike = {
      name: 'demo-accitrack.appspot.com',
      file: () => ({
        getSignedUrl: async () => ['https://unused'],
      }),
    };

    const { ctx, auditWrites } = createMockContext({
      uid: 'adm_atlas',
      role: 'admin',
      insurerId: 'ins_atlas',
      claim: { driverUid: 'drv_owner', insurerId: 'ins_atlas' },
      evidenceDocs: {
        ev_1: {
          storagePath: 'claims/clm_1/evidence/ev_1.webp',
          thumbPath: 'claims/clm_1/evidence/ev_1_thumb.webp',
        },
      },
      input: { claimId: 'clm_1', evidenceIds: ['ev_1'] },
    });

    const res = await handleGetEvidenceUrls(ctx, { bucket, isEmulator: true });
    expect(Object.keys(res.urls)).toEqual(['ev_1']);
    expect(auditWrites).toHaveLength(1);
    expect(auditWrites[0].action).toBe('evidence.view');
    expect(auditWrites[0].actorRole).toBe('admin');
  });
});
