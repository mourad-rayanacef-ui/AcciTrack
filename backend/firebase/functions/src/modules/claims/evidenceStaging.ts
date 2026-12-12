import { HttpsError } from 'firebase-functions/v2/https';
import type { SubmitClaimEvidenceInput } from './schemas.js';

export interface StorageFileLike {
  exists(): Promise<[boolean]>;
  getMetadata(): Promise<[Record<string, unknown>]>;
  copy(
    destination: StorageFileLike,
    options?: Record<string, unknown>,
  ): Promise<unknown>;
  delete(options?: Record<string, unknown>): Promise<unknown>;
}

export interface StorageBucketLike {
  file(path: string): StorageFileLike;
}

export interface VerifiedStagingPair {
  ev: SubmitClaimEvidenceInput;
  srcMain: StorageFileLike;
  srcThumb: StorageFileLike;
}

export interface CopiedEvidenceDestination {
  ev: SubmitClaimEvidenceInput;
  destMainPath: string;
  destThumbPath: string;
}

const MAX_EVIDENCE_BYTES = 2_000_000;

export async function verifyStagingEvidencePairs(
  uid: string,
  evidence: SubmitClaimEvidenceInput[],
  bucket: StorageBucketLike,
): Promise<VerifiedStagingPair[]> {
  const verified: VerifiedStagingPair[] = [];

  for (const ev of evidence) {
    const expectedMainPath = `staging/${uid}/${ev.evidenceId}.webp`;
    const expectedThumbPath = `staging/${uid}/${ev.evidenceId}_thumb.webp`;
    if (
      ev.stagingPath !== expectedMainPath ||
      ev.thumbStagingPath !== expectedThumbPath
    ) {
      throw new HttpsError(
        'permission-denied',
        `Staging path must belong to caller for evidence ${ev.evidenceId}.`,
      );
    }

    const srcMain = bucket.file(ev.stagingPath);
    const srcThumb = bucket.file(ev.thumbStagingPath);
    const [[mainExists], [thumbExists]] = await Promise.all([
      srcMain.exists(),
      srcThumb.exists(),
    ]);
    if (!mainExists || !thumbExists) {
      throw new HttpsError(
        'failed-precondition',
        `Staged object missing for evidence ${ev.evidenceId}.`,
        { code: 'missing_staging_evidence', evidenceId: ev.evidenceId },
      );
    }

    const [[mainMeta], [thumbMeta]] = await Promise.all([
      srcMain.getMetadata(),
      srcThumb.getMetadata(),
    ]);
    const mainSize = Number(mainMeta.size ?? 0);
    const thumbSize = Number(thumbMeta.size ?? 0);
    if (
      mainSize <= 0 ||
      mainSize > MAX_EVIDENCE_BYTES ||
      thumbSize <= 0 ||
      thumbSize > MAX_EVIDENCE_BYTES
    ) {
      throw new HttpsError(
        'failed-precondition',
        `Evidence ${ev.evidenceId} exceeds size limit.`,
        { code: 'evidence_too_large', evidenceId: ev.evidenceId },
      );
    }

    if (
      mainMeta.contentType !== 'image/webp' ||
      thumbMeta.contentType !== 'image/webp'
    ) {
      throw new HttpsError(
        'invalid-argument',
        `Evidence ${ev.evidenceId} must be image/webp.`,
        { code: 'invalid_content_type', evidenceId: ev.evidenceId },
      );
    }

    const customMeta =
      (mainMeta.metadata as Record<string, unknown> | undefined) ?? {};
    const storedSha256 = String(customMeta.sha256 ?? '');
    if (storedSha256 && storedSha256 !== ev.sha256) {
      throw new HttpsError(
        'failed-precondition',
        `Evidence hash mismatch for ${ev.evidenceId}.`,
        { code: 'evidence_hash_mismatch', evidenceId: ev.evidenceId },
      );
    }

    verified.push({ ev, srcMain, srcThumb });
  }

  return verified;
}

export async function copyVerifiedStagingPairs(
  uid: string,
  claimId: string,
  pairs: VerifiedStagingPair[],
  bucket: StorageBucketLike,
): Promise<CopiedEvidenceDestination[]> {
  const copied: CopiedEvidenceDestination[] = [];
  for (const { ev, srcMain, srcThumb } of pairs) {
    const destMainPath = `claims/${claimId}/evidence/${ev.evidenceId}.webp`;
    const destThumbPath = `claims/${claimId}/evidence/${ev.evidenceId}_thumb.webp`;
    await Promise.all([
      srcMain.copy(bucket.file(destMainPath), {
        contentType: 'image/webp',
        metadata: {
          sha256: ev.sha256,
          originalSha256: ev.originalSha256,
          evidenceId: ev.evidenceId,
          claimId,
          ownerUid: uid,
        },
      }),
      srcThumb.copy(bucket.file(destThumbPath), {
        contentType: 'image/webp',
        metadata: {
          evidenceId: ev.evidenceId,
          claimId,
          ownerUid: uid,
          kind: 'thumb',
        },
      }),
    ]);
    copied.push({ ev, destMainPath, destThumbPath });
  }
  return copied;
}
