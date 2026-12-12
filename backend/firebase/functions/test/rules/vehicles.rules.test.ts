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

describe('Firestore Rules - Vehicles Collection (S3.6)', () => {
  let testEnv: RulesTestEnvironment;

  const driver1Uid = 'usr_driver_01';
  const driver2Uid = 'usr_driver_02';
  const adjusterAtlasUid = 'usr_adj_atlas';
  const adjusterSaaUid = 'usr_adj_saa';
  const adminAtlasUid = 'usr_admin_atlas';

  const validVehicleData = {
    ownerUid: driver1Uid,
    plate: '12345-116-16',
    plateKey: '12345-116-16',
    make: 'Renault',
    model: 'Clio 4',
    year: 2016,
    insurerId: 'ins_atlas',
    policyNumber: 'POL-123456',
    policyExpiry: new Date('2027-01-01'),
    isPrimary: true,
    policyVerification: { status: 'unverified' },
    createdAt: new Date('2026-01-01'),
    updatedAt: new Date('2026-01-01'),
  };

  beforeAll(async () => {
    const rulesPath = resolve(process.cwd(), '../firestore.rules');
    const rules = readFileSync(rulesPath, 'utf8');

    testEnv = await initializeTestEnvironment({
      projectId: 'demo-accitrack-vehicles-rules-test',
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

    // Seed test vehicle
    await testEnv.withSecurityRulesDisabled(async (context) => {
      const db = context.firestore();
      await setDoc(doc(db, 'vehicles', 'veh_driver1'), validVehicleData);
    });
  });

  it('allows owner driver to read their own vehicle', async () => {
    const driverCtx = testEnv.authenticatedContext(driver1Uid, {
      role: 'driver',
    });
    const snap = await assertSucceeds(
      getDoc(doc(driverCtx.firestore(), 'vehicles', 'veh_driver1')),
    );
    expect(snap.exists()).toBe(true);
  });

  it('denies driver from reading other driver vehicles', async () => {
    const driver2Ctx = testEnv.authenticatedContext(driver2Uid, {
      role: 'driver',
    });
    await assertFails(
      getDoc(doc(driver2Ctx.firestore(), 'vehicles', 'veh_driver1')),
    );
  });

  it('strictly DENIES driver from creating a vehicle (company/admin-managed)', async () => {
    const driverCtx = testEnv.authenticatedContext(driver1Uid, {
      role: 'driver',
    });
    await assertFails(
      setDoc(doc(driverCtx.firestore(), 'vehicles', 'veh_driver1_new'), {
        ...validVehicleData,
        policyVerification: { status: 'unverified' },
      }),
    );
  });

  it('strictly DENIES driver from updating their vehicle via client SDK', async () => {
    const driverCtx = testEnv.authenticatedContext(driver1Uid, {
      role: 'driver',
    });
    await assertFails(
      updateDoc(doc(driverCtx.firestore(), 'vehicles', 'veh_driver1'), {
        model: 'Clio 5',
        updatedAt: new Date(),
      }),
    );
  });

  it('strictly DENIES client vehicle deletion (deleteVehicle callable only)', async () => {
    const driverCtx = testEnv.authenticatedContext(driver1Uid, {
      role: 'driver',
    });
    await assertFails(
      deleteDoc(doc(driverCtx.firestore(), 'vehicles', 'veh_driver1')),
    );
  });

  it('allows staff (adjuster) of same insurer to read vehicle', async () => {
    const adjusterCtx = testEnv.authenticatedContext(adjusterAtlasUid, {
      role: 'adjuster',
      insurerId: 'ins_atlas',
    });
    const snap = await assertSucceeds(
      getDoc(doc(adjusterCtx.firestore(), 'vehicles', 'veh_driver1')),
    );
    expect(snap.exists()).toBe(true);
  });

  it('denies staff (adjuster) of different insurer from reading vehicle (tenant isolation)', async () => {
    const adjusterCtx = testEnv.authenticatedContext(adjusterSaaUid, {
      role: 'adjuster',
      insurerId: 'ins_saa',
    });
    await assertFails(
      getDoc(doc(adjusterCtx.firestore(), 'vehicles', 'veh_driver1')),
    );
  });

  it('allows admin of same insurer to read vehicle', async () => {
    const adminCtx = testEnv.authenticatedContext(adminAtlasUid, {
      role: 'admin',
      insurerId: 'ins_atlas',
    });
    const snap = await assertSucceeds(
      getDoc(doc(adminCtx.firestore(), 'vehicles', 'veh_driver1')),
    );
    expect(snap.exists()).toBe(true);
  });

  it('strictly DENIES admin from writing/updating vehicle (admin is read-only)', async () => {
    const adminCtx = testEnv.authenticatedContext(adminAtlasUid, {
      role: 'admin',
      insurerId: 'ins_atlas',
    });
    await assertFails(
      updateDoc(doc(adminCtx.firestore(), 'vehicles', 'veh_driver1'), {
        model: 'Modified by admin',
      }),
    );
    await assertFails(
      setDoc(doc(adminCtx.firestore(), 'vehicles', 'veh_admin_new'), {
        ...validVehicleData,
      }),
    );
    await assertFails(
      deleteDoc(doc(adminCtx.firestore(), 'vehicles', 'veh_driver1')),
    );
  });
});
