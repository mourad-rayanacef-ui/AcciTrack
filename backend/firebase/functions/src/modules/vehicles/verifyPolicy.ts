import { FieldValue } from 'firebase-admin/firestore';
import { audit } from '../../core/audit.js';
import type { Ctx } from '../../core/context.js';
import { AppError } from '../../core/errors.js';
import type { VerifyPolicyInput } from './schemas.js';

export async function handleVerifyPolicy(ctx: Ctx) {
  const input = ctx.input as VerifyPolicyInput;
  const staffUid = ctx.uid;

  if (!staffUid) {
    throw new AppError('unauthenticated', 'User must be authenticated');
  }

  if (ctx.role !== 'adjuster' && ctx.role !== 'platform_admin') {
    throw new AppError(
      'permission-denied',
      'Only adjusters can verify insurance policies',
    );
  }

  const callerInsurer =
    ctx.claims?.insurerId ??
    (ctx as unknown as { tenantId?: string }).tenantId;

  const claimRef = ctx.db.collection('claims').doc(input.claimId);

  const txResult = await ctx.db.runTransaction(async (tx) => {
    const claimSnap = await tx.get(claimRef);
    if (!claimSnap.exists) {
      throw new AppError('not-found', 'Claim not found');
    }

    const claimData = claimSnap.data()!;

    if (
      ctx.role !== 'platform_admin' &&
      claimData.insurerId &&
      callerInsurer !== claimData.insurerId
    ) {
      throw new AppError('permission-denied', 'Tenant mismatch', {
        code: 'tenant_mismatch',
      });
    }

    const vehicleRef = ctx.db.collection('vehicles').doc(input.vehicleId);

    const vehicleSnap = await tx.get(vehicleRef);
    if (!vehicleSnap.exists) {
      throw new AppError('not-found', 'Referenced vehicle not found');
    }

    const now = FieldValue.serverTimestamp();
    const verificationRecord = {
      status: input.result,
      by: staffUid,
      at: now,
      note: input.note ?? null,
    };

    tx.update(claimRef, {
      policyVerification: verificationRecord,
      updatedAt: now,
    });

    tx.update(vehicleRef, {
      policyVerification: verificationRecord,
      updatedAt: now,
    });

    if (typeof claimRef.collection === 'function') {
      const eventRef = claimRef.collection('events').doc();
      tx.set(eventRef, {
        type: 'policy_verified',
        actorUid: staffUid,
        actorRole: ctx.role,
        payload: {
          vehicleId: input.vehicleId,
          result: input.result,
          note: input.note ?? null,
        },
        at: now,
      });
    }

    return {
      success: true,
      status: input.result,
      verifiedBy: staffUid,
    };
  });

  await audit(ctx, 'policy.verify', 'claim', input.claimId, 'ok', {
    vehicleId: input.vehicleId,
    result: input.result,
  });

  return txResult;
}
