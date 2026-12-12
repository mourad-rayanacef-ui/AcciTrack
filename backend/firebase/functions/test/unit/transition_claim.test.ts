import { describe, expect, it, vi } from 'vitest';
import type { Ctx } from '../../src/core/context.js';
import type { JobQueue } from '../../src/core/jobQueue.js';
import { TransitionClaimInput } from '../../src/modules/claims/schemas.js';
import { handleTransitionClaim } from '../../src/modules/claims/transitionClaim.js';

function createMockClaimDb(initialClaim: Record<string, unknown> | null) {
  const claim = initialClaim ? { ...initialClaim } : null;
  const events: Array<Record<string, unknown>> = [];
  const audits: Array<Record<string, unknown>> = [];
  const infoItems: Record<string, Record<string, unknown>> = {};

  const claimDocRef = {
    id: 'clm_1',
    collection: (sub: string) => {
      if (sub === 'events') {
        return { doc: () => ({ __kind: 'event' }) };
      }
      if (sub === 'infoResponses') {
        return {
          doc: (id: string) => ({ __kind: 'info', id }),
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
      if (name === 'users') {
        return {
          doc: () => ({
            get: async () => ({
              exists: true,
              data: () => ({ displayName: 'Samir Mansouri' }),
            }),
          }),
        };
      }
      if (name === 'auditLogs') {
        return { doc: () => ({ __kind: 'audit' }) };
      }
      throw new Error(`Unexpected collection ${name}`);
    },
    runTransaction: async (fn: (tx: unknown) => Promise<void>) => {
      const tx = {
        get: async () => ({
          exists: claim !== null,
          id: 'clm_1',
          data: () => (claim ? { ...claim } : undefined),
        }),
        update: (_ref: unknown, data: Record<string, unknown>) => {
          if (claim) Object.assign(claim, data);
        },
        set: (ref: unknown, data: Record<string, unknown>) => {
          const r = ref as { __kind?: string; id?: string };
          if (r.__kind === 'event') events.push(data);
          if (r.__kind === 'audit') audits.push(data);
          if (r.__kind === 'info' && r.id) infoItems[r.id] = data;
        },
      };
      await fn(tx);
    },
  };

  return {
    db: db as unknown as Ctx['db'],
    getClaim: () => claim,
    events,
    audits,
    infoItems,
  };
}

function makeCtx(
  db: Ctx['db'],
  input: unknown,
  opts: { uid?: string; role?: Ctx['role']; insurerId?: string } = {},
): Ctx {
  const role = opts.role ?? 'adjuster';
  return {
    req: {} as Ctx['req'],
    uid: opts.uid ?? 'adj_1',
    role,
    claims: {
      role,
      insurerId: opts.insurerId ?? 'ins_atlas',
    },
    db,
    clock: { now: () => new Date('2026-12-07T12:00:00.000Z') },
    input,
  };
}

function makeJobQueue() {
  const enqueueNotification = vi.fn(async () => {});
  const jobQueue = {
    enqueueVerifyEvidence: vi.fn(async () => {}),
    enqueueNotification,
  } as unknown as JobQueue;
  return { jobQueue, enqueueNotification };
}

describe('transitionClaim (S8.5)', () => {
  it('enforces strict Zod schemas for all actions', () => {
    expect(
      TransitionClaimInput.safeParse({
        action: 'assign',
        claimId: 'clm_1',
      }).success,
    ).toBe(true);

    expect(
      TransitionClaimInput.safeParse({
        action: 'reject',
        claimId: 'clm_1',
        reasonCode: 'plate_mismatch',
        note: 'Too short',
      }).success,
    ).toBe(false);

    expect(
      TransitionClaimInput.safeParse({
        action: 'requestInfo',
        claimId: 'clm_1',
        items: [],
      }).success,
    ).toBe(false);

    expect(
      TransitionClaimInput.safeParse({
        action: 'approve',
        claimId: 'clm_1',
        officeVisit: {
          branchId: 'br_atlas_01',
          windowStart: '2026-12-10T09:00:00.000Z',
          windowEnd: '2026-12-10T12:00:00.000Z',
          documents: ['Signed paper constat'],
        },
        approvedAmountDzd: 85000.5, // float must fail
      }).success,
    ).toBe(false);

    expect(
      TransitionClaimInput.safeParse({
        action: 'close',
        claimId: 'clm_1',
        extra: true,
      }).success,
    ).toBe(false);
  });

  it('rejects admin, driver, and tenant mismatch', async () => {
    const { db } = createMockClaimDb({
      insurerId: 'ins_atlas',
      driverUid: 'drv_1',
      status: 'awaiting_review',
    });
    const { jobQueue } = makeJobQueue();

    await expect(
      handleTransitionClaim(
        makeCtx(db, { action: 'assign', claimId: 'clm_1' }, { role: 'admin' }),
        { jobQueue },
      ),
    ).rejects.toThrow(/Only adjusters/);

    await expect(
      handleTransitionClaim(
        makeCtx(db, { action: 'assign', claimId: 'clm_1' }, { role: 'driver' }),
        { jobQueue },
      ),
    ).rejects.toThrow(/Only adjusters/);

    await expect(
      handleTransitionClaim(
        makeCtx(
          db,
          { action: 'assign', claimId: 'clm_1' },
          { insurerId: 'ins_beta' },
        ),
        { jobQueue },
      ),
    ).rejects.toThrow(/Tenant mismatch/);
  });

  it('assign transitions awaiting_review -> under_review and refuses double assign', async () => {
    const mock = createMockClaimDb({
      insurerId: 'ins_atlas',
      driverUid: 'drv_1',
      claimNumber: 'ACC-2026-000101',
      status: 'awaiting_review',
    });
    const { jobQueue, enqueueNotification } = makeJobQueue();

    const res = await handleTransitionClaim(
      makeCtx(mock.db, { action: 'assign', claimId: 'clm_1' }),
      { jobQueue },
    );

    expect(res.to).toBe('under_review');
    expect(res.assignedAdjusterUid).toBe('adj_1');
    expect(res.assignedAdjusterName).toBe('Samir Mansouri');
    expect(mock.getClaim()?.status).toBe('under_review');
    expect(mock.events).toHaveLength(1);
    expect(mock.audits).toHaveLength(1);
    expect(mock.audits[0].action).toBe('claim.transition.assign');
    expect(enqueueNotification).toHaveBeenCalledWith(
      expect.objectContaining({
        uid: 'drv_1',
        type: 'status_changed',
      }),
    );

    // Second adjuster cannot re-assign the same claim.
    await expect(
      handleTransitionClaim(
        makeCtx(mock.db, { action: 'assign', claimId: 'clm_1' }, { uid: 'adj_2' }),
        { jobQueue },
      ),
    ).rejects.toThrow(/already been taken/);
  });

  it('requestInfo stores items, sets infoRequest, and enqueues info_requested', async () => {
    const mock = createMockClaimDb({
      insurerId: 'ins_atlas',
      driverUid: 'drv_1',
      claimNumber: 'ACC-2026-000101',
      status: 'under_review',
      assignedAdjusterUid: 'adj_1',
    });
    const { jobQueue, enqueueNotification } = makeJobQueue();

    const res = await handleTransitionClaim(
      makeCtx(mock.db, {
        action: 'requestInfo',
        claimId: 'clm_1',
        items: [
          { type: 'text', label: 'Clarify impact speed' },
          { type: 'photo', label: 'Close-up of other plate' },
        ],
        message: 'Please provide these details.',
      }),
      { jobQueue },
    );

    expect(res.to).toBe('requires_info');
    expect((mock.getClaim()?.infoRequest as Record<string, unknown>).status).toBe(
      'open',
    );
    expect(
      (mock.getClaim()?.infoRequest as Record<string, unknown>).itemCount,
    ).toBe(2);
    expect(Object.keys(mock.infoItems)).toEqual(['item_1', 'item_2']);
    expect(mock.infoItems.item_2.type).toBe('photo');
    expect(enqueueNotification).toHaveBeenCalledWith(
      expect.objectContaining({
        uid: 'drv_1',
        type: 'info_requested',
        deepLink: 'accitrack://claims/clm_1/respond',
      }),
    );
  });

  it('reject records reasonCode and note >= 10 chars and notifies driver', async () => {
    const mock = createMockClaimDb({
      insurerId: 'ins_atlas',
      driverUid: 'drv_1',
      claimNumber: 'ACC-2026-000101',
      status: 'under_review',
    });
    const { jobQueue, enqueueNotification } = makeJobQueue();

    const res = await handleTransitionClaim(
      makeCtx(mock.db, {
        action: 'reject',
        claimId: 'clm_1',
        reasonCode: 'plate_mismatch',
        note: 'The photo plate does not match the registered vehicle.',
      }),
      { jobQueue },
    );

    expect(res.to).toBe('rejected');
    expect((mock.getClaim()?.decision as Record<string, unknown>).reasonCode).toBe(
      'plate_mismatch',
    );
    expect(enqueueNotification).toHaveBeenCalledWith(
      expect.objectContaining({ type: 'status_changed' }),
    );
  });

  it('approve schedules officeVisit, records optional integer note, and closes', async () => {
    const mock = createMockClaimDb({
      insurerId: 'ins_atlas',
      driverUid: 'drv_1',
      claimNumber: 'ACC-2026-000101',
      status: 'under_review',
    });
    const { jobQueue, enqueueNotification } = makeJobQueue();

    const approveRes = await handleTransitionClaim(
      makeCtx(mock.db, {
        action: 'approve',
        claimId: 'clm_1',
        officeVisit: {
          branchId: 'br_atlas_01',
          windowStart: '2026-12-10T09:00:00.000Z',
          windowEnd: '2026-12-10T12:00:00.000Z',
          documents: ['Signed paper constat', 'Driving licence'],
          instructions: 'Counter 3',
        },
        approvedAmountDzd: 85000,
      }),
      { jobQueue },
    );

    expect(approveRes.to).toBe('approved');
    expect(
      (mock.getClaim()?.decision as Record<string, unknown>).approvedAmountDzd,
    ).toBe(85000);
    expect(
      (mock.getClaim()?.officeVisit as Record<string, unknown>).status,
    ).toBe('scheduled');
    expect(enqueueNotification).toHaveBeenCalledWith(
      expect.objectContaining({
        type: 'visit_scheduled',
        deepLink: 'accitrack://claims/clm_1/visit',
      }),
    );

    const closeRes = await handleTransitionClaim(
      makeCtx(mock.db, { action: 'close', claimId: 'clm_1' }),
      { jobQueue },
    );
    expect(closeRes.to).toBe('closed');
  });

  it.each([
    ['submitted', 'assign'],
    ['under_review', 'assign'],
    ['awaiting_review', 'requestInfo'],
    ['awaiting_review', 'reject'],
    ['awaiting_review', 'approve'],
    ['awaiting_review', 'close'],
    ['requires_info', 'approve'],
    ['requires_info', 'reject'],
    ['approved', 'reject'],
    ['rejected', 'close'],
    ['closed', 'approve'],
  ] as const)(
    'refuses illegal transition from %s via action %s',
    async (status, action) => {
      const mock = createMockClaimDb({
        insurerId: 'ins_atlas',
        driverUid: 'drv_1',
        status,
      });
      const { jobQueue } = makeJobQueue();
      const payload =
        action === 'assign'
          ? { action: 'assign', claimId: 'clm_1' }
          : action === 'requestInfo'
            ? {
                action: 'requestInfo',
                claimId: 'clm_1',
                items: [{ type: 'text', label: 'Details' }],
              }
            : action === 'reject'
              ? {
                  action: 'reject',
                  claimId: 'clm_1',
                  reasonCode: 'other',
                  note: 'Valid length rejection note',
                }
              : action === 'approve'
                ? {
                    action: 'approve',
                    claimId: 'clm_1',
                    officeVisit: {
                      branchId: 'br_atlas_01',
                      windowStart: '2026-12-10T09:00:00.000Z',
                      windowEnd: '2026-12-10T12:00:00.000Z',
                      documents: ['Constat'],
                    },
                  }
                : { action: 'close', claimId: 'clm_1' };

      await expect(
        handleTransitionClaim(makeCtx(mock.db, payload), { jobQueue }),
      ).rejects.toThrow();
    },
  );
});
