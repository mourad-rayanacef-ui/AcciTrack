import { getStorage } from 'firebase-admin/storage';
import { HttpsError } from 'firebase-functions/v2/https';
import { audit } from '../../core/audit.js';
import type { Ctx } from '../../core/context.js';
import type { GetEvidenceUrlsInputType } from './schemas.js';

export interface SignedUrlFileLike {
  getSignedUrl(config: {
    action: 'read';
    expires: number;
    version: 'v4';
  }): Promise<[string]>;
}

export interface SignedUrlBucketLike {
  name: string;
  file(path: string): SignedUrlFileLike;
}

export interface GetEvidenceUrlsDeps {
  bucket?: SignedUrlBucketLike;
  isEmulator?: boolean;
}

export interface EvidenceSignedUrlEntry {
  url: string;
  thumbUrl: string;
  expiresAt: string;
}

export interface GetEvidenceUrlsResponse {
  urls: Record<string, EvidenceSignedUrlEntry>;
  expiresInSeconds: number;
}

const SIGNED_URL_TTL_SECONDS = 600;

function buildEmulatorMediaUrl(bucketName: string, objectPath: string): string {
  const encoded = encodeURIComponent(objectPath);
  return `http://localhost:9199/v0/b/${bucketName}/o/${encoded}?alt=media`;
}

export async function handleGetEvidenceUrls(
  ctx: Ctx,
  deps: GetEvidenceUrlsDeps = {},
): Promise<GetEvidenceUrlsResponse> {
  const input = ctx.input as GetEvidenceUrlsInputType;
  const now = ctx.clock ? ctx.clock.now() : new Date();
  const expiresMs = now.getTime() + SIGNED_URL_TTL_SECONDS * 1000;
  const expiresAtIso = new Date(expiresMs).toISOString();

  const claimRef = ctx.db.collection('claims').doc(input.claimId);
  const claimSnap = await claimRef.get();
  if (!claimSnap.exists) {
    throw new HttpsError('not-found', `Claim ${input.claimId} not found.`);
  }

  const claim = claimSnap.data() as Record<string, unknown>;
  if (ctx.role === 'driver') {
    if (claim.driverUid !== ctx.uid) {
      throw new HttpsError(
        'permission-denied',
        'Drivers can only view evidence on their own claims.',
      );
    }
  } else if (ctx.role === 'adjuster' || ctx.role === 'admin') {
    const callerInsurer = ctx.claims?.insurerId;
    if (!callerInsurer || callerInsurer !== claim.insurerId) {
      throw new HttpsError(
        'permission-denied',
        'Tenant mismatch for evidence access.',
        { code: 'tenant_mismatch' },
      );
    }
  } else {
    throw new HttpsError(
      'permission-denied',
      'Role is not authorized to view claim evidence.',
    );
  }

  const uniqueIds = Array.from(new Set(input.evidenceIds));
  const refs = uniqueIds.map((id) => claimRef.collection('evidence').doc(id));
  const docs =
    typeof ctx.db.getAll === 'function'
      ? await ctx.db.getAll(...refs)
      : await Promise.all(refs.map((r) => r.get()));

  const bucket: SignedUrlBucketLike =
    deps.bucket ??
    (getStorage().bucket() as unknown as SignedUrlBucketLike);
  const bucketName = bucket.name || 'demo-accitrack.appspot.com';
  const useEmulatorUrls =
    deps.isEmulator ?? process.env.FUNCTIONS_EMULATOR === 'true';

  const urls: Record<string, EvidenceSignedUrlEntry> = {};

  await Promise.all(
    docs.map(async (docSnap) => {
      if (!docSnap.exists) return;
      const data = docSnap.data() as Record<string, unknown>;
      const storagePath = String(data.storagePath ?? '');
      if (!storagePath) return;
      const thumbPath = String(data.thumbPath ?? storagePath);

      if (useEmulatorUrls) {

        urls[docSnap.id] = {
          url: buildEmulatorMediaUrl(bucketName, storagePath),
          thumbUrl: buildEmulatorMediaUrl(bucketName, thumbPath),
          expiresAt: expiresAtIso,
        };
        return;
      }

      const [[signedMain], [signedThumb]] = await Promise.all([
        bucket.file(storagePath).getSignedUrl({
          action: 'read',
          expires: expiresMs,
          version: 'v4',
        }),
        bucket.file(thumbPath).getSignedUrl({
          action: 'read',
          expires: expiresMs,
          version: 'v4',
        }),
      ]);

      urls[docSnap.id] = {
        url: signedMain,
        thumbUrl: signedThumb,
        expiresAt: expiresAtIso,
      };
    }),
  );

  await audit(ctx, 'evidence.view', 'claim', input.claimId, 'ok', {
    count: Object.keys(urls).length,
    evidenceIds: Object.keys(urls),
  });

  return {
    urls,
    expiresInSeconds: SIGNED_URL_TTL_SECONDS,
  };
}
