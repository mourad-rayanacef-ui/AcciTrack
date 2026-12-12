import { FieldValue, Timestamp } from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';
import type { Ctx } from '../../core/context.js';
import type { DeleteAccountInput } from './schemas.js';

export async function handleDeleteAccount(ctx: Ctx) {
  const input = ctx.input as DeleteAccountInput;
  const uid = ctx.uid;

  const validConfirmations = ['DELETE', 'SUPPRIMER', 'حذف'];
  const normalized = input.confirmation.toUpperCase().trim();
  if (!validConfirmations.includes(normalized)) {
    throw new HttpsError(
      'invalid-argument',
      'Confirmation keyword must match DELETE, SUPPRIMER, or حذف.',
    );
  }

  const now = new Date();
  const purgeScheduledAt = new Date(now.getTime() + 30 * 24 * 60 * 60 * 1000);

  const userRef = ctx.db.collection('users').doc(uid);
  const jobRef = ctx.db.collection('jobs').doc();

  await ctx.db.runTransaction(async (tx) => {
    tx.set(
      userRef,
      {
        status: 'deleted',
        deletedAt: FieldValue.serverTimestamp(),
        purgeScheduledAt: Timestamp.fromDate(purgeScheduledAt),
        updatedAt: FieldValue.serverTimestamp(),
      },
      { merge: true },
    );

    tx.set(jobRef, {
      type: 'delete_user_data',
      uid,
      executeAt: Timestamp.fromDate(purgeScheduledAt),
      status: 'scheduled',
      reason: input.reason ?? null,
      createdAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    });
  });

  return {
    success: true,
    softDeleteDays: 30,
    message: 'Account scheduled for deletion in 30 days.',
  };
}
