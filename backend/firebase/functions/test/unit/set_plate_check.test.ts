import { describe, expect, it, vi } from 'vitest';
import type { Ctx } from '../../src/core/context.js';
import { SetPlateCheckInput } from '../../src/modules/claims/schemas.js';
import { handleSetPlateCheck } from '../../src/modules/claims/setPlateCheck.js';

function createMockDb(claimData: Record<string, unknown> | null) {
  const txUpdates: Array<Record<string, unknown>> = [];
  const txSets: Array<Record<string, unknown>> = [];
  const auditWrites: Array<Record<string, unknown>> = [];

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
            id: claimId,
            collection: (sub: string) => ({
              doc: () => ({ id: `${sub}_1` }),
            }),
          }),
        };
      }
      throw new Error(`Unexpected collection ${name}`);
    },
    runTransaction: vi.fn(async (cb: (tx: unknown) => Promise<void>) => {
      const tx = {
        get: async () => ({
          exists: claimData !== null,
          data: () => claimData,
        }),
        update: (_ref: unknown, data: Record<string, unknown>) => {
          txUpdates.push(data);
        },
        set: (_ref: unknown, data: Record<string, unknown>) => {
          txSets.push(data);
        },
      };
      await cb(tx);
    }),
  };

  return { db, txUpdates, txSets, auditWrites };
}

describe('setPlateCheck (S8.4)', () => {
  it('validates strict Zod schema', () => {
    expect(
      SetPlateCheckInput.safeParse({ claimId: 'clm_1', result: 'match' })
        .success,
    ).toBe(true);
    expect(
      SetPlateCheckInput.safeParse({ claimId: 'clm_1', result: 'mismatch' })
        .success,
    ).toBe(true);
    expect(
      SetPlateCheckInput.safeParse({ claimId: 'clm_1', result: 'unknown' })
        .success,
    ).toBe(false);
    expect(
      SetPlateCheckInput.safeParse({
        claimId: 'clm_1',
        result: 'match',
        score: 0.99,
      }).success,
    ).toBe(false);
  });

  it('rejects admin and driver roles', async () => {
    const { db } = createMockDb({ insurerId: 'ins_atlas' });
    const adminCtx = {
      uid: 'adm_1',
      role: 'admin',
      claims: { insurerId: 'ins_atlas' },
      db: db as unknown as Ctx['db'],
      clock: { now: () => new Date('2026-12-07T10:00:00.000Z') },
      input: { claimId: 'clm_1', result: 'match' },
    } as unknown as Ctx;

    await expect(handleSetPlateCheck(adminCtx)).rejects.toThrow(
      /Only adjusters/,
    );

    const driverCtx = { ...adminCtx, role: 'driver' } as unknown as Ctx;
    await expect(handleSetPlateCheck(driverCtx)).rejects.toThrow(
      /Only adjusters/,
    );
  });

  it('rejects tenant mismatch and missing claims', async () => {
    const { db: mismatchDb } = createMockDb({ insurerId: 'ins_beta' });
    const ctx = {
      uid: 'adj_1',
      role: 'adjuster',
      claims: { insurerId: 'ins_atlas' },
      db: mismatchDb as unknown as Ctx['db'],
      clock: { now: () => new Date('2026-12-07T10:00:00.000Z') },
      input: { claimId: 'clm_1', result: 'match' },
    } as unknown as Ctx;

    await expect(handleSetPlateCheck(ctx)).rejects.toThrow(/Tenant mismatch/);

    const { db: missingDb } = createMockDb(null);
    await expect(
      handleSetPlateCheck({
        ...ctx,
        db: missingDb as unknown as Ctx['db'],
      } as unknown as Ctx),
    ).rejects.toThrow(/not found/);
  });

  it('updates claims.plateCheck, writes plate_check event and plate.check audit', async () => {
    const { db, txUpdates, txSets, auditWrites } = createMockDb({
      insurerId: 'ins_atlas',
    });
    const ctx = {
      uid: 'adj_1',
      role: 'adjuster',
      claims: { insurerId: 'ins_atlas' },
      db: db as unknown as Ctx['db'],
      clock: { now: () => new Date('2026-12-07T10:00:00.000Z') },
      input: { claimId: 'clm_1', result: 'mismatch' },
    } as unknown as Ctx;

    const res = await handleSetPlateCheck(ctx);
    expect(res.claimId).toBe('clm_1');
    expect(res.plateCheck.result).toBe('mismatch');
    expect(res.plateCheck.by).toBe('adj_1');

    expect(txUpdates).toHaveLength(1);
    expect((txUpdates[0].plateCheck as Record<string, unknown>).result).toBe(
      'mismatch',
    );
    expect(txSets).toHaveLength(1);
    expect(txSets[0].type).toBe('plate_check');
    expect((txSets[0].payload as Record<string, unknown>).result).toBe(
      'mismatch',
    );
    expect(auditWrites).toHaveLength(1);
    expect(auditWrites[0].action).toBe('plate.check');
  });
});
