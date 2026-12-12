import { FieldValue } from 'firebase-admin/firestore';
import { getAuth } from 'firebase-admin/auth';
import type { Ctx } from '../../core/context.js';
import type { CompleteProfileInput } from './schemas.js';

export async function handleCompleteProfile(ctx: Ctx) {
  const input = ctx.input as CompleteProfileInput;
  const uid = ctx.uid;
  const phone =
    (ctx.req.auth?.token.phone_number as string | undefined) ?? null;

  const userRef = ctx.db.collection('users').doc(uid);
  const currentSubRef = userRef.collection('subscription').doc('current');

  await ctx.db.runTransaction(async (tx) => {
    const userDoc = await tx.get(userRef);
    let pendingSubData: Record<string, unknown> | null = null;
    let pendingSubRef: FirebaseFirestore.DocumentReference | null = null;

    if (phone) {
      pendingSubRef = ctx.db.collection('pendingSubscriptions').doc(phone);
      const pendingSnap = await tx.get(pendingSubRef);
      if (pendingSnap.exists) {
        pendingSubData = pendingSnap.data() ?? null;
      }
    }

    const now = FieldValue.serverTimestamp();

    if (pendingSubData && pendingSubRef) {
      tx.set(currentSubRef, {
        ...pendingSubData,
        updatedAt: now,
      });
      tx.delete(pendingSubRef);
    } else if (!userDoc.exists) {

      tx.set(currentSubRef, {
        planId: 'free',
        status: 'none',
        validFrom: now,
        source: 'script',
        entitlements: { features: [] },
        updatedAt: now,
      });
    }

    const targetRole =
      ctx.role && ctx.role !== 'driver' ? ctx.role : 'driver';

    const userData: Record<string, unknown> = {
      role: targetRole,
      status: 'active',
      displayName: input.fullName,
      phone: phone,
      locale: input.preferredLanguage,
      consent: {
        version: input.consentVersion,
        acceptedAt: now,
        analytics: input.analyticsConsent ?? false,
      },
      schemaVersion: 1,
      updatedAt: now,
      lastSeenAt: now,
    };

    if (!userDoc.exists) {
      userData.createdAt = now;
    }

    tx.set(userRef, userData, { merge: true });
  });

  try {
    const auth = getAuth();
    const existingClaims = ctx.claims || {};
    const targetRole =
      ctx.role && ctx.role !== 'driver' ? ctx.role : 'driver';
    if (!existingClaims.role) {
      await auth.setCustomUserClaims(uid, {
        ...existingClaims,
        role: targetRole,
      });
    }
  } catch (_e) {
    // Ignore custom claim sync failure.
  }

  return { success: true, role: ctx.role || 'driver' };
}
