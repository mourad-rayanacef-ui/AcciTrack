import { FieldValue, Timestamp } from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';
import { logger } from 'firebase-functions/v2';
import type { Ctx, Handler, Middleware, Role } from '../context.js';
import type { ZodSchema } from 'zod';

export type EntitlementMode = 'off' | 'soft' | 'hard';

const CONFIG_CACHE_TTL_MS = 60_000;
let cachedEntitlementMode: { mode: EntitlementMode; expiresAt: number } | null = null;

export function resetEntitlementCache(): void {
  cachedEntitlementMode = null;
}

export function withAuth(allowedRoles: Role[]): Middleware {
  return (next: Handler) => async (ctx: Ctx) => {
    if (!ctx.uid) {
      throw new HttpsError('unauthenticated', 'User must be signed in.');
    }
    if (!allowedRoles.includes(ctx.role)) {
      throw new HttpsError(
        'permission-denied',
        `Role "${ctx.role}" is not authorized for this operation.`,
      );
    }
    return next(ctx);
  };
}

export function withValidation<T>(schema: ZodSchema<T>): Middleware {
  return (next: Handler) => async (ctx: Ctx) => {
    const rawInput = ctx.input !== undefined ? ctx.input : ctx.req.data;
    const result = schema.safeParse(rawInput);
    if (!result.success) {
      const flattened = result.error.flatten();
      throw new HttpsError(
        'invalid-argument',
        'Validation failed.',
        {
          code: 'validation_failed',
          fields: flattened.fieldErrors,
          formErrors: flattened.formErrors,
        },
      );
    }
    ctx.input = result.data;
    return next(ctx);
  };
}

const rateLimitBuckets = new Map<string, number[]>();

export function resetRateLimits(): void {
  rateLimitBuckets.clear();
}

function hasFirestoreCollection(ctx: Ctx): boolean {
  return (
    Boolean(ctx.db) &&
    typeof ctx.db.collection === 'function' &&
    typeof ctx.db.runTransaction === 'function'
  );
}

export function withRateLimit(
  action: string,
  opts: { limit: number; windowSec: number },
): Middleware {
  return (next: Handler) => async (ctx: Ctx) => {
    const identifier = ctx.uid || ctx.req.rawRequest?.ip || 'anonymous';
    const now = ctx.clock ? ctx.clock.now().getTime() : Date.now();
    const windowMs = opts.windowSec * 1000;

    if (!hasFirestoreCollection(ctx)) {
      const bucketKey = `${action}:${identifier}`;
      let timestamps = rateLimitBuckets.get(bucketKey) || [];
      timestamps = timestamps.filter((t) => now - t < windowMs);
      if (timestamps.length >= opts.limit) {
        throw new HttpsError(
          'resource-exhausted',
          `Rate limit exceeded for "${action}". Try again later.`,
          { code: 'rate_limited', retryAfterSec: opts.windowSec },
        );
      }
      timestamps.push(now);
      rateLimitBuckets.set(bucketKey, timestamps);
      return next(ctx);
    }

    const ref = ctx.db.collection('rateLimits').doc(`${identifier}:${action}`);
    await ctx.db.runTransaction(async (tx) => {
      const snap = await tx.get(ref);
      const data = snap.data() as
        | { count: number; windowStart: number }
        | undefined;

      if (!data || now - data.windowStart >= windowMs) {
        tx.set(ref, {
          count: 1,
          windowStart: now,
          expireAt: Timestamp.fromMillis(now + windowMs * 2),
        });
        return;
      }

      if (data.count >= opts.limit) {
        const retryAfterSec = Math.max(
          1,
          Math.ceil((data.windowStart + windowMs - now) / 1000),
        );
        throw new HttpsError(
          'resource-exhausted',
          `Rate limit exceeded for "${action}". Try again later.`,
          { code: 'rate_limited', retryAfterSec },
        );
      }

      tx.update(ref, { count: FieldValue.increment(1) });
    });

    return next(ctx);
  };
}

function toMillis(ts: unknown): number | null {
  if (!ts) return null;
  if (typeof ts === 'number') return ts;
  if (ts instanceof Date) return ts.getTime();
  if (
    typeof ts === 'object' &&
    'toMillis' in ts &&
    typeof (ts as { toMillis?: unknown }).toMillis === 'function'
  ) {
    return (ts as { toMillis: () => number }).toMillis();
  }
  if (
    typeof ts === 'object' &&
    'seconds' in ts &&
    typeof (ts as { seconds?: unknown }).seconds === 'number'
  ) {
    return (ts as { seconds: number }).seconds * 1000;
  }
  return null;
}

async function resolveEntitlementMode(
  ctx: Ctx,
  nowMs: number,
): Promise<EntitlementMode> {
  if (cachedEntitlementMode && nowMs < cachedEntitlementMode.expiresAt) {
    return cachedEntitlementMode.mode;
  }

  let mode: EntitlementMode = 'off';
  try {
    const snap = await ctx.db.collection('config').doc('app').get();
    const raw = snap.data()?.subscriptionEnforcement;
    if (raw === 'off' || raw === 'soft' || raw === 'hard') {
      mode = raw;
    }
  } catch {
    mode = 'off';
  }

  cachedEntitlementMode = {
    mode,
    expiresAt: nowMs + CONFIG_CACHE_TTL_MS,
  };
  return mode;
}

export function withEntitlement(feature: string): Middleware {
  return (next: Handler) => async (ctx: Ctx) => {
    if (!ctx.db || typeof ctx.db.collection !== 'function') {
      return next(ctx);
    }
    const nowMs = ctx.clock ? ctx.clock.now().getTime() : Date.now();
    const mode = await resolveEntitlementMode(ctx, nowMs);
    if (mode !== 'hard') {
      return next(ctx);
    }

    const subSnap = await ctx.db
      .collection('users')
      .doc(ctx.uid)
      .collection('subscription')
      .doc('current')
      .get();

    const sub = subSnap.data() as
      | {
          status?: string;
          validUntil?: unknown;
          graceUntil?: unknown;
          entitlements?: { features?: unknown };
          features?: unknown;
        }
      | undefined;

    if (!subSnap.exists || !sub) {
      throw new HttpsError(
        'failed-precondition',
        'entitlement_required',
        { code: 'entitlement_required', feature },
      );
    }

    const validUntilMs = toMillis(sub.validUntil);
    const graceUntilMs = toMillis(sub.graceUntil);

    const statusOk =
      (sub.status === 'active' && (validUntilMs === null || nowMs <= validUntilMs)) ||
      (sub.status === 'grace' && (graceUntilMs === null || nowMs <= graceUntilMs));

    const featuresRaw = Array.isArray(sub.entitlements?.features)
      ? sub.entitlements.features
      : Array.isArray(sub.features)
        ? sub.features
        : [];
    const hasFeature = featuresRaw.includes(feature);

    if (!statusOk || !hasFeature) {
      throw new HttpsError(
        'failed-precondition',
        'entitlement_required',
        { code: 'entitlement_required', feature },
      );
    }

    return next(ctx);
  };
}

export function withIdempotency(): Middleware {
  return (next: Handler) => async (ctx: Ctx) => {
    if (!hasFirestoreCollection(ctx)) {
      return next(ctx);
    }
    const clientRequestId = (ctx.input as { clientRequestId?: string } | undefined)
      ?.clientRequestId;
    if (!clientRequestId || typeof clientRequestId !== 'string') {
      return next(ctx);
    }

    const nowMs = ctx.clock ? ctx.clock.now().getTime() : Date.now();
    const ref = ctx.db
      .collection('idempotency')
      .doc(`${ctx.uid}:${clientRequestId}`);

    const claimed = await ctx.db.runTransaction(async (tx) => {
      const snap = await tx.get(ref);
      if (snap.exists) {
        return snap.data() as { status: 'in_progress' | 'done'; result?: unknown };
      }
      tx.set(ref, {
        status: 'in_progress',
        expireAt: Timestamp.fromMillis(nowMs + 24 * 3600_000),
      });
      return null;
    });

    if (claimed?.status === 'done') {
      return claimed.result;
    }
    if (claimed?.status === 'in_progress') {
      throw new HttpsError(
        'aborted',
        'in_progress',
        { code: 'in_progress' },
      );
    }

    try {
      const result = await next(ctx);
      await ref.update({ status: 'done', result });
      return result;
    } catch (error) {
      try {
        await ref.delete();
      } catch {
        // Ignore cleanup failure.
      }
      throw error;
    }
  };
}

export function withTelemetry(name: string): Middleware {
  return (next: Handler) => async (ctx: Ctx) => {
    const startMs = ctx.clock ? ctx.clock.now().getTime() : Date.now();
    try {
      const result = await next(ctx);
      logger.debug(`callable.${name}.ok`, {
        uid: ctx.uid,
        durationMs: (ctx.clock ? ctx.clock.now().getTime() : Date.now()) - startMs,
      });
      return result;
    } catch (error) {
      logger.warn(`callable.${name}.err`, {
        uid: ctx.uid,
        durationMs: (ctx.clock ? ctx.clock.now().getTime() : Date.now()) - startMs,
      });
      throw error;
    }
  };
}

export function composeMiddleware(mws: Middleware[], handler: Handler): Handler {
  return mws.reduceRight((next, m) => m(next), handler);
}
