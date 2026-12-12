import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { deleteDoc, doc, getDoc, setDoc, updateDoc } from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';

describe('Firestore Rules - Form Schemas Collection (S5.8)', () => {
  let testEnv: RulesTestEnvironment;

  beforeAll(async () => {
    const rulesPath = resolve(import.meta.dirname, '../../../firestore.rules');
    const rules = readFileSync(rulesPath, 'utf8');

    testEnv = await initializeTestEnvironment({
      projectId: 'demo-accitrack-form-schemas-rules',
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
    const schemaJson = JSON.parse(
      readFileSync(
        resolve(
          import.meta.dirname,
          '../../../../../apps/mobile/assets/forms/claim_form.v1.json',
        ),
        'utf8',
      ),
    ) as Record<string, unknown>;

    await testEnv.withSecurityRulesDisabled(async (context) => {
      const db = context.firestore();
      await setDoc(doc(db, 'formSchemas', 'claim_default'), {
        schemaId: 'claim_default',
        currentVersion: 1,
        status: 'published',
      });
      await setDoc(
        doc(db, 'formSchemas', 'claim_default', 'versions', '1'),
        schemaJson,
      );
    });
  });

  it('allows signed-in drivers and staff to read schema metadata and version', async () => {
    const driverDb = testEnv
      .authenticatedContext('usr_driver_01', { role: 'driver' })
      .firestore();
    const staffDb = testEnv
      .authenticatedContext('usr_adj_01', { role: 'adjuster', insurerId: 'ins_atlas' })
      .firestore();

    const metaSnap = await assertSucceeds(
      getDoc(doc(driverDb, 'formSchemas', 'claim_default')),
    );
    expect(metaSnap.exists()).toBe(true);
    expect(metaSnap.data()?.currentVersion).toBe(1);

    const verSnap = await assertSucceeds(
      getDoc(doc(staffDb, 'formSchemas', 'claim_default', 'versions', '1')),
    );
    expect(verSnap.exists()).toBe(true);
    expect(verSnap.data()?.schemaId).toBe('claim_default');
  });

  it('denies unauthenticated users from reading or writing schemas', async () => {
    const unauthDb = testEnv.unauthenticatedContext().firestore();
    await assertFails(getDoc(doc(unauthDb, 'formSchemas', 'claim_default')));
    await assertFails(
      getDoc(doc(unauthDb, 'formSchemas', 'claim_default', 'versions', '1')),
    );
    await assertFails(
      setDoc(doc(unauthDb, 'formSchemas', 'claim_default'), {
        currentVersion: 99,
      }),
    );
  });

  it('denies all client writes (driver, staff, admin) on schema docs and versions', async () => {
    const contexts = [
      testEnv.authenticatedContext('usr_driver_01', { role: 'driver' }),
      testEnv.authenticatedContext('usr_adj_01', {
        role: 'adjuster',
        insurerId: 'ins_atlas',
      }),
      testEnv.authenticatedContext('usr_admin_01', {
        role: 'admin',
        insurerId: 'ins_atlas',
      }),
    ];

    for (const ctx of contexts) {
      const db = ctx.firestore();
      await assertFails(
        updateDoc(doc(db, 'formSchemas', 'claim_default'), {
          currentVersion: 2,
        }),
      );
      await assertFails(
        setDoc(doc(db, 'formSchemas', 'claim_default', 'versions', '2'), {
          schemaId: 'claim_default',
          version: 2,
        }),
      );
      await assertFails(
        deleteDoc(doc(db, 'formSchemas', 'claim_default', 'versions', '1')),
      );
    }
  });
});
