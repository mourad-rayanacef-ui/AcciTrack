import { describe, it, expect } from 'vitest';
import { z } from 'zod';
import {
  withAuth,
  withValidation,
  composeMiddleware,
} from '../../src/core/middleware/chain.js';
import type { Ctx } from '../../src/core/context.js';
import { SystemClock } from '../../src/core/context.js';

function createMockCtx(overrides?: Partial<Ctx>): Ctx {
  return {
    req: { data: {} } as any,
    uid: 'user_123',
    role: 'driver',
    claims: {},
    db: {} as any,
    clock: new SystemClock(),
    ...overrides,
  };
}

describe('Middleware Chain', () => {
  it('withAuth allows request with permitted role', async () => {
    const ctx = createMockCtx({ role: 'driver' });
    const mw = withAuth(['driver', 'adjuster']);
    const handler = async (c: Ctx) => ({ success: true, uid: c.uid });

    const wrapped = mw(handler);
    const result = await wrapped(ctx);

    expect(result).toEqual({ success: true, uid: 'user_123' });
  });

  it('withAuth rejects request with forbidden role', async () => {
    const ctx = createMockCtx({ role: 'admin' });
    const mw = withAuth(['driver']);
    const handler = async () => ({ success: true });

    const wrapped = mw(handler);
    await expect(wrapped(ctx)).rejects.toThrow('Role "admin" is not authorized');
  });

  it('withAuth rejects request without uid', async () => {
    const ctx = createMockCtx({ uid: '' });
    const mw = withAuth(['driver']);
    const handler = async () => ({ success: true });

    const wrapped = mw(handler);
    await expect(wrapped(ctx)).rejects.toThrow('User must be signed in.');
  });

  it('withValidation parses valid input', async () => {
    const schema = z.object({
      plate: z.string().min(5),
      year: z.number().int(),
    });

    const ctx = createMockCtx({
      req: { data: { plate: '12345-123-16', year: 2022 } } as any,
    });

    const mw = withValidation(schema);
    const handler = async (c: Ctx) => c.input;

    const wrapped = mw(handler);
    const result = await wrapped(ctx);

    expect(result).toEqual({ plate: '12345-123-16', year: 2022 });
  });

  it('withValidation rejects invalid input', async () => {
    const schema = z.object({
      plate: z.string().min(5),
    });

    const ctx = createMockCtx({
      req: { data: { plate: '12' } } as any,
    });

    const mw = withValidation(schema);
    const handler = async (c: Ctx) => c.input;

    const wrapped = mw(handler);
    await expect(wrapped(ctx)).rejects.toThrow('Validation failed.');
  });

  it('composeMiddleware chains multiple middlewares in order', async () => {
    const executionOrder: string[] = [];

    const mw1 = (next: any) => async (c: Ctx) => {
      executionOrder.push('mw1-before');
      const res = await next(c);
      executionOrder.push('mw1-after');
      return res;
    };

    const mw2 = (next: any) => async (c: Ctx) => {
      executionOrder.push('mw2-before');
      const res = await next(c);
      executionOrder.push('mw2-after');
      return res;
    };

    const handler = async () => {
      executionOrder.push('handler');
      return 'ok';
    };

    const pipeline = composeMiddleware([mw1, mw2], handler);
    const result = await pipeline(createMockCtx());

    expect(result).toBe('ok');
    expect(executionOrder).toEqual([
      'mw1-before',
      'mw2-before',
      'handler',
      'mw2-after',
      'mw1-after',
    ]);
  });
});
