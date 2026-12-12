import { describe, expect, it, vi } from 'vitest';
import type { Ctx } from '../../src/core/context.js';
import type { JobQueue } from '../../src/core/jobQueue.js';
import { handleAddEvidenceToClaim } from '../../src/modules/claims/addEvidenceToClaim.js';
import type { StorageBucketLike } from '../../src/modules/claims/evidenceStaging.js';
import { AddEvidenceToClaimInput } from '../../src/modules/claims/schemas.js';

function createMockStagingBucket(sha256: string): StorageBucketLike {
  const copied: Array<{ path: string; opts: unknown }> = [];
  const deleted: string[] = [];
  return {
    file: (path: string) => ({
      exists: async () => [path.startsWith('staging/')],
      getMetadata: async () => [
        {
          size: 4096,
          contentType: 'image/webp',
          metadata: { sha256 },
        },
      ],
      copy: async (dest, opts) => {
        copied.push({ path, opts });
        void dest;
      },
      delete: async () => {
        deleted.push(path);
      },
    }),
  };
}

function createMockDb(claimData: Record<string, unknown> | null) {
  const evidenceWrites: Array<{ id: string; data: Record<string, unknown> }> = [];
  const claimUpdates: Array<Record<string, unknown>> = [];
  const eventWrites: Array<Record<string, unknown>> = [];
  const auditWrites: Array<Record<string, unknown>> = [];

  const claimDocRef = {
    get: async () => ({
      exists: claimData !== null,
      id: 'clm_1',
      data: () => claimData,
    }),
    collection: (sub: string) => {
      if (sub === 'evidence') {
        return {
          doc: (id: string) => ({ __kind: 'evidence', id }),
        };
      }
      if (sub === 'events') {
        return {
          doc: () => ({ __kind: 'event' }),
        };
      }
      throw new Error(`Unexpected subcollection ${sub}`);
    },
  };

  const db = {
    collection: (name: string) => {
      if (name === 'claims') {
        return { doc: () => claimDocRef };
      }
      if (name === 'auditLogs') {
        return {
          add: async (data: Record<string, unknown>) => {
            auditWrites.push(data);
            return { id: 'aud_1' };
          },
        };
      }
      throw new Error(`Unexpected collection ${name}`);
    },
    runTransaction: async (fn: (tx: unknown) => Promise<unknown>) => {
      const tx = {
        get: async () => ({
          exists: claimData !== null,
          id: 'clm_1',
          data: () => claimData,
        }),
        set: (ref: { __kind?: string; id?: string }, data: Record<string, unknown>) => {
          if (ref.__kind === 'evidence') {
            evidenceWrites.push({ id: ref.id ?? '', data });
          } else if (ref.__kind === 'event') {
            eventWrites.push(data);
          }
        },
        update: (_ref: unknown, data: Record<string, unknown>) => {
          claimUpdates.push(data);
        },
      };
      return fn(tx);
    },
  };

  return { db, evidenceWrites, claimUpdates, eventWrites, auditWrites };
}

const VALID_SHA = 'a'.repeat(64);
const VALID_EVIDENCE = {
  evidenceId: '11111111-1111-4111-8111-111111111111',
  slotKey: 'added_later',
  type: 'document' as const,
  stagingPath: 'staging/drv_1/11111111-1111-4111-8111-111111111111.webp',
  thumbStagingPath:
    'staging/drv_1/11111111-1111-4111-8111-111111111111_thumb.webp',
  sha256: VALID_SHA,
  originalSha256: 'b'.repeat(64),
  width: 1200,
  height: 1600,
  sizeBytes: 4096,
  capturedAt: '2026-12-06T11:55:00.000Z',
  gps: { lat: 36.75, lng: 3.05, accuracyM: 5 },
};

describe('addEvidenceToClaim (S7.3)', () => {
  it('validates strict Zod schema', () => {
    expect(
      AddEvidenceToClaimInput.safeParse({
        clientRequestId: '22222222-2222-4222-8222-222222222222',
        claimId: 'clm_1',
        evidence: [VALID_EVIDENCE],
        notes: 'Garage invoice',
      }).success,
    ).toBe(true);

    expect(
      AddEvidenceToClaimInput.safeParse({
        clientRequestId: '22222222-2222-4222-8222-222222222222',
        claimId: 'clm_1',
        evidence: [],
      }).success,
    ).toBe(false);
  });

  it('rejects closed, rejected, approved, or withdrawn claims', async () => {
    for (const status of ['closed', 'rejected', 'approved', 'withdrawn']) {
      const { db } = createMockDb({
        driverUid: 'drv_1',
        status,
        claimNumber: 'ACC-2026-000001',
      });
      const ctx = {
        uid: 'drv_1',
        role: 'driver',
        db: db as unknown as Ctx['db'],
        input: {
          clientRequestId: '22222222-2222-4222-8222-222222222222',
          claimId: 'clm_1',
          evidence: [VALID_EVIDENCE],
        },
      } as unknown as Ctx;

      await expect(
        handleAddEvidenceToClaim(ctx, {
          bucket: createMockStagingBucket(VALID_SHA),
        }),
      ).rejects.toThrow(/Cannot add evidence/i);
    }
  });

  it('copies staging files, marks addedLater:true, writes evidence_added event & verifies', async () => {
    const { db, evidenceWrites, claimUpdates, eventWrites, auditWrites } =
      createMockDb({
        driverUid: 'drv_1',
        status: 'under_review',
        claimNumber: 'ACC-2026-000001',
        assignedAdjusterUid: 'adj_1',
      });

    const enqueueVerifyEvidence = vi.fn(async () => {});
    const enqueueNotification = vi.fn(async () => {});
    const jobQueue: JobQueue = {
      enqueueVerifyEvidence,
      enqueueNotification,
    };

    const ctx = {
      uid: 'drv_1',
      role: 'driver',
      db: db as unknown as Ctx['db'],
      input: {
        clientRequestId: '22222222-2222-4222-8222-222222222222',
        claimId: 'clm_1',
        evidence: [VALID_EVIDENCE],
        notes: 'Repair invoice',
      },
    } as unknown as Ctx;

    const res = await handleAddEvidenceToClaim(ctx, {
      bucket: createMockStagingBucket(VALID_SHA),
      jobQueue,
    });

    expect(res.addedCount).toBe(1);
    expect(evidenceWrites).toHaveLength(1);
    expect(evidenceWrites[0].data.addedLater).toBe(true);
    expect(evidenceWrites[0].data.notes).toBe('Repair invoice');
    expect(claimUpdates).toHaveLength(1);
    expect(eventWrites).toHaveLength(1);
    expect(eventWrites[0].type).toBe('evidence_added');
    expect(enqueueVerifyEvidence).toHaveBeenCalledTimes(1);
    expect(enqueueNotification).toHaveBeenCalledWith(
      expect.objectContaining({
        uid: 'adj_1',
        type: 'evidence_added',
      }),
    );
    expect(auditWrites[0].action).toBe('claim.add_evidence');
  });
});
