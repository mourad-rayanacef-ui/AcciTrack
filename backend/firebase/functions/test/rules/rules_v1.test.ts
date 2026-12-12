import {
  initializeTestEnvironment,
  RulesTestEnvironment,
  assertFails,
  assertSucceeds,
} from '@firebase/rules-unit-testing';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { describe, it, beforeAll, afterAll, beforeEach } from 'vitest';
import { doc, getDoc, setDoc, updateDoc, deleteDoc } from 'firebase/firestore';

describe('Firestore Rules v1 Test Suite (S2.8)', () => {
  let testEnv: RulesTestEnvironment;

  beforeAll(async () => {
    // Read the exact firestore.rules file from backend/firebase/firestore.rules
    const rulesPath = resolve(process.cwd(), '../firestore.rules');
    const rules = readFileSync(rulesPath, 'utf8');

    testEnv = await initializeTestEnvironment({
      projectId: 'demo-accitrack-rules-test',
      firestore: {
        host: 'localhost',
        port: 8085,
        rules,
      },
    });
  });

  afterAll(async () => {
    if (testEnv) {
      await testEnv.cleanup();
    }
  });

  beforeEach(async () => {
    await testEnv.clearFirestore();
  });

  describe('users collection and sub-collections', () => {
    const driverUid = 'usr_driver_1';
    const otherUid = 'usr_driver_2';

    beforeEach(async () => {
      // Seed data using admin context
      await testEnv.withSecurityRulesDisabled(async (context) => {
        const db = context.firestore();
        await setDoc(doc(db, 'users', driverUid), {
          displayName: 'Karim Benali',
          locale: 'fr',
          role: 'driver',
          status: 'active',
          updatedAt: new Date(),
        });
        await setDoc(
          doc(db, 'users', driverUid, 'subscription', 'current'),
          {
            planId: 'driver_pro',
            status: 'active',
            validUntil: new Date(),
          },
        );
        await setDoc(
          doc(db, 'users', driverUid, 'notifications', 'notif_1'),
          {
            title: 'Welcome',
            readAt: null,
          },
        );
      });
    });

    it('allows owner to read own user document, denies other users and unauth', async () => {
      const ownerDb = testEnv
        .authenticatedContext(driverUid, { role: 'driver' })
        .firestore();
      const otherDb = testEnv
        .authenticatedContext(otherUid, { role: 'driver' })
        .firestore();
      const unauthDb = testEnv.unauthenticatedContext().firestore();

      await assertSucceeds(getDoc(doc(ownerDb, 'users', driverUid)));
      await assertFails(getDoc(doc(otherDb, 'users', driverUid)));
      await assertFails(getDoc(doc(unauthDb, 'users', driverUid)));
    });

    it('allows owner to update only permitted fields (displayName, locale, updatedAt)', async () => {
      const ownerDb = testEnv
        .authenticatedContext(driverUid, { role: 'driver' })
        .firestore();

      // Allowed update
      await assertSucceeds(
        updateDoc(doc(ownerDb, 'users', driverUid), {
          displayName: 'Karim B.',
          locale: 'ar',
          updatedAt: new Date(),
        }),
      );

      // Forbidden update (e.g. role escalation)
      await assertFails(
        updateDoc(doc(ownerDb, 'users', driverUid), {
          role: 'admin',
        }),
      );

      // Forbidden update (status)
      await assertFails(
        updateDoc(doc(ownerDb, 'users', driverUid), {
          status: 'suspended',
        }),
      );
    });

    it('denies client creation and deletion of user documents (completeProfile/deleteAccount only)', async () => {
      const ownerDb = testEnv
        .authenticatedContext(driverUid, { role: 'driver' })
        .firestore();

      await assertFails(
        setDoc(doc(ownerDb, 'users', 'new_user'), {
          displayName: 'Hacked',
        }),
      );

      await assertFails(deleteDoc(doc(ownerDb, 'users', driverUid)));
    });

    it('allows owner to read subscription/current, strictly DENIES any client write', async () => {
      const ownerDb = testEnv
        .authenticatedContext(driverUid, { role: 'driver' })
        .firestore();
      const otherDb = testEnv
        .authenticatedContext(otherUid, { role: 'driver' })
        .firestore();

      // Owner read: allowed
      await assertSucceeds(
        getDoc(doc(ownerDb, 'users', driverUid, 'subscription', 'current')),
      );

      // Other read: denied
      await assertFails(
        getDoc(doc(otherDb, 'users', driverUid, 'subscription', 'current')),
      );

      // Owner write: strictly denied
      await assertFails(
        setDoc(doc(ownerDb, 'users', driverUid, 'subscription', 'current'), {
          planId: 'fleet_premium',
          status: 'active',
        }),
      );

      // Owner update: strictly denied
      await assertFails(
        updateDoc(
          doc(ownerDb, 'users', driverUid, 'subscription', 'current'),
          {
            status: 'active',
          },
        ),
      );
    });

    it('allows owner to update only readAt on notifications', async () => {
      const ownerDb = testEnv
        .authenticatedContext(driverUid, { role: 'driver' })
        .firestore();

      // Updating readAt: allowed
      await assertSucceeds(
        updateDoc(
          doc(ownerDb, 'users', driverUid, 'notifications', 'notif_1'),
          {
            readAt: new Date(),
          },
        ),
      );

      // Updating title: denied
      await assertFails(
        updateDoc(
          doc(ownerDb, 'users', driverUid, 'notifications', 'notif_1'),
          {
            title: 'Tampered Title',
          },
        ),
      );

      // Client create notification: denied
      await assertFails(
        setDoc(
          doc(ownerDb, 'users', driverUid, 'notifications', 'notif_2'),
          {
            title: 'Fake Notification',
          },
        ),
      );
    });
  });

  describe('reference data (plans, insurers, branches, formSchemas)', () => {
    beforeEach(async () => {
      await testEnv.withSecurityRulesDisabled(async (context) => {
        const db = context.firestore();
        await setDoc(doc(db, 'plans', 'driver_pro'), {
          name: 'Pro',
        });
        await setDoc(doc(db, 'insurers', 'ins_saa'), {
          name: 'SAA',
        });
        await setDoc(doc(db, 'branches', 'br_01'), {
          name: 'Algiers Center',
        });
        await setDoc(doc(db, 'formSchemas', 'claim_v1'), {
          version: 1,
        });
        await setDoc(doc(db, 'formSchemas', 'claim_v1', 'versions', '1'), {
          steps: [],
        });
      });
    });

    it('allows any signed-in user to read, denies unauthenticated users', async () => {
      const authDb = testEnv
        .authenticatedContext('user_any', { role: 'driver' })
        .firestore();
      const unauthDb = testEnv.unauthenticatedContext().firestore();

      await assertSucceeds(getDoc(doc(authDb, 'plans', 'driver_pro')));
      await assertSucceeds(getDoc(doc(authDb, 'insurers', 'ins_saa')));
      await assertSucceeds(getDoc(doc(authDb, 'branches', 'br_01')));
      await assertSucceeds(getDoc(doc(authDb, 'formSchemas', 'claim_v1')));
      await assertSucceeds(
        getDoc(doc(authDb, 'formSchemas', 'claim_v1', 'versions', '1')),
      );

      await assertFails(getDoc(doc(unauthDb, 'plans', 'driver_pro')));
      await assertFails(getDoc(doc(unauthDb, 'insurers', 'ins_saa')));
      await assertFails(getDoc(doc(unauthDb, 'branches', 'br_01')));
    });

    it('strictly denies client writes on all reference data', async () => {
      const authDb = testEnv
        .authenticatedContext('user_any', { role: 'driver' })
        .firestore();

      await assertFails(
        setDoc(doc(authDb, 'plans', 'hacked'), { name: 'Free' }),
      );
      await assertFails(
        updateDoc(doc(authDb, 'insurers', 'ins_saa'), { name: 'Tampered' }),
      );
      await assertFails(deleteDoc(doc(authDb, 'branches', 'br_01')));
      await assertFails(
        setDoc(doc(authDb, 'formSchemas', 'claim_v1'), { version: 2 }),
      );
    });
  });

  describe('role claims, tenant isolation, and admin strictly read-only', () => {
    const adminUid = 'usr_admin_saa';
    const adjusterUid = 'usr_adj_saa';
    const otherInsurerAdminUid = 'usr_admin_star';

    beforeEach(async () => {
      await testEnv.withSecurityRulesDisabled(async (context) => {
        const db = context.firestore();
        await setDoc(doc(db, 'stats', 'stat_saa_20261127'), {
          insurerId: 'ins_saa',
          claimsCount: 42,
        });
        await setDoc(doc(db, 'vehicles', 'veh_saa_01'), {
          ownerUid: 'usr_driver_99',
          plate: '12345-123-16',
          insurerId: 'ins_saa',
          policyVerification: { status: 'verified' },
        });
      });
    });

    it('allows staff/admin of the same insurer to read stats and vehicles', async () => {
      const saaAdminDb = testEnv
        .authenticatedContext(adminUid, {
          role: 'admin',
          insurerId: 'ins_saa',
        })
        .firestore();
      const saaAdjusterDb = testEnv
        .authenticatedContext(adjusterUid, {
          role: 'adjuster',
          insurerId: 'ins_saa',
        })
        .firestore();

      await assertSucceeds(getDoc(doc(saaAdminDb, 'stats', 'stat_saa_20261127')));
      await assertSucceeds(getDoc(doc(saaAdjusterDb, 'stats', 'stat_saa_20261127')));
      await assertSucceeds(getDoc(doc(saaAdminDb, 'vehicles', 'veh_saa_01')));
    });

    it('enforces tenant isolation: denies staff/admin of different insurer', async () => {
      const starAdminDb = testEnv
        .authenticatedContext(otherInsurerAdminUid, {
          role: 'admin',
          insurerId: 'ins_star',
        })
        .firestore();

      // STAR admin cannot read SAA stats or vehicles
      await assertFails(getDoc(doc(starAdminDb, 'stats', 'stat_saa_20261127')));
      await assertFails(getDoc(doc(starAdminDb, 'vehicles', 'veh_saa_01')));
    });

    it('admin role is strictly read-only: denies creating or modifying data', async () => {
      const saaAdminDb = testEnv
        .authenticatedContext(adminUid, {
          role: 'admin',
          insurerId: 'ins_saa',
        })
        .firestore();

      // Admin CANNOT write to stats
      await assertFails(
        setDoc(doc(saaAdminDb, 'stats', 'stat_new'), {
          insurerId: 'ins_saa',
          claimsCount: 1,
        }),
      );

      // Admin CANNOT create or update vehicles
      await assertFails(
        updateDoc(doc(saaAdminDb, 'vehicles', 'veh_saa_01'), {
          plate: '54321-321-16',
        }),
      );

      // Admin CANNOT write to claims directly
      await assertFails(
        setDoc(doc(saaAdminDb, 'claims', 'claim_001'), {
          status: 'approved',
        }),
      );
    });
  });

  describe('operational collections: default deny for all clients', () => {
    it('denies any client read or write to operational collections', async () => {
      const driverDb = testEnv
        .authenticatedContext('usr_driver', { role: 'driver' })
        .firestore();
      const adminDb = testEnv
        .authenticatedContext('usr_admin', {
          role: 'admin',
          insurerId: 'ins_saa',
        })
        .firestore();

      const operationalPaths = [
        ['auditLogs', 'log_1'],
        ['rateLimits', 'rate_1'],
        ['idempotency', 'idem_1'],
        ['counters', 'count_1'],
        ['jobs', 'job_1'],
        ['failedJobs', 'failed_1'],
        ['geoCache', 'geo_1'],
        ['pendingSubscriptions', '+213555123456'],
      ];

      for (const [coll, id] of operationalPaths) {
        await assertFails(getDoc(doc(driverDb, coll, id)));
        await assertFails(setDoc(doc(driverDb, coll, id), { data: true }));
        await assertFails(getDoc(doc(adminDb, coll, id)));
        await assertFails(setDoc(doc(adminDb, coll, id), { data: true }));
      }
    });
  });
});
