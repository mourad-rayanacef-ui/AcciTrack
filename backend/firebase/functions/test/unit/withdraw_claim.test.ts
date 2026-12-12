import { describe, expect, it } from 'vitest';
import { SystemClock, type Ctx } from '../../src/core/context.js';
import { handleWithdrawClaim } from '../../src/modules/claims/withdrawClaim.js';

function createMockDb(initialClaim: Record<string, unknown> | null) {
  const claim = initialClaim ? { ...initialClaim } : null;
  const events: Array<Record<string, unknown>> = [];
  const audits: Array<Record<string, unknown>> = [];

  const claimDocRef = {
    get: async () => ({
      exists: claim !== null,
      id: 'clm_1',
      data: () => (claim ? { ...claim } : undefined),
    }),
    collection: (sub: string) => {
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
          doc: () => ({ __kind: 'audit' }),
          add: async (data: Record<string, unknown>) => {
            audits.push(data);
            return { id: `aud_${audits.length}` };
          },
        };
      }
      throw new Error(`Unexpected collection ${name}`);
    },
    runTransaction: async (
      fn: (tx: {
        get: typeof claimDocRef.get;
        update: (ref: unknown, data: Record<string, unknown>) => void;
        set: (ref: unknown, data: Record<string, unknown>) => void;
      }) => Promise<void>,
    ) => {
      const tx = {
        get: claimDocRef.get,
        update: (_ref: unknown, data: Record<string, unknown>) => {
          if (claim) Object.assign(claim, data);
        },
        set: (ref: unknown, data: Record<string, unknown>) => {
          const kind = (ref as { __kind?: string }).__kind;
          if (kind === 'event') events.push(data);
          if (kind === 'audit') audits.push(data);
        },
      };
      await fn(tx);
    },
  };

  return {
    db: db as unknown as FirebaseFirestore.Firestore,
    getClaim: () => claim,
    events,
    audits,
  };
}

function makeCtx(
  db: FirebaseFirestore.Firestore,
  input: Record<string, unknown>,
  uid = 'drv_1',
): Ctx {
  return {
    req: {} as Ctx['req'],
    uid,
    role: 'driver',
    claims: { role: 'driver', insurerId: 'ins_a' },
    db,
    clock: new SystemClock(),
    input,
  };
}

describe('withdrawClaim (S7.6)', () => {
  it.each(['submitted', 'awaiting_review', 'under_review', 'requires_info'])(
    'withdraws open claim from %s with reason, event, and audit log',
    async (status) => {
      const mock = createMockDb({ driverUid: 'drv_1', status });
      const res = await handleWithdrawClaim(
        makeCtx(mock.db, {
          claimId: 'clm_1',
          reason: 'Settled directly with the other driver',
        }),
      );

      expect(res).toEqual({ claimId: 'clm_1', status: 'withdrawn', changed: true });
      expect(mock.getClaim()?.status).toBe('withdrawn');
      expect(mock.getClaim()?.withdrawReason).toBe(
        'Settled directly with the other driver',
      );
      expect(mock.events).toHaveLength(1);
      expect(mock.events[0]?.type).toBe('claim_withdrawn');
      expect(mock.events[0]?.from).toBe(status);
      expect(mock.events[0]?.to).toBe('withdrawn');
      expect(mock.events[0]?.payload).toEqual({
        reason: 'Settled directly with the other driver',
      });
      expect(mock.audits).toHaveLength(1);
      expect(mock.audits[0]?.action).toBe('claim.withdraw');
      expect(mock.audits[0]?.outcome).toBe('ok');
    },
  );

  it('returns changed: false idempotently if already withdrawn', async () => {
    const mock = createMockDb({ driverUid: 'drv_1', status: 'withdrawn' });
    const res = await handleWithdrawClaim(makeCtx(mock.db, { claimId: 'clm_1' }));

    expect(res).toEqual({
      claimId: 'clm_1',
      status: 'withdrawn',
      changed: false,
    });
    expect(mock.events).toHaveLength(0);
  });

  it.each(['decided', 'closed'])(
    'rejects withdrawal from %s with failed-precondition',
    async (status) => {
      const mock = createMockDb({ driverUid: 'drv_1', status });
      await expect(
        handleWithdrawClaim(makeCtx(mock.db, { claimId: 'clm_1' })),
      ).rejects.toMatchObject({ code: 'failed-precondition' });
      expect(mock.events).toHaveLength(0);
    },
  );

  it('rejects non-owner with permission-denied and denied audit log', async () => {
    const mock = createMockDb({ driverUid: 'drv_other', status: 'submitted' });
    await expect(
      handleWithdrawClaim(makeCtx(mock.db, { claimId: 'clm_1' })),
    ).rejects.toMatchObject({ code: 'permission-denied' });
    expect(mock.audits).toHaveLength(1);
    expect(mock.audits[0]?.outcome).toBe('denied');
  });

  it('throws not-found when claim does not exist', async () => {
    const mock = createMockDb(null);
    await expect(
      handleWithdrawClaim(makeCtx(mock.db, { claimId: 'missing' })),
    ).rejects.toMatchObject({ code: 'not-found' });
  });
});
