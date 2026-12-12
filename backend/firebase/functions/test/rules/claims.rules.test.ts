import {
  initializeTestEnvironment,
  RulesTestEnvironment,
  assertFails,
  assertSucceeds,
} from '@firebase/rules-unit-testing';
import { readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  limit,
  orderBy,
  query,
  setDoc,
  updateDoc,
  where,
} from 'firebase/firestore';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

describe('Claims & Operational Firestore Rules Tests (S6.7)', () => {
  let testEnv: RulesTestEnvironment;

  const ownerUid = 'usr_driver_claim_1';
  const otherUid = 'usr_driver_claim_2';
  const adjusterSameUid = 'usr_adj_atlas';
  const adjusterOtherUid = 'usr_adj_saa';
  const adminSameUid = 'usr_admin_atlas';
  const claimId = 'clm_rules_1';

  beforeAll(async () => {
    const rulesPath = resolve(__dirname, '../../../firestore.rules');
    const rules = readFileSync(rulesPath, 'utf8');

    testEnv = await initializeTestEnvironment({
      projectId: 'demo-accitrack-claims-rules',
      firestore: {
        host: '127.0.0.1',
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
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await setDoc(doc(db, 'claims', claimId), {
        claimNumber: 'ACC-2026-000001',
        driverUid: ownerUid,
        insurerId: 'ins_atlas',
        branchId: 'br_atlas_01',
        status: 'submitted',
        submittedAt: new Date('2026-12-01T10:00:00Z'),
      });
      await setDoc(doc(db, 'claims', claimId, 'sections', 'answers'), {
        answers: { party_side: 'A' },
      });
      await setDoc(doc(db, 'claims', claimId, 'evidence', 'ev_1'), {
        slotKey: 'plate_closeup',
        sha256: 'b'.repeat(64),
        uploadedAt: new Date('2026-12-01T10:00:00Z'),
      });
      await setDoc(doc(db, 'claims', claimId, 'events', 'evt_1'), {
        type: 'claim_submitted',
        at: new Date('2026-12-01T10:00:00Z'),
      });
      await setDoc(doc(db, 'claims', claimId, 'messages', 'msg_1'), {
        text: 'Hello adjuster',
      });
      await setDoc(doc(db, 'counters', 'claims_2026'), { seq: 1 });
      await setDoc(doc(db, 'idempotency', `${ownerUid}:k1`), { status: 'done' });
      await setDoc(doc(db, 'config', 'app'), { subscriptionEnforcement: 'soft' });
    });
  });

  it('allows owner driver to read claim & subcollections, denies all client writes', async () => {
    const db = testEnv
      .authenticatedContext(ownerUid, { role: 'driver' })
      .firestore();

    await assertSucceeds(getDoc(doc(db, 'claims', claimId)));
    await assertSucceeds(
      getDoc(doc(db, 'claims', claimId, 'sections', 'answers')),
    );
    await assertSucceeds(
      getDoc(doc(db, 'claims', claimId, 'evidence', 'ev_1')),
    );
    await assertSucceeds(
      getDoc(doc(db, 'claims', claimId, 'events', 'evt_1')),
    );
    await assertSucceeds(
      getDoc(doc(db, 'claims', claimId, 'messages', 'msg_1')),
    );

    await assertSucceeds(
      getDocs(
        query(
          collection(db, 'claims'),
          where('driverUid', '==', ownerUid),
          orderBy('submittedAt', 'desc'),
          limit(25),
        ),
      ),
    );
    await assertSucceeds(
      getDocs(
        query(
          collection(db, 'claims', claimId, 'events'),
          orderBy('at', 'asc'),
        ),
      ),
    );
    await assertSucceeds(
      getDocs(
        query(
          collection(db, 'claims', claimId, 'evidence'),
          orderBy('uploadedAt', 'asc'),
        ),
      ),
    );

    await assertFails(
      setDoc(doc(db, 'claims', 'clm_new'), {
        driverUid: ownerUid,
        status: 'submitted',
      }),
    );
    await assertFails(
      updateDoc(doc(db, 'claims', claimId), { status: 'approved' }),
    );
    await assertFails(deleteDoc(doc(db, 'claims', claimId)));
    await assertFails(
      setDoc(doc(db, 'claims', claimId, 'evidence', 'ev_2'), { foo: 'bar' }),
    );
  });

  it('denies unrelated drivers and cross-insurer staff', async () => {
    const otherDriver = testEnv
      .authenticatedContext(otherUid, { role: 'driver' })
      .firestore();
    const otherAdjuster = testEnv
      .authenticatedContext(adjusterOtherUid, {
        role: 'adjuster',
        insurerId: 'ins_saa',
      })
      .firestore();

    await assertFails(getDoc(doc(otherDriver, 'claims', claimId)));
    await assertFails(
      getDoc(doc(otherDriver, 'claims', claimId, 'sections', 'answers')),
    );
    await assertFails(getDoc(doc(otherAdjuster, 'claims', claimId)));
    await assertFails(
      getDoc(doc(otherAdjuster, 'claims', claimId, 'messages', 'msg_1')),
    );
  });

  it('allows same-insurer adjuster full read & admin read-only excluding chat messages', async () => {
    const adjusterDb = testEnv
      .authenticatedContext(adjusterSameUid, {
        role: 'adjuster',
        insurerId: 'ins_atlas',
      })
      .firestore();
    const adminDb = testEnv
      .authenticatedContext(adminSameUid, {
        role: 'admin',
        insurerId: 'ins_atlas',
      })
      .firestore();

    await assertSucceeds(getDoc(doc(adjusterDb, 'claims', claimId)));
    await assertSucceeds(
      getDoc(doc(adjusterDb, 'claims', claimId, 'messages', 'msg_1')),
    );
    await assertFails(
      updateDoc(doc(adjusterDb, 'claims', claimId), { status: 'under_review' }),
    );

    await assertSucceeds(getDoc(doc(adminDb, 'claims', claimId)));
    await assertSucceeds(
      getDoc(doc(adminDb, 'claims', claimId, 'evidence', 'ev_1')),
    );
    await assertFails(
      getDoc(doc(adminDb, 'claims', claimId, 'messages', 'msg_1')),
    );
    await assertFails(
      updateDoc(doc(adminDb, 'claims', claimId), { status: 'closed' }),
    );
  });

  it('denies all client access to operational collections and config/app', async () => {
    const driverDb = testEnv
      .authenticatedContext(ownerUid, { role: 'driver' })
      .firestore();

    await assertFails(getDoc(doc(driverDb, 'counters', 'claims_2026')));
    await assertFails(
      getDoc(doc(driverDb, 'idempotency', `${ownerUid}:k1`)),
    );
    await assertFails(getDoc(doc(driverDb, 'config', 'app')));
    await assertFails(
      setDoc(doc(driverDb, 'auditLogs', 'a1'), { action: 'spoof' }),
    );
  });

  it('enforces tenant isolation for insurer A vs insurer B adjusters and admins (S8.2)', async () => {
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await setDoc(doc(db, 'claims', 'clm_beta_1'), {
        claimNumber: 'ACC-2026-000099',
        driverUid: otherUid,
        insurerId: 'ins_beta',
        branchId: 'br_beta_01',
        status: 'awaiting_review',
        submittedAt: new Date('2026-12-02T10:00:00Z'),
      });
      await setDoc(doc(db, 'claims', 'clm_beta_1', 'infoResponses', 'ir_1'), {
        text: 'Beta response',
      });
    });

    const betaAdjuster = testEnv
      .authenticatedContext('usr_adj_beta', {
        role: 'adjuster',
        insurerId: 'ins_beta',
      })
      .firestore();
    const betaAdmin = testEnv
      .authenticatedContext('usr_admin_beta', {
        role: 'admin',
        insurerId: 'ins_beta',
      })
      .firestore();

    // Beta adjuster & admin can read Beta claims, cannot read Atlas claims.
    await assertSucceeds(getDoc(doc(betaAdjuster, 'claims', 'clm_beta_1')));
    await assertSucceeds(getDoc(doc(betaAdmin, 'claims', 'clm_beta_1')));
    await assertFails(getDoc(doc(betaAdjuster, 'claims', claimId)));
    await assertFails(getDoc(doc(betaAdmin, 'claims', claimId)));
    await assertFails(
      getDoc(doc(betaAdmin, 'claims', claimId, 'evidence', 'ev_1')),
    );
    await assertFails(
      getDocs(
        query(
          collection(betaAdjuster, 'claims'),
          where('insurerId', '==', 'ins_atlas'),
          orderBy('submittedAt', 'desc'),
          limit(25),
        ),
      ),
    );
    await assertFails(
      getDocs(
        query(
          collection(betaAdmin, 'claims'),
          where('insurerId', '==', 'ins_atlas'),
          orderBy('submittedAt', 'desc'),
          limit(25),
        ),
      ),
    );

    // Beta admin cannot write anything.
    await assertFails(
      setDoc(doc(betaAdmin, 'claims', 'clm_beta_1', 'events', 'evt_x'), {
        type: 'spoof',
      }),
    );
    await assertFails(
      setDoc(doc(betaAdmin, 'claims', 'clm_beta_1', 'infoResponses', 'ir_2'), {
        text: 'spoof',
      }),
    );
  });
});
