import path from 'node:path';
import { initializeApp, getApps } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore, FieldValue, Timestamp } from 'firebase-admin/firestore';
import { createStaffAccounts } from './create_staff.ts';
import { publishFormSchema } from './publish_form_schema.ts';

if (!process.env.FIREBASE_AUTH_EMULATOR_HOST) {
  process.env.FIREBASE_AUTH_EMULATOR_HOST = 'localhost:9099';
}
if (!process.env.FIRESTORE_EMULATOR_HOST) {
  process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8085';
}

const projectId =
  process.env.GCLOUD_PROJECT ||
  process.env.FIREBASE_PROJECT_ID ||
  'accitrack-dev';

const app = getApps().length === 0
  ? initializeApp({ projectId })
  : getApps()[0];

const db = getFirestore(app);

export async function seedDevData() {
  console.log('--- Seeding Reference Data into Firestore Emulator ---');
  console.log(`  Firestore: ${process.env.FIRESTORE_EMULATOR_HOST}`);
  console.log('');

  const insurerId = 'ins_atlas';
  await db.collection('insurers').doc(insurerId).set({
    id: insurerId,
    name: 'Assurances Atlas',
    supportPhone: '+213 21 00 00 00',
    declarationDeadlineDays: 7,
    active: true,
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  }, { merge: true });
  console.log(`✓ Seeded insurer: Assurances Atlas (${insurerId})`);

  const betaInsurerId = 'ins_beta';
  await db.collection('insurers').doc(betaInsurerId).set({
    id: betaInsurerId,
    name: 'Assurances Beta',
    supportPhone: '+213 21 55 00 00',
    declarationDeadlineDays: 7,
    active: true,
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  }, { merge: true });
  console.log(`✓ Seeded insurer: Assurances Beta (${betaInsurerId})`);

  const branches = [
    {
      id: 'br_atlas_01',
      insurerId: 'ins_atlas',
      name: 'Atlas Bab Ezzouar',
      address: 'Cité 1200 logts, Bab Ezzouar, Alger',
      wilayaCode: 16,
      lat: 36.7210,
      lng: 3.1820,
      phone: '+213 23 80 00 01',
      hoursText: 'Sun-Thu 08:30-16:30',
      active: true,
    },
    {
      id: 'br_atlas_02',
      insurerId: 'ins_atlas',
      name: 'Atlas Oran Centre',
      address: "10 Rue Larbi Ben M'hidi, Oran",
      wilayaCode: 31,
      lat: 35.6987,
      lng: -0.6349,
      phone: '+213 41 20 00 02',
      hoursText: 'Sun-Thu 08:30-16:30',
      active: true,
    },
    {
      id: 'br_beta_01',
      insurerId: 'ins_beta',
      name: 'Beta Hydra',
      address: '24 Rue Yahia Mazouni, Hydra, Alger',
      wilayaCode: 16,
      lat: 36.7435,
      lng: 3.0412,
      phone: '+213 23 50 00 01',
      hoursText: 'Sun-Thu 08:30-16:30',
      active: true,
    },
  ];

  for (const branch of branches) {
    await db.collection('branches').doc(branch.id).set({
      ...branch,
      createdAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    }, { merge: true });
    console.log(`✓ Seeded branch: ${branch.name} (${branch.id})`);
  }

  const planId = 'plan_plus';
  await db.collection('plans').doc(planId).set({
    id: planId,
    name: 'AcciTrack Plus',
    tier: 'plus',
    features: ['claims', 'tow', 'storage', 'chat'],
    limits: {
      maxVehicles: 3,
      storageDays: 30,
    },
    pricesDzd: {
      year: 4500,
    },
    active: true,
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  }, { merge: true });
  console.log(`✓ Seeded plan: AcciTrack Plus (${planId})`);

  await db.collection('config').doc('app').set({
    subscriptionEnforcement: 'soft',
    updatedAt: FieldValue.serverTimestamp(),
  }, { merge: true });
  console.log('✓ Seeded config/app (subscriptionEnforcement: soft)');

  console.log('');
  console.log('--- Publishing Claim Form Schema ---');
  const schemaPath = path.resolve(
    import.meta.dirname,
    '../apps/mobile/assets/forms/claim_form.v1.json',
  );
  const schemaRes = await publishFormSchema(schemaPath);
  console.log(
    schemaRes.alreadyExists
      ? `✓ Form schema ${schemaRes.schemaId} v${schemaRes.version} already published`
      : `✓ Published form schema ${schemaRes.schemaId} v${schemaRes.version}`,
  );

  console.log('');
  console.log('--- Seeding Test Accounts from create_staff.ts ---');
  await createStaffAccounts();

  try {
    const cusUser = await getAuth(app).getUserByEmail('CUS-001@id.accitrack.app');
    const validUntil = Timestamp.fromDate(
      new Date(Date.now() + 365 * 86_400_000),
    );
    await db.collection('vehicles').doc('veh_dev_01').set({
      id: 'veh_dev_01',
      ownerUid: cusUser.uid,
      plate: '12345-116-16',
      plateKey: '12345-116-16',
      make: 'Renault',
      model: 'Clio',
      year: 2021,
      insurerId: insurerId,
      insurerName: 'Assurances Atlas',
      branchId: 'br_atlas_01',
      policyNumber: 'POL-2026-0001',
      policyExpiry: validUntil,
      isPrimary: true,
      policyVerification: { status: 'verified' },
      createdAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    }, { merge: true });
    await db
      .collection('users')
      .doc(cusUser.uid)
      .collection('subscription')
      .doc('current')
      .set({
        planId,
        status: 'active',
        validFrom: FieldValue.serverTimestamp(),
        validUntil,
        source: 'script',
        entitlements: {
          features: ['claims', 'tow', 'storage', 'chat'],
          limits: { maxVehicles: 3 },
        },
        updatedAt: FieldValue.serverTimestamp(),
      }, { merge: true });
    console.log(`✓ Seeded primary vehicle veh_dev_01 & subscription for CUS-001 (${cusUser.uid})`);

    const nowTs = FieldValue.serverTimestamp();
    const atlasClaimRef = db.collection('claims').doc('clm_atlas_awaiting');
    await atlasClaimRef.set({
      claimNumber: 'ACC-2026-000101',
      driverUid: cusUser.uid,
      driverName: 'Karim Benali',
      driverPhone: '+213555123456',
      vehicleId: 'veh_dev_01',
      plateKey: '12345-116-16',
      vehicleLabel: 'Renault Clio 2021',
      insurerId: 'ins_atlas',
      branchId: 'br_atlas_01',
      status: 'awaiting_review',
      statusUpdatedAt: nowTs,
      submittedAt: nowTs,
      hasInjuries: false,
      evidenceCount: 1,
      addedLaterCount: 0,
      policyVerification: { status: 'unverified' },
      unreadForDriver: 0,
      unreadForStaff: 1,
      formSchemaId: 'claim_default',
      formSchemaVersion: 1,
      clientRequestId: 'seed-atlas-0101',
      schemaVersion: 1,
      createdAt: nowTs,
      updatedAt: nowTs,
    }, { merge: true });
    await atlasClaimRef.collection('sections').doc('answers').set({
      answers: {
        party_side: 'A',
        accident_location: { lat: 36.7538, lng: 3.0588, address: 'Algiers Centre' },
        injuries: false,
      },
      groups: {},
      vehicleSnapshot: { id: 'veh_dev_01', plate: '12345-116-16', policyNumber: 'POL-2026-0001' },
      notes: 'Seeded Atlas awaiting_review claim.',
      updatedAt: nowTs,
    }, { merge: true });
    await atlasClaimRef.collection('events').doc('evt_1').set({
      type: 'claim_awaiting_review',
      actorUid: 'system',
      actorRole: 'system',
      from: 'submitted',
      to: 'awaiting_review',
      payload: {},
      at: nowTs,
    }, { merge: true });

    const betaClaimRef = db.collection('claims').doc('clm_beta_awaiting');
    await betaClaimRef.set({
      claimNumber: 'ACC-2026-000201',
      driverUid: cusUser.uid,
      driverName: 'Karim Benali',
      driverPhone: '+213555123456',
      vehicleId: 'veh_dev_01',
      plateKey: '12345-116-16',
      vehicleLabel: 'Renault Clio 2021',
      insurerId: 'ins_beta',
      branchId: 'br_beta_01',
      status: 'awaiting_review',
      statusUpdatedAt: nowTs,
      submittedAt: nowTs,
      hasInjuries: true,
      evidenceCount: 1,
      addedLaterCount: 0,
      policyVerification: { status: 'unverified' },
      unreadForDriver: 0,
      unreadForStaff: 1,
      formSchemaId: 'claim_default',
      formSchemaVersion: 1,
      clientRequestId: 'seed-beta-0201',
      schemaVersion: 1,
      createdAt: nowTs,
      updatedAt: nowTs,
    }, { merge: true });
    console.log('✓ Seeded sample Atlas (clm_atlas_awaiting) and Beta (clm_beta_awaiting) claims');
  } catch (err) {
    console.warn('Skipped seeding CUS-001 vehicle:', err);
  }

  console.log('\n✓ seed_dev completed successfully!');
}

if (
  process.argv[1]?.endsWith('seed_dev.ts') ||
  process.argv[1]?.endsWith('seed_dev.js')
) {
  seedDevData()
    .then(() => process.exit(0))
    .catch((err) => {
      console.error('Error seeding dev data:', err);
      process.exit(1);
    });
}
