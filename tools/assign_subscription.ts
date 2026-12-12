import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore, FieldValue, Timestamp } from 'firebase-admin/firestore';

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

const app = initializeApp({
  projectId,
});

const auth = getAuth(app);
const db = getFirestore(app);

function parseArgs() {
  const args = process.argv.slice(2);
  const options: Record<string, string> = {};

  for (let i = 0; i < args.length; i++) {
    const arg = args[i];
    if (arg.startsWith('--')) {
      const key = arg.slice(2);
      const val = args[i + 1] && !args[i + 1].startsWith('--') ? args[++i] : 'true';
      options[key] = val;
    }
  }

  return options;
}

async function run() {
  const opts = parseArgs();

  const phone = opts.phone;
  const uidArg = opts.uid;

  if (!phone && !uidArg) {
    console.error('Usage: npm run assign-subscription -- (--phone <e164> | --uid <uid>) [--plan <planId>] [--status <status>] [--days <days>] [--features <list>]');
    console.error('Example: npm run assign-subscription -- --phone +213555123456 --status active --plan driver_pro');
    process.exit(1);
  }

  const planId = opts.plan || 'driver_pro';
  const status = opts.status || 'active';
  const source = opts.source || 'script';
  const days = parseInt(opts.days || '365', 10);
  const graceDays = parseInt(opts['grace-days'] || '14', 10);
  const features = (opts.features || 'claims,tow,chat,scene_capture')
    .split(',')
    .map((f) => f.trim())
    .filter(Boolean);
  const maxVehicles = parseInt(opts['max-vehicles'] || '5', 10);

  const now = new Date();
  const validUntil = new Date(now.getTime() + days * 24 * 60 * 60 * 1000);
  const graceUntil = new Date(validUntil.getTime() + graceDays * 24 * 60 * 60 * 1000);

  const subData = {
    planId,
    status,
    source,
    validFrom: Timestamp.fromDate(now),
    validUntil: Timestamp.fromDate(validUntil),
    graceUntil: Timestamp.fromDate(graceUntil),
    entitlements: {
      features,
      limits: {
        maxVehicles,
      },
    },
    updatedBy: 'tools/assign_subscription',
    updatedAt: FieldValue.serverTimestamp(),
  };

  let targetUid = uidArg;

  if (!targetUid && phone) {

    try {
      const user = await auth.getUserByPhoneNumber(phone);
      targetUid = user.uid;
      console.log(`Found existing user with phone ${phone}: uid=${targetUid}`);
    } catch {

      console.log(`No user currently registered with phone ${phone}. Writing to pendingSubscriptions/${phone}...`);
      await db.collection('pendingSubscriptions').doc(phone).set(subData);
      console.log(`✓ Attached pending subscription for ${phone}.`);
      console.log(`  When user signs in for the first time, completeProfile will automatically attach this subscription.`);
      console.log(JSON.stringify({ phone, ...subData }, null, 2));
      return;
    }
  }

  if (targetUid) {
    console.log(`Writing subscription to users/${targetUid}/subscription/current...`);
    await db
      .collection('users')
      .doc(targetUid)
      .collection('subscription')
      .doc('current')
      .set(subData, { merge: true });

    console.log(`✓ Subscription successfully assigned to user ${targetUid}!`);
    console.log(JSON.stringify({ uid: targetUid, ...subData }, null, 2));
  }
}

run()
  .then(() => process.exit(0))
  .catch((err) => {
    console.error('Failed to assign subscription:', err);
    process.exit(1);
  });
