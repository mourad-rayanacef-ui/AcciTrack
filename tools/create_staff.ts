import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore, FieldValue } from 'firebase-admin/firestore';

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

interface StaffAccount {
  id: string;
  email: string;
  password: string;
  displayName: string;
  role: 'adjuster' | 'admin' | 'tow_driver' | 'driver';
  claims: Record<string, string>;
  userDoc: Record<string, unknown>;
}

const ACCOUNTS: StaffAccount[] = [
  {
    id: 'ADJ-001',
    email: 'ADJ-001@id.accitrack.app',
    password: 'AcciTrack2026!',
    displayName: 'Samir Mansouri',
    role: 'adjuster',
    claims: {
      role: 'adjuster',
      insurerId: 'ins_atlas',
      branchId: 'br_atlas_01',
    },
    userDoc: {
      fullName: 'Samir Mansouri',
      displayName: 'Samir Mansouri',
      role: 'adjuster',
      insurerId: 'ins_atlas',
      branchId: 'br_atlas_01',
      preferredLanguage: 'fr',
      consent: {
        version: 1,
        acceptedAt: FieldValue.serverTimestamp(),
        analytics: false,
      },
      status: 'active',
    },
  },
  {
    id: 'ADM-001',
    email: 'ADM-001@id.accitrack.app',
    password: 'AcciTrack2026!',
    displayName: 'Amina Dahmani',
    role: 'admin',
    claims: {
      role: 'admin',
      insurerId: 'ins_atlas',
    },
    userDoc: {
      fullName: 'Amina Dahmani',
      displayName: 'Amina Dahmani',
      role: 'admin',
      insurerId: 'ins_atlas',
      preferredLanguage: 'ar',
      consent: {
        version: 1,
        acceptedAt: FieldValue.serverTimestamp(),
        analytics: false,
      },
      status: 'active',
    },
  },
  {
    id: 'ADJ-BETA-001',
    email: 'ADJ-BETA-001@id.accitrack.app',
    password: 'AcciTrack2026!',
    displayName: 'Nabil Haddad',
    role: 'adjuster',
    claims: {
      role: 'adjuster',
      insurerId: 'ins_beta',
      branchId: 'br_beta_01',
    },
    userDoc: {
      fullName: 'Nabil Haddad',
      displayName: 'Nabil Haddad',
      role: 'adjuster',
      insurerId: 'ins_beta',
      branchId: 'br_beta_01',
      preferredLanguage: 'fr',
      consent: {
        version: 1,
        acceptedAt: FieldValue.serverTimestamp(),
        analytics: false,
      },
      status: 'active',
    },
  },
  {
    id: 'ADM-BETA-001',
    email: 'ADM-BETA-001@id.accitrack.app',
    password: 'AcciTrack2026!',
    displayName: 'Leila Cherifi',
    role: 'admin',
    claims: {
      role: 'admin',
      insurerId: 'ins_beta',
    },
    userDoc: {
      fullName: 'Leila Cherifi',
      displayName: 'Leila Cherifi',
      role: 'admin',
      insurerId: 'ins_beta',
      preferredLanguage: 'fr',
      consent: {
        version: 1,
        acceptedAt: FieldValue.serverTimestamp(),
        analytics: false,
      },
      status: 'active',
    },
  },
  {
    id: 'TOW-001',
    email: 'TOW-001@id.accitrack.app',
    password: 'AcciTrack2026!',
    displayName: 'Yacine Kaci',
    role: 'tow_driver',
    claims: {
      role: 'tow_driver',
      towProviderId: 'tow_express',
    },
    userDoc: {
      fullName: 'Yacine Kaci',
      displayName: 'Yacine Kaci',
      role: 'tow_driver',
      towProviderId: 'tow_express',
      preferredLanguage: 'fr',
      consent: {
        version: 1,
        acceptedAt: FieldValue.serverTimestamp(),
        analytics: false,
      },
      status: 'active',
    },
  },
  {
    id: 'CUS-001',
    email: 'CUS-001@id.accitrack.app',
    password: 'AcciTrack2026!',
    displayName: 'Karim Benali',
    role: 'driver',
    claims: {
      role: 'driver',
    },
    userDoc: {
      fullName: 'Karim Benali',
      displayName: 'Karim Benali',
      role: 'driver',
      preferredLanguage: 'ar',
      consent: {
        version: 1,
        acceptedAt: FieldValue.serverTimestamp(),
        analytics: false,
      },
      status: 'active',
    },
  },
];

export async function createStaffAccounts() {
  console.log('Connecting to Firebase Emulator:');
  console.log(`  Auth:      ${process.env.FIREBASE_AUTH_EMULATOR_HOST}`);
  console.log(`  Firestore: ${process.env.FIRESTORE_EMULATOR_HOST}`);
  console.log('');

  for (const acc of ACCOUNTS) {
    let uid: string;
    try {
      const existing = await auth.getUserByEmail(acc.email);
      uid = existing.uid;
      await auth.updateUser(uid, {
        password: acc.password,
        displayName: acc.displayName,
      });
      console.log(`Updated Auth user: ${acc.id} (${acc.email}) -> UID: ${uid}`);
    } catch {
      const created = await auth.createUser({
        email: acc.email,
        password: acc.password,
        displayName: acc.displayName,
      });
      uid = created.uid;
      console.log(`Created Auth user: ${acc.id} (${acc.email}) -> UID: ${uid}`);
    }

    await auth.setCustomUserClaims(uid, acc.claims);
    console.log(`  Set claims:`, acc.claims);

    await db.collection('users').doc(uid).set(
      {
        uid,
        email: acc.email,
        companyId: acc.id,
        ...acc.userDoc,
        createdAt: FieldValue.serverTimestamp(),
        updatedAt: FieldValue.serverTimestamp(),
      },
      { merge: true },
    );
    console.log(`  Upserted users/${uid} document in Firestore`);
  }

  console.log('\nAll staff and customer accounts created successfully!');
}

if (
  process.argv[1]?.endsWith('create_staff.ts') ||
  process.argv[1]?.endsWith('create_staff.js')
) {
  createStaffAccounts()
    .then(() => process.exit(0))
    .catch((err) => {
      console.error('Error creating staff accounts:', err);
      process.exit(1);
    });
}
