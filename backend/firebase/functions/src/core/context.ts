import type { CallableRequest } from 'firebase-functions/v2/https';
import type { Firestore } from 'firebase-admin/firestore';
import { initializeApp, getApps } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';

if (getApps().length === 0) {
  initializeApp();
}

export type Role =
  | 'driver'
  | 'adjuster'
  | 'tow_driver'
  | 'admin'
  | 'platform_admin';

export type UserClaims = {
  role?: Role;
  insurerId?: string;
  branchId?: string;
  [key: string]: unknown;
};

export type Clock = {
  now(): Date;
};

export class SystemClock implements Clock {
  now(): Date {
    return new Date();
  }
}

export type Ctx = {
  req: CallableRequest;
  uid: string;
  role: Role;
  claims: UserClaims;
  db: Firestore;
  clock: Clock;
  input?: unknown;
};

export type Handler = (c: Ctx) => Promise<unknown>;
export type Middleware = (next: Handler) => Handler;

export function buildCtx(
  req: CallableRequest,
  db?: Firestore,
  clock?: Clock,
): Ctx {
  const token = (req.auth?.token ?? {}) as Record<string, unknown>;
  const role = (token.role as Role) ?? 'driver';
  return {
    req,
    uid: req.auth?.uid ?? '',
    role,
    claims: token as UserClaims,
    db: db ?? getFirestore(),
    clock: clock ?? new SystemClock(),
  };
}
