import { FieldValue, Timestamp } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';
import { HttpsError } from 'firebase-functions/v2/https';
import { audit } from '../../core/audit.js';
import type { Ctx } from '../../core/context.js';
import { defaultJobQueue, type JobQueue } from '../../core/jobQueue.js';
import {
  copyVerifiedStagingPairs,
  type StorageBucketLike,
  verifyStagingEvidencePairs,
} from './evidenceStaging.js';
import type { AddEvidenceToClaimInputType } from './schemas.js';

const OPEN_STATUSES = new Set([
  'submitted',
  'awaiting_review',
  'under_review',
  'requires_info',
]);

export interface AddEvidenceDeps {
  bucket?: StorageBucketLike;
  jobQueue?: JobQueue;
}

export async function handleAddEvidenceToClaim(
  ctx: Ctx,
  deps: AddEvidenceDeps = {},
) {
  const input = ctx.input as AddEvidenceToClaimInputType;
  const uid = ctx.uid;
  const bucket: StorageBucketLike =
    deps.bucket ?? (getStorage().bucket() as unknown as StorageBucketLike);
  const jobQueue: JobQueue = deps.jobQueue ?? defaultJobQueue;

  const claimRef = ctx.db.collection('claims').doc(input.claimId);
  const preSnap = await claimRef.get();
  if (!preSnap.exists) {
    throw new HttpsError('not-found', `Claim ${input.claimId} not found.`);
  }
  const preClaim = preSnap.data() as Record<string, unknown>;
  if (preClaim.driverUid !== uid) {
    throw new HttpsError(
      'permission-denied',
      'Only the claim owner can add evidence.',
    );
  }
  if (!OPEN_STATUSES.has(String(preClaim.status ?? ''))) {
    throw new HttpsError(
      'failed-precondition',
      'Cannot add evidence to a closed, rejected, approved, or withdrawn claim.',
      { code: 'claim_closed' },
    );
  }

  const verifiedPairs = await verifyStagingEvidencePairs(
    uid,
    input.evidence,
    bucket,
  );
  const copiedDestinations = await copyVerifiedStagingPairs(
    uid,
    input.claimId,
    verifiedPairs,
    bucket,
  );

  const cleanNotes = input.notes?.trim() ? input.notes.trim() : null;
  let claimNumber = String(preClaim.claimNumber ?? input.claimId);
  let assignedAdjusterUid: string | null = null;

  await ctx.db.runTransaction(async (tx) => {
    const snap = await tx.get(claimRef);
    if (!snap.exists) {
      throw new HttpsError('not-found', `Claim ${input.claimId} not found.`);
    }
    const claimData = snap.data() as Record<string, unknown>;
    if (claimData.driverUid !== uid) {
      throw new HttpsError(
        'permission-denied',
        'Only the claim owner can add evidence.',
      );
    }
    if (!OPEN_STATUSES.has(String(claimData.status ?? ''))) {
      throw new HttpsError(
        'failed-precondition',
        'Cannot add evidence to this claim in its current status.',
        { code: 'claim_closed' },
      );
    }

    claimNumber = String(claimData.claimNumber ?? claimNumber);
    assignedAdjusterUid =
      typeof claimData.assignedAdjusterUid === 'string' &&
      claimData.assignedAdjusterUid.trim().length > 0
        ? claimData.assignedAdjusterUid.trim()
        : null;

    const serverNow = FieldValue.serverTimestamp();
    for (const { ev, destMainPath, destThumbPath } of copiedDestinations) {
      const kind =
        ev.type === 'constat' || ev.type === 'document' ? 'document' : 'photo';
      tx.set(claimRef.collection('evidence').doc(ev.evidenceId), {
        evidenceId: ev.evidenceId,
        slotKey: ev.slotKey,
        kind,
        type: ev.type,
        storagePath: destMainPath,
        thumbPath: destThumbPath,
        sha256: ev.sha256,
        originalSha256: ev.originalSha256,
        width: ev.width,
        height: ev.height,
        sizeBytes: ev.sizeBytes,
        capturedAt: Timestamp.fromDate(new Date(ev.capturedAt)),
        gps: ev.gps,
        addedLater: true,
        ...(cleanNotes ? { notes: cleanNotes } : {}),
        integrity: { status: 'pending' },
        uploadedAt: serverNow,
      });
    }

    tx.update(claimRef, {
      evidenceCount: FieldValue.increment(copiedDestinations.length),
      addedLaterCount: FieldValue.increment(copiedDestinations.length),
      unreadForStaff: FieldValue.increment(1),
      updatedAt: serverNow,
    });

    const eventRef = claimRef.collection('events').doc();
    tx.set(eventRef, {
      type: 'evidence_added',
      actorUid: uid,
      actorRole: ctx.role,
      payload: {
        count: copiedDestinations.length,
        evidenceIds: copiedDestinations.map((d) => d.ev.evidenceId),
        ...(cleanNotes ? { notes: cleanNotes } : {}),
      },
      at: serverNow,
    });
  });

  await Promise.allSettled(
    verifiedPairs.flatMap(({ srcMain, srcThumb }) => [
      srcMain.delete({ ignoreNotFound: true }),
      srcThumb.delete({ ignoreNotFound: true }),
    ]),
  );

  const notifyUid = assignedAdjusterUid ?? uid;
  await Promise.allSettled([
    ...copiedDestinations.map(({ ev, destMainPath }) =>
      jobQueue.enqueueVerifyEvidence({
        claimId: input.claimId,
        evidenceId: ev.evidenceId,
        storagePath: destMainPath,
        expectedSha256: ev.sha256,
      }),
    ),
    jobQueue.enqueueNotification({
      uid: notifyUid,
      type: 'evidence_added',
      args: {
        claimNumber,
        count: copiedDestinations.length,
      },
      deepLink: `/claims/${input.claimId}`,
    }),
  ]);

  await audit(ctx, 'claim.add_evidence', 'claim', input.claimId, 'ok', {
    count: copiedDestinations.length,
    evidenceIds: copiedDestinations.map((d) => d.ev.evidenceId),
  });

  return {
    claimId: input.claimId,
    addedCount: copiedDestinations.length,
    evidenceIds: copiedDestinations.map((d) => d.ev.evidenceId),
  };
}
