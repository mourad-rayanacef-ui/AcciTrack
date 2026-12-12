import { FieldValue } from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';
import { audit } from '../../core/audit.js';
import type { Ctx } from '../../core/context.js';
import { WithdrawClaimInput, type WithdrawClaimData } from './schemas.js';
import { applyClaimTransition } from './transitionEngine.js';

export interface WithdrawClaimDeps {
  auditFn?: typeof audit;
}

export interface WithdrawClaimResult {
  claimId: string;
  status: 'withdrawn';
  changed: boolean;
}

export async function handleWithdrawClaim(
  ctx: Ctx,
  deps: WithdrawClaimDeps = {},
): Promise<WithdrawClaimResult> {
  const data: WithdrawClaimData = WithdrawClaimInput.parse(ctx.input ?? {});
  const db = ctx.db;
  const writeAudit = deps.auditFn ?? audit;
  const claimRef = db.collection('claims').doc(data.claimId);
  const snap = await claimRef.get();

  if (!snap.exists) {
    throw new HttpsError('not-found', `Claim ${data.claimId} not found.`);
  }

  const claim = snap.data() as Record<string, unknown>;
  if (String(claim.driverUid ?? '') !== ctx.uid) {
    await writeAudit(
      ctx,
      'claim.withdraw',
      'claim',
      data.claimId,
      'denied',
      { reason: 'not_owner' },
    );
    throw new HttpsError('permission-denied', 'forbidden_claim_access');
  }

  const reason = data.reason?.trim() ?? '';
  const updateFields: Record<string, unknown> = {
    withdrawnAt: FieldValue.serverTimestamp(),
    closedAt: FieldValue.serverTimestamp(),
  };
  if (reason.length > 0) {
    updateFields.withdrawReason = reason;
  }

  const result = await applyClaimTransition(db, {
    claimId: data.claimId,
    to: 'withdrawn',
    actorUid: ctx.uid,
    actorRole: 'driver',
    updateFields,
    eventType: 'claim_withdrawn',
    eventPayload: reason.length > 0 ? { reason } : {},
    auditAction: 'claim.withdraw',
  });

  return {
    claimId: result.claimId,
    status: 'withdrawn',
    changed: result.changed,
  };
}
