import { FieldValue, Timestamp } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';
import { HttpsError } from 'firebase-functions/v2/https';
import type { Ctx } from '../../core/context.js';
import { audit } from '../../core/audit.js';
import { defaultJobQueue, type JobQueue } from '../../core/jobQueue.js';
import {
  type ClaimFormSchema,
  validateAnswers,
} from '../../shared/formSchema.js';
import type { SubmitClaimInputType } from './schemas.js';
import {
  copyVerifiedStagingPairs,
  type StorageBucketLike,
  type StorageFileLike,
  verifyStagingEvidencePairs,
} from './evidenceStaging.js';

export type { StorageBucketLike, StorageFileLike };

export interface SubmitClaimDeps {
  bucket?: StorageBucketLike;
  jobQueue?: JobQueue;
}

function toDate(value: unknown): Date | null {
  if (!value) return null;
  if (value instanceof Date) return value;
  if (
    typeof value === 'object' &&
    'toDate' in value &&
    typeof (value as { toDate?: unknown }).toDate === 'function'
  ) {
    return (value as { toDate: () => Date }).toDate();
  }
  if (typeof value === 'string') {
    const normalized = value.includes('T') ? value : value.replace(' ', 'T');
    const parsed = new Date(normalized);
    if (!Number.isNaN(parsed.getTime())) return parsed;
  }
  return null;
}

function sanitizeForFirestoreValue(value: unknown): unknown {
  if (Array.isArray(value)) {
    const hasNestedArray = value.some((item) => Array.isArray(item));
    if (hasNestedArray) {
      return JSON.stringify(value);
    }
    return value.map(sanitizeForFirestoreValue);
  }
  if (value !== null && typeof value === 'object' && !(value instanceof Date) && !(value instanceof Timestamp)) {
    const out: Record<string, unknown> = {};
    for (const [k, v] of Object.entries(value as Record<string, unknown>)) {
      if (Array.isArray(v) && v.some((item) => Array.isArray(item))) {
        out[`${k}Json`] = JSON.stringify(v);
      } else {
        out[k] = sanitizeForFirestoreValue(v);
      }
    }
    return out;
  }
  return value;
}

function findSemanticValue(
  schema: ClaimFormSchema,
  semanticKey: string,
  answers: Record<string, unknown>,
): unknown {
  for (const section of schema.sections ?? []) {
    for (const item of section.items ?? []) {
      if (item.semantic === semanticKey) {
        return answers[item.key];
      }
    }
  }
  return undefined;
}

export async function handleSubmitClaim(
  ctx: Ctx,
  deps: SubmitClaimDeps = {},
) {
  const input = ctx.input as SubmitClaimInputType;
  const uid = ctx.uid;
  const now = ctx.clock ? ctx.clock.now() : new Date();
  const bucket: StorageBucketLike =
    deps.bucket ?? (getStorage().bucket() as unknown as StorageBucketLike);
  const jobQueue: JobQueue = deps.jobQueue ?? defaultJobQueue;

  const vehicleRef = ctx.db.collection('vehicles').doc(input.vehicleId);
  const vehicleSnap = await vehicleRef.get();
  if (!vehicleSnap.exists) {
    throw new HttpsError('not-found', 'Vehicle not found.');
  }
  const vehicle = vehicleSnap.data() as Record<string, unknown>;
  if (vehicle.ownerUid !== uid) {
    throw new HttpsError(
      'permission-denied',
      'Vehicle does not belong to caller.',
    );
  }

  const insurerId = String(vehicle.insurerId ?? '');
  const branchId = String(vehicle.branchId ?? '');

  let declarationDeadlineDays = 7;
  if (insurerId) {
    const insurerSnap = await ctx.db
      .collection('insurers')
      .doc(insurerId)
      .get();
    if (insurerSnap.exists) {
      const insurerData = insurerSnap.data() as Record<string, unknown>;
      const settings = insurerData.settings as
        | Record<string, unknown>
        | undefined;
      const rawDays =
        settings?.declarationDeadlineDays ??
        insurerData.declarationDeadlineDays;
      if (typeof rawDays === 'number' && rawDays > 0) {
        declarationDeadlineDays = rawDays;
      }
    }
  }

  const schemaRootSnap = await ctx.db
    .collection('formSchemas')
    .doc(input.schemaId)
    .get();
  const schemaVersionSnap = await ctx.db
    .collection('formSchemas')
    .doc(input.schemaId)
    .collection('versions')
    .doc(String(input.schemaVersion))
    .get();

  if (!schemaVersionSnap.exists) {
    throw new HttpsError(
      'failed-precondition',
      'Pinned form schema version not found.',
      { code: 'schema_outdated' },
    );
  }

  const versionData = schemaVersionSnap.data() as Record<string, unknown>;
  const rootData = schemaRootSnap.exists
    ? (schemaRootSnap.data() as Record<string, unknown>)
    : undefined;
  const sunsetAt = toDate(versionData.sunsetAt ?? versionData.deprecatedAfter);
  const versionStatus = String(versionData.status ?? rootData?.status ?? 'active');
  if (
    versionStatus === 'retired' ||
    (sunsetAt !== null && now.getTime() > sunsetAt.getTime())
  ) {
    throw new HttpsError(
      'failed-precondition',
      'Form schema version is no longer accepted.',
      { code: 'schema_outdated' },
    );
  }

  const schema = (
    (versionData.schema as ClaimFormSchema | undefined) ??
    (versionData as unknown as ClaimFormSchema)
  );

  const evidenceSlots: Record<string, string[]> = {};
  for (const ev of input.evidence) {
    if (!evidenceSlots[ev.slotKey]) {
      evidenceSlots[ev.slotKey] = [];
    }
    evidenceSlots[ev.slotKey].push(ev.evidenceId);
  }

  const validation = validateAnswers(
    schema,
    input.answers,
    input.groups,
    evidenceSlots,
    { now },
  );
  if (Object.keys(validation.errors).length > 0) {
    throw new HttpsError(
      'invalid-argument',
      'Form validation failed.',
      {
        code: 'validation_failed',
        fields: validation.errors,
      },
    );
  }

  const verifiedStagingPairs = await verifyStagingEvidencePairs(
    uid,
    input.evidence,
    bucket,
  );

  const claimRef = ctx.db.collection('claims').doc();
  const claimId = claimRef.id;

  const copiedDestinations = await copyVerifiedStagingPairs(
    uid,
    claimId,
    verifiedStagingPairs,
    bucket,
  );

  const userSnap = await ctx.db.collection('users').doc(uid).get();
  const userData = userSnap.exists
    ? (userSnap.data() as Record<string, unknown>)
    : {};
  const driverName = String(
    validation.pruned.answers.insured_name ??
      userData.displayName ??
      userData.fullName ??
      'Driver',
  );

  const accidentAtRaw = findSemanticValue(
    schema,
    'accident.occurredAt',
    validation.pruned.answers,
  );
  const accidentAtDate = toDate(accidentAtRaw);
  const baseDeadlineStart = accidentAtDate ?? now;
  const deadlineAtDate = new Date(
    baseDeadlineStart.getTime() + declarationDeadlineDays * 86_400_000,
  );
  const declaredLate = now.getTime() > deadlineAtDate.getTime();

  const hasInjuriesRaw = findSemanticValue(
    schema,
    'accident.hasInjuries',
    validation.pruned.answers,
  );
  const hasInjuries =
    typeof hasInjuriesRaw === 'boolean' ? hasInjuriesRaw : null;

  const docSlotKeys = new Set<string>();
  for (const section of schema.sections ?? []) {
    for (const item of section.items ?? []) {
      if (item.type === 'documentSlot') {
        docSlotKeys.add(item.key);
      }
    }
  }

  const year = now.getUTCFullYear();
  const counterRef = ctx.db.collection('counters').doc(`claims_${year}`);
  let claimNumber = '';

  await ctx.db.runTransaction(async (tx) => {
    const counterSnap = await tx.get(counterRef);
    const currentSeq = counterSnap.exists
      ? Number((counterSnap.data() as { seq?: number }).seq ?? 0)
      : 0;
    const nextSeq = currentSeq + 1;
    claimNumber = `ACC-${year}-${String(nextSeq).padStart(6, '0')}`;

    tx.set(
      counterRef,
      { seq: nextSeq, updatedAt: FieldValue.serverTimestamp() },
      { merge: true },
    );

    const serverNow = FieldValue.serverTimestamp();
    tx.set(claimRef, {
      claimNumber,
      driverUid: uid,
      driverName,
      vehicleId: input.vehicleId,
      plateKey: String(vehicle.plate ?? ''),
      vehicleLabel: `${vehicle.make ?? ''} ${vehicle.model ?? ''} ${vehicle.year ?? ''}`.trim(),
      insurerId,
      branchId,
      status: 'submitted',
      statusUpdatedAt: serverNow,
      accidentAt: accidentAtDate ? Timestamp.fromDate(accidentAtDate) : null,
      submittedAt: serverNow,
      deadlineAt: Timestamp.fromDate(deadlineAtDate),
      declaredLate,
      hasInjuries,
      evidenceCount: input.evidence.length,
      addedLaterCount: 0,
      policyVerification: (vehicle.policyVerification as Record<string, unknown> | undefined) ?? {
        status: String(vehicle.verificationStatus ?? 'unverified'),
      },
      unreadForDriver: 0,
      unreadForStaff: 1,
      formSchemaId: input.schemaId,
      formSchemaVersion: input.schemaVersion,
      clientRequestId: input.clientRequestId,
      schemaVersion: 1,
      createdAt: serverNow,
      updatedAt: serverNow,
    });

    tx.set(claimRef.collection('sections').doc('answers'), {
      answers: sanitizeForFirestoreValue(validation.pruned.answers),
      groups: sanitizeForFirestoreValue(validation.pruned.groups),
      evidenceSlots,
      vehicleSnapshot: {
        id: input.vehicleId,
        plate: String(vehicle.plate ?? ''),
        make: String(vehicle.make ?? ''),
        model: String(vehicle.model ?? ''),
        year: vehicle.year ?? null,
        insurerId,
        policyNumber: String(vehicle.policyNumber ?? ''),
      },
      declaration: input.declaration,
      notes:
        typeof validation.pruned.answers.additional_notes === 'string'
          ? validation.pruned.answers.additional_notes
          : null,
      updatedAt: serverNow,
    });

    for (const { ev, destMainPath, destThumbPath } of copiedDestinations) {
      const kind =
        docSlotKeys.has(ev.slotKey) || ev.type === 'constat' || ev.type === 'document'
          ? 'document'
          : 'photo';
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
        addedLater: false,
        integrity: { status: 'pending' },
        uploadedAt: serverNow,
      });
    }

    const firstEventRef = claimRef.collection('events').doc();
    tx.set(firstEventRef, {
      type: 'claim_submitted',
      actorUid: uid,
      actorRole: ctx.role,
      to: 'submitted',
      payload: {
        claimNumber,
        evidenceCount: input.evidence.length,
        declaredLate,
      },
      at: serverNow,
    });
  });

  await Promise.allSettled(
    verifiedStagingPairs.flatMap(({ srcMain, srcThumb }) => [
      srcMain.delete({ ignoreNotFound: true }),
      srcThumb.delete({ ignoreNotFound: true }),
    ]),
  );

  await Promise.allSettled([
    ...copiedDestinations.map(({ ev, destMainPath }) =>
      jobQueue.enqueueVerifyEvidence({
        claimId,
        evidenceId: ev.evidenceId,
        storagePath: destMainPath,
        expectedSha256: ev.sha256,
      }),
    ),
    jobQueue.enqueueNotification({
      uid,
      type: 'claim_sent',
      args: { claimNumber },
      deepLink: `/claims/${claimId}`,
    }),
  ]);

  await audit(ctx, 'claim.submit', 'claim', claimId, 'ok', {
    claimNumber,
    evidenceCount: input.evidence.length,
  });

  return {
    claimId,
    claimNumber,
    status: 'submitted',
    submittedAt: now.toISOString(),
    deadlineDays: declarationDeadlineDays,
    deadlineAt: deadlineAtDate.toISOString(),
  };
}
