import { FieldValue } from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';
import { audit } from '../../core/audit.js';
import type { Ctx } from '../../core/context.js';
import type { SetPlateCheckInputType } from './schemas.js';

export interface SetPlateCheckResponse {
  claimId: string;
  plateCheck: {
    result: 'match' | 'mismatch';
    by: string;
    at: string;
  };
}

export async function handleSetPlateCheck(
  ctx: Ctx,
): Promise<SetPlateCheckResponse> {
  if (ctx.role !== 'adjuster') {
    throw new HttpsError(
      'permission-denied',
      'Only adjusters can record a plate check.',
    );
  }

  const input = ctx.input as SetPlateCheckInputType;
  const callerInsurer = ctx.claims?.insurerId;
  const claimRef = ctx.db.collection('claims').doc(input.claimId);
  const nowDate = ctx.clock ? ctx.clock.now() : new Date();

  await ctx.db.runTransaction(async (tx) => {
    const snap = await tx.get(claimRef);
    if (!snap.exists) {
      throw new HttpsError('not-found', `Claim ${input.claimId} not found.`);
    }

    const claim = snap.data() as Record<string, unknown>;
    if (!callerInsurer || callerInsurer !== claim.insurerId) {
      throw new HttpsError(
        'permission-denied',
        'Tenant mismatch for plate check.',
        { code: 'tenant_mismatch' },
      );
    }

    const serverNow = FieldValue.serverTimestamp();
    tx.update(claimRef, {
      plateCheck: {
        result: input.result,
        by: ctx.uid,
        at: serverNow,
      },
      updatedAt: serverNow,
    });

    const eventRef = claimRef.collection('events').doc();
    tx.set(eventRef, {
      type: 'plate_check',
      actorUid: ctx.uid,
      actorRole: ctx.role,
      payload: { result: input.result },
      at: serverNow,
    });
  });

  await audit(ctx, 'plate.check', 'claim', input.claimId, 'ok', {
    result: input.result,
  });

  return {
    claimId: input.claimId,
    plateCheck: {
      result: input.result,
      by: ctx.uid,
      at: nowDate.toISOString(),
    },
  };
}
