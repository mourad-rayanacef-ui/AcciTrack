import { createHash } from 'node:crypto';
import type { Readable } from 'node:stream';
import {
  FieldValue,
  getFirestore,
  type Firestore,
} from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';
import { onDocumentCreated } from 'firebase-functions/v2/firestore';
import { onTaskDispatched } from 'firebase-functions/v2/tasks';
import { REGION } from '../../config/regions.js';
import type { VerifyEvidenceTaskPayload } from '../../core/jobQueue.js';
import { applyClaimTransition } from '../claims/transitionEngine.js';

export interface ReadableStorageFileLike {
  createReadStream(): Readable;
}

export interface ReadableStorageBucketLike {
  file(path: string): ReadableStorageFileLike;
}

export interface VerifyEvidenceDeps {
  db?: Firestore;
  bucket?: ReadableStorageBucketLike;
}

async function computeStreamSha256(stream: Readable): Promise<string> {
  return new Promise((resolve, reject) => {
    const hash = createHash('sha256');
    stream.on('data', (chunk) => hash.update(chunk));
    stream.on('end', () => resolve(hash.digest('hex')));
    stream.on('error', reject);
  });
}

export async function verifyEvidenceTaskHandler(
  payload: VerifyEvidenceTaskPayload,
  deps: VerifyEvidenceDeps = {},
): Promise<{ status: 'ok' | 'mismatch'; transitionedToAwaitingReview: boolean }> {
  const db = deps.db ?? getFirestore();
  const bucket: ReadableStorageBucketLike =
    deps.bucket ??
    (getStorage().bucket() as unknown as ReadableStorageBucketLike);

  const claimRef = db.collection('claims').doc(payload.claimId);
  const evidenceRef = claimRef.collection('evidence').doc(payload.evidenceId);
  const evidenceSnap = await evidenceRef.get();
  if (!evidenceSnap.exists) {
    throw new Error(
      `Evidence ${payload.evidenceId} missing under claim ${payload.claimId}`,
    );
  }

  const evidenceData = evidenceSnap.data() as Record<string, unknown>;
  const existingIntegrity = evidenceData.integrity as
    | { status?: string }
    | undefined;
  const existingStatus = existingIntegrity?.status;

  let resultStatus: 'ok' | 'mismatch';
  if (existingStatus === 'ok' || existingStatus === 'mismatch') {
    resultStatus = existingStatus;
  } else {
    const storagePath = String(
      evidenceData.storagePath ?? payload.storagePath,
    );
    const expectedSha256 = String(
      evidenceData.sha256 ?? payload.expectedSha256,
    );
    const computedSha256 = await computeStreamSha256(
      bucket.file(storagePath).createReadStream(),
    );
    resultStatus = computedSha256 === expectedSha256 ? 'ok' : 'mismatch';

    const serverNow = FieldValue.serverTimestamp();
    await evidenceRef.update({
      integrity: {
        status: resultStatus,
        computedSha256,
        checkedAt: serverNow,
      },
    });

    if (resultStatus === 'mismatch') {
      await Promise.all([
        claimRef.update({
          hasIntegrityMismatch: true,
          updatedAt: serverNow,
        }),
        claimRef.collection('events').add({
          type: 'evidence_hash_mismatch',
          actorUid: 'system',
          actorRole: 'system',
          payload: {
            evidenceId: payload.evidenceId,
            expectedSha256,
            computedSha256,
          },
          at: serverNow,
        }),
      ]);
    }
  }

  const allEvidenceSnap = await claimRef.collection('evidence').get();
  const docs = allEvidenceSnap.docs;
  if (docs.length === 0) {
    return { status: resultStatus, transitionedToAwaitingReview: false };
  }

  let anyPending = false;
  let anyMismatch = resultStatus === 'mismatch';
  for (const docSnap of docs) {
    const data = docSnap.data() as Record<string, unknown>;
    const st = (data.integrity as { status?: string } | undefined)?.status;
    if (st === 'mismatch') anyMismatch = true;
    if (st !== 'ok' && st !== 'mismatch') {
      anyPending = true;
      break;
    }
  }

  if (anyPending) {
    return { status: resultStatus, transitionedToAwaitingReview: false };
  }

  const claimSnap = await claimRef.get();
  if (!claimSnap.exists) {
    return { status: resultStatus, transitionedToAwaitingReview: false };
  }
  const claimStatus = String((claimSnap.data() as Record<string, unknown>).status ?? '');
  if (claimStatus !== 'submitted') {
    return { status: resultStatus, transitionedToAwaitingReview: false };
  }

  const transitionRes = await applyClaimTransition(db, {
    claimId: payload.claimId,
    to: 'awaiting_review',
    actorUid: 'system',
    actorRole: 'system',
    guards: { evidence_checked: true },
    updateFields: anyMismatch ? { hasIntegrityMismatch: true } : undefined,
    eventType: 'claim_awaiting_review',
    eventPayload: { hasIntegrityMismatch: anyMismatch },
    auditAction: 'claim.transition.awaiting_review',
  });

  return {
    status: resultStatus,
    transitionedToAwaitingReview: transitionRes.changed,
  };
}

export const verifyEvidenceJob = onTaskDispatched(
  {
    region: REGION,
    retryConfig: {
      maxAttempts: 5,
      minBackoffSeconds: 10,
      maxBackoffSeconds: 300,
      maxDoublings: 4,
    },
    rateLimits: {
      maxConcurrentDispatches: 10,
    },
  },
  async (req) => {
    const data = req.data as VerifyEvidenceTaskPayload;
    const db = getFirestore();
    try {
      await verifyEvidenceTaskHandler(data, { db });
    } catch (error) {
      if ((req.retryCount ?? 0) >= 4) {
        await db.collection('failedJobs').add({
          job: 'verifyEvidenceJob',
          data,
          error: String(error),
          at: FieldValue.serverTimestamp(),
        });
      }
      throw error;
    }
  },
);

export const onEvidenceCreatedDev = onDocumentCreated(
  {
    region: REGION,
    document: 'claims/{claimId}/evidence/{evidenceId}',
  },
  async (event) => {
    if (process.env.FUNCTIONS_EMULATOR !== 'true') {
      return;
    }
    const snap = event.data;
    if (!snap) return;
    const data = snap.data() as Record<string, unknown>;
    await verifyEvidenceTaskHandler({
      claimId: event.params.claimId,
      evidenceId: event.params.evidenceId,
      storagePath: String(data.storagePath ?? ''),
      expectedSha256: String(data.sha256 ?? ''),
    });
  },
);
