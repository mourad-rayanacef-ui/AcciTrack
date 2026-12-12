import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { getApps, initializeApp } from 'firebase-admin/app';
import { FieldValue, getFirestore, Timestamp } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';
import { beforeAll, beforeEach, describe, expect, it } from 'vitest';
import type { Ctx } from '../../src/core/context.js';
import type { JobQueue } from '../../src/core/jobQueue.js';
import {
  composeMiddleware,
  resetEntitlementCache,
  withAuth,
  withEntitlement,
  withIdempotency,
  withRateLimit,
  withValidation,
} from '../../src/core/middleware/chain.js';
import { SubmitClaimInput } from '../../src/modules/claims/schemas.js';
import { handleSubmitClaim } from '../../src/modules/claims/submitClaim.js';
import { verifyEvidenceTaskHandler } from '../../src/modules/evidence/verifyEvidenceJob.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

const claimFormJson = JSON.parse(
  readFileSync(
    resolve(
      __dirname,
      '../../../../../apps/mobile/assets/forms/claim_form.v1.json',
    ),
    'utf8',
  ),
);

const emulatorConfigured = Boolean(
  process.env.FIRESTORE_EMULATOR_HOST &&
    process.env.FIREBASE_STORAGE_EMULATOR_HOST,
);

const describeIfEmulator = emulatorConfigured ? describe : describe.skip;

describeIfEmulator('Journey J1 Backend Integration (Emulators)', () => {
  const projectId =
    process.env.GCLOUD_PROJECT ||
    process.env.FIREBASE_PROJECT_ID ||
    'accitrack-dev';

  let db: FirebaseFirestore.Firestore;
  let bucket: ReturnType<ReturnType<typeof getStorage>['bucket']>;

  const uid = 'usr_j1_driver_01';
  const evidenceSpecs = [
    { id: '11111111-1111-4111-8111-111111111101', slot: 'plate_closeup', type: 'plate' },
    { id: '11111111-1111-4111-8111-111111111102', slot: 'scene_photos', type: 'scene' },
    { id: '11111111-1111-4111-8111-111111111103', slot: 'scene_photos', type: 'scene' },
    { id: '11111111-1111-4111-8111-111111111104', slot: 'damage_photos', type: 'damage' },
    { id: '11111111-1111-4111-8111-111111111105', slot: 'damage_photos', type: 'damage' },
    { id: '11111111-1111-4111-8111-111111111106', slot: 'constat_front', type: 'constat' },
    { id: '11111111-1111-4111-8111-111111111107', slot: 'constat_back', type: 'constat' },
  ] as const;

  beforeAll(() => {
    if (getApps().length === 0) {
      initializeApp({
        projectId,
        storageBucket: `${projectId}.appspot.com`,
      });
    }
    db = getFirestore();
    bucket = getStorage().bucket();
  });

  beforeEach(async () => {
    resetEntitlementCache();
    // Clean counters, claims, idempotency, rateLimits, and users docs used in J1.
    const cols = ['claims', 'counters', 'idempotency', 'rateLimits', 'auditLogs'];
    for (const col of cols) {
      const snap = await db.collection(col).limit(50).get();
      await Promise.all(snap.docs.map((d) => d.ref.delete()));
    }

    await db.collection('config').doc('app').set({
      subscriptionEnforcement: 'hard',
      updatedAt: FieldValue.serverTimestamp(),
    });
    await db.collection('insurers').doc('ins_atlas').set({
      name: 'Assurances Atlas',
      declarationDeadlineDays: 7,
      active: true,
    });
    await db.collection('users').doc(uid).set({
      displayName: 'Karim Benali',
      role: 'driver',
    });
    await db
      .collection('users')
      .doc(uid)
      .collection('subscription')
      .doc('current')
      .set({
        planId: 'plan_plus',
        status: 'active',
        validUntil: Timestamp.fromDate(new Date('2027-01-01T00:00:00Z')),
        entitlements: { features: ['claims', 'chat', 'tow'] },
      });
    await db.collection('vehicles').doc('veh_j1').set({
      ownerUid: uid,
      insurerId: 'ins_atlas',
      branchId: 'br_atlas_01',
      plate: '12345-116-16',
      make: 'Renault',
      model: 'Clio',
      year: 2021,
      policyNumber: 'POL-2026-01',
      verificationStatus: 'unverified',
    });
    await db.collection('formSchemas').doc('claim_default').set({
      currentVersion: 1,
      status: 'active',
    });
    await db
      .collection('formSchemas')
      .doc('claim_default')
      .collection('versions')
      .doc('1')
      .set({
        status: 'active',
        schema: claimFormJson,
      });
  });

  it('runs full staging upload -> submitClaim -> idempotent repeat -> verifyEvidenceJob -> awaiting_review', async () => {
    const uploadedPayloads = [];
    for (let i = 0; i < evidenceSpecs.length; i++) {
      const spec = evidenceSpecs[i];
      const mainBytes = Buffer.from(`RIFF\x0c\x00\x00\x00WEBPVP8_${i}`);
      const thumbBytes = Buffer.from(`RIFF\x0c\x00\x00\x00THUMB_${i}`);
      const sha256 = createHash('sha256').update(mainBytes).digest('hex');

      const mainPath = `staging/${uid}/${spec.id}.webp`;
      const thumbPath = `staging/${uid}/${spec.id}_thumb.webp`;
      await bucket.file(mainPath).save(mainBytes, {
        contentType: 'image/webp',
        metadata: { metadata: { sha256, evidenceId: spec.id } },
      });
      await bucket.file(thumbPath).save(thumbBytes, {
        contentType: 'image/webp',
        metadata: { metadata: { evidenceId: spec.id, kind: 'thumb' } },
      });

      uploadedPayloads.push({
        evidenceId: spec.id,
        slotKey: spec.slot,
        type: spec.type,
        stagingPath: mainPath,
        thumbStagingPath: thumbPath,
        sha256,
        originalSha256: sha256,
        width: 1600,
        height: 1200,
        sizeBytes: mainBytes.length,
        capturedAt: '2026-06-15T13:00:00.000Z',
        gps: { lat: 36.7538, lng: 3.0588, accuracyM: 12 },
      });
    }

    const verifyPayloads: Array<{
      claimId: string;
      evidenceId: string;
      storagePath: string;
      expectedSha256: string;
    }> = [];
    const jobQueue: JobQueue = {
      enqueueVerifyEvidence: async (p) => {
        verifyPayloads.push(p);
      },
      enqueueNotification: async () => {},
    };

    const clientRequestId = '99999999-9999-4999-8999-999999999999';
    const requestData = {
      clientRequestId,
      schemaId: 'claim_default',
      schemaVersion: 1,
      vehicleId: 'veh_j1',
      answers: {
        vehicle: 'veh_j1',
        party_side: 'A',
        accident_at: '2026-06-15 13:00',
        accident_location: { lat: 36.7538, lng: 3.0588, address: 'Algiers' },
        other_damage: false,
        insured_name: 'Karim Benali',
        insured_address: '12 Rue Didouche Mourad',
        insured_phone: '0550123456',
        insurer_name: 'Assurances Atlas',
        policy_number: 'POL-2026-01',
        certificate_valid_from: '2026-01-01',
        certificate_valid_to: '2026-12-31',
        driver_is_insured: true,
        licence_number: 'LIC-16-9988',
        licence_issued_on: '2020-05-10',
        licence_issued_wilaya: '16',
        licence_category: 'B',
        driver_birth_date: '1992-03-14',
        driver_habitual: true,
        driver_lives_with_insured: true,
        no_other_vehicle: true,
        circumstances: ['1'],
        vehicle_kind: 'car',
        gendarmerie_report: false,
        police_report: false,
        injuries: false,
        garage_place: 'Algiers',
        inspection_place: 'Atlas Bab Ezzouar',
        inspection_at: '2026-06-16 10:00',
        inspection_phone: '0550123456',
        vehicle_stolen: false,
        vehicle_pledged: false,
        heavy_vehicle: false,
        towing_other: false,
        additional_notes: '  Verbatim emulator notes  ',
        declaration_accepted: true,
        signature: {
          v: 1,
          w: 320,
          h: 180,
          strokes: [[[10, 20], [50, 40]]],
        },
      },
      groups: {},
      evidence: uploadedPayloads,
      declaration: {
        acceptedAt: '2026-06-15T14:29:00.000Z',
        textVersion: 'v1',
      },
    };

    const fixedNow = new Date('2026-06-15T14:30:00.000Z');
    const pipeline = composeMiddleware(
      [
        withAuth(['driver']),
        withRateLimit('submitClaim', { limit: 5, windowSec: 3600 }),
        withEntitlement('claims'),
        withValidation(SubmitClaimInput),
        withIdempotency(),
      ],
      (c) => handleSubmitClaim(c, { jobQueue }),
    );

    const ctx1: Ctx = {
      req: { data: requestData } as any,
      uid,
      role: 'driver',
      claims: { role: 'driver' },
      db,
      clock: { now: () => fixedNow },
    };

    const res1 = (await pipeline(ctx1)) as Record<string, unknown>;
    expect(res1.claimNumber).toBe('ACC-2026-000001');
    expect(res1.status).toBe('submitted');

    const claimId = String(res1.claimId);
    const claimSnap = await db.collection('claims').doc(claimId).get();
    expect(claimSnap.exists).toBe(true);
    expect(claimSnap.data()?.driverUid).toBe(uid);

    // Staging objects must be cleaned up.
    const [stagingStillExists] = await bucket
      .file(`staging/${uid}/${evidenceSpecs[0].id}.webp`)
      .exists();
    expect(stagingStillExists).toBe(false);

    // Repeat submission with same clientRequestId returns cached result.
    const res2 = (await pipeline({ ...ctx1 })) as Record<string, unknown>;
    expect(res2).toEqual(res1);
    const counterSnap = await db.collection('counters').doc('claims_2026').get();
    expect(counterSnap.data()?.seq).toBe(1);

    // Execute verifyEvidenceJob for all 7 uploaded photos -> transitions to awaiting_review.
    expect(verifyPayloads).toHaveLength(7);
    for (const p of verifyPayloads) {
      await verifyEvidenceTaskHandler(p, { db });
    }
    const finalClaimSnap = await db.collection('claims').doc(claimId).get();
    expect(finalClaimSnap.data()?.status).toBe('awaiting_review');

    // Verify mismatch flags claim without auto-rejecting.
    const corruptMain = Buffer.from('TAMPERED_BYTES');
    await bucket
      .file(`claims/${claimId}/evidence/${evidenceSpecs[0].id}.webp`)
      .save(corruptMain, { contentType: 'image/webp' });
    await db
      .collection('claims')
      .doc(claimId)
      .update({ status: 'submitted', hasIntegrityMismatch: false });
    await db
      .collection('claims')
      .doc(claimId)
      .collection('evidence')
      .doc(evidenceSpecs[0].id)
      .update({ integrity: { status: 'pending' } });

    const mismatchRes = await verifyEvidenceTaskHandler(verifyPayloads[0], {
      db,
    });
    expect(mismatchRes.status).toBe('mismatch');
    const flaggedClaim = await db.collection('claims').doc(claimId).get();
    expect(flaggedClaim.data()?.hasIntegrityMismatch).toBe(true);
    expect(flaggedClaim.data()?.status).toBe('awaiting_review');
  });
});
