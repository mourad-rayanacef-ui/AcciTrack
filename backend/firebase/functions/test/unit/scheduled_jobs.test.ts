import { describe, expect, it } from 'vitest';
import type { JobQueue, SendNotificationTaskPayload } from '../../src/core/jobQueue.js';
import { handleRunScheduledRequest } from '../../src/modules/maintenance/runScheduledNow.js';
import { runExpireSubscriptions } from '../../src/modules/subscription/expireSubscriptions.js';
import { runPolicyExpiryReminders } from '../../src/modules/vehicles/policyExpiryReminders.js';

function createFakeJobQueue() {
  const notifications: SendNotificationTaskPayload[] = [];
  const queue: JobQueue = {
    enqueueVerifyEvidence: async () => {},
    enqueueNotification: async (payload) => {
      notifications.push(payload);
    },
  };
  return { queue, notifications };
}

function setNested(obj: Record<string, unknown>, dottedKey: string, val: unknown) {
  const parts = dottedKey.split('.');
  let cur: Record<string, unknown> = obj;
  for (let i = 0; i < parts.length - 1; i++) {
    const p = parts[i]!;
    if (!cur[p] || typeof cur[p] !== 'object') {
      cur[p] = {};
    }
    cur = cur[p] as Record<string, unknown>;
  }
  cur[parts[parts.length - 1]!] = val;
}

function createFakeSubscriptionDb(
  docs: Array<{ uid: string; data: Record<string, unknown> }>,
) {
  const records = docs.map((d) => ({
    uid: d.uid,
    data: { ...d.data },
  }));

  const db = {
    collectionGroup: (name: string) => {
      if (name !== 'subscription') throw new Error(`Unexpected group ${name}`);
      return {
        where: () => ({
          get: async () => ({
            docs: records.map((rec) => ({
              id: 'current',
              data: () => rec.data,
              ref: {
                parent: { parent: { id: rec.uid } },
                update: async (patch: Record<string, unknown>) => {
                  for (const [k, v] of Object.entries(patch)) {
                    if (k.includes('.')) {
                      setNested(rec.data, k, v);
                    } else {
                      rec.data[k] = v;
                    }
                  }
                },
              },
            })),
          }),
        }),
      };
    },
  };

  return {
    db: db as unknown as FirebaseFirestore.Firestore,
    records,
  };
}

function createFakeVehiclesDb(
  docs: Array<{ id: string; data: Record<string, unknown> }>,
) {
  const records = docs.map((d) => ({
    id: d.id,
    data: { ...d.data },
  }));

  const db = {
    collection: (name: string) => {
      if (name !== 'vehicles') throw new Error(`Unexpected collection ${name}`);
      return {
        where: () => ({
          get: async () => ({
            docs: records.map((rec) => ({
              id: rec.id,
              data: () => rec.data,
              ref: {
                update: async (patch: Record<string, unknown>) => {
                  for (const [k, v] of Object.entries(patch)) {
                    if (k.includes('.')) {
                      setNested(rec.data, k, v);
                    } else {
                      rec.data[k] = v;
                    }
                  }
                },
              },
            })),
          }),
        }),
      };
    },
  };

  return {
    db: db as unknown as FirebaseFirestore.Firestore,
    records,
  };
}

describe('expireSubscriptions (S7.7)', () => {
  const now = new Date('2026-12-10T10:00:00.000Z');
  const dayMs = 24 * 60 * 60 * 1000;

  it('sends 7d and 1d reminders without duplicating on repeat runs', async () => {
    const { db, records } = createFakeSubscriptionDb([
      {
        uid: 'u_7d',
        data: {
          status: 'active',
          planId: 'driver_pro',
          validUntil: new Date(now.getTime() + 6 * dayMs),
          graceUntil: new Date(now.getTime() + 20 * dayMs),
        },
      },
      {
        uid: 'u_1d',
        data: {
          status: 'active',
          planId: 'driver_basic',
          validUntil: new Date(now.getTime() + 18 * 60 * 60 * 1000),
          graceUntil: new Date(now.getTime() + 15 * dayMs),
        },
      },
    ]);
    const { queue, notifications } = createFakeJobQueue();

    const first = await runExpireSubscriptions({ db, now, jobQueue: queue });
    expect(first).toEqual({
      scanned: 2,
      toGrace: 0,
      toExpired: 0,
      reminders7d: 1,
      reminders1d: 1,
    });
    expect(notifications.map((n) => n.args.templateVariant)).toEqual([
      'subscription_expiring_7d',
      'subscription_expiring_1d',
    ]);
    expect(notifications[0]?.deepLink).toBe('/settings/subscription');

    // Second run on the same day must be idempotent (remindersSent guard).
    const second = await runExpireSubscriptions({ db, now, jobQueue: queue });
    expect(second.reminders7d).toBe(0);
    expect(second.reminders1d).toBe(0);
    expect(notifications).toHaveLength(2);
    expect(records[0]?.data.status).toBe('active');
  });

  it('transitions active -> grace -> expired with fake clock progression', async () => {
    const validUntil = new Date('2026-12-09T00:00:00.000Z');
    const graceUntil = new Date('2026-12-16T00:00:00.000Z');
    const { db, records } = createFakeSubscriptionDb([
      {
        uid: 'u_sub',
        data: {
          status: 'active',
          planId: 'driver_pro',
          validUntil,
          graceUntil,
        },
      },
    ]);
    const { queue, notifications } = createFakeJobQueue();

    // T1: after validUntil, before graceUntil -> grace
    const step1 = await runExpireSubscriptions({
      db,
      now: new Date('2026-12-10T10:00:00.000Z'),
      jobQueue: queue,
    });
    expect(step1.toGrace).toBe(1);
    expect(step1.toExpired).toBe(0);
    expect(records[0]?.data.status).toBe('grace');
    expect(notifications).toHaveLength(0);

    // T2: after graceUntil -> expired + notification
    const step2 = await runExpireSubscriptions({
      db,
      now: new Date('2026-12-17T10:00:00.000Z'),
      jobQueue: queue,
    });
    expect(step2.toExpired).toBe(1);
    expect(records[0]?.data.status).toBe('expired');
    expect(notifications).toHaveLength(1);
    expect(notifications[0]?.args.templateVariant).toBe('subscription_expired');
  });
});

describe('policyExpiryReminders (S7.7)', () => {
  const now = new Date('2026-12-10T10:00:00.000Z');
  const dayMs = 24 * 60 * 60 * 1000;

  it('enqueues 30d and 7d reminders and skips deleted or distant policies', async () => {
    const { db } = createFakeVehiclesDb([
      {
        id: 'veh_30',
        data: {
          ownerUid: 'drv_1',
          plate: '00123-116-16',
          policyExpiry: new Date(now.getTime() + 25 * dayMs),
        },
      },
      {
        id: 'veh_7',
        data: {
          ownerUid: 'drv_2',
          plate: '00456-116-16',
          policyExpiry: new Date(now.getTime() + 5 * dayMs),
        },
      },
      {
        id: 'veh_deleted',
        data: {
          ownerUid: 'drv_3',
          plate: '99999-116-16',
          policyExpiry: new Date(now.getTime() + 3 * dayMs),
          deletedAt: now,
        },
      },
      {
        id: 'veh_far',
        data: {
          ownerUid: 'drv_4',
          plate: '88888-116-16',
          policyExpiry: new Date(now.getTime() + 60 * dayMs),
        },
      },
    ]);
    const { queue, notifications } = createFakeJobQueue();

    const first = await runPolicyExpiryReminders({ db, now, jobQueue: queue });
    expect(first.reminders30d).toBe(1);
    expect(first.reminders7d).toBe(1);
    expect(notifications).toHaveLength(2);
    expect(notifications[0]?.args.templateVariant).toBe('policy_expiry_30d');
    expect(notifications[1]?.args.templateVariant).toBe('policy_expiry_7d');
    expect(notifications[0]?.deepLink).toBe('/settings/vehicles');

    // Second run is deduped.
    const second = await runPolicyExpiryReminders({ db, now, jobQueue: queue });
    expect(second.reminders30d).toBe(0);
    expect(second.reminders7d).toBe(0);
    expect(notifications).toHaveLength(2);
  });
});

describe('runScheduledNow HTTP trigger (S7.7)', () => {
  function mockRes() {
    let statusCode = 0;
    let body: unknown;
    const res = {
      status(code: number) {
        statusCode = code;
        return res;
      },
      json(b: unknown) {
        body = b;
      },
    };
    return {
      res,
      getStatus: () => statusCode,
      getBody: () => body,
    };
  }

  it('rejects 403 outside the Firebase Emulator Suite', async () => {
    const m = mockRes();
    await handleRunScheduledRequest(
      { query: { job: 'expireSubscriptions' } },
      m.res,
      { isEmulator: false },
    );
    expect(m.getStatus()).toBe(403);
    expect(m.getBody()).toEqual({ error: 'emulator_only' });
  });

  it('returns 400 on unknown job in emulator mode', async () => {
    const m = mockRes();
    await handleRunScheduledRequest(
      { query: { job: 'badJob' } },
      m.res,
      { isEmulator: true },
    );
    expect(m.getStatus()).toBe(400);
  });

  it('invokes expireSubscriptions and policyExpiryReminders in emulator mode', async () => {
    const m1 = mockRes();
    await handleRunScheduledRequest(
      { query: { job: 'expireSubscriptions' } },
      m1.res,
      {
        isEmulator: true,
        expireFn: async () => ({
          scanned: 3,
          toGrace: 1,
          toExpired: 1,
          reminders7d: 1,
          reminders1d: 0,
        }),
      },
    );
    expect(m1.getStatus()).toBe(200);
    expect((m1.getBody() as { job: string }).job).toBe('expireSubscriptions');

    const m2 = mockRes();
    await handleRunScheduledRequest(
      { query: { job: 'policyExpiryReminders' } },
      m2.res,
      {
        isEmulator: true,
        policyRemindersFn: async () => ({
          scanned: 2,
          reminders30d: 1,
          reminders7d: 1,
        }),
      },
    );
    expect(m2.getStatus()).toBe(200);
    expect((m2.getBody() as { job: string }).job).toBe('policyExpiryReminders');
  });
});
