import { FieldValue, getFirestore, type Firestore } from 'firebase-admin/firestore';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { REGION } from '../../config/regions.js';
import { daysUntil, parseFirestoreDate } from '../../core/dateUtils.js';
import { defaultJobQueue, type JobQueue } from '../../core/jobQueue.js';

export interface ExpireSubscriptionsDeps {
  db?: Firestore;
  now?: Date;
  jobQueue?: JobQueue;
}

export interface ExpireSubscriptionsSummary {
  scanned: number;
  toGrace: number;
  toExpired: number;
  reminders7d: number;
  reminders1d: number;
}

export async function runExpireSubscriptions(
  deps: ExpireSubscriptionsDeps = {},
): Promise<ExpireSubscriptionsSummary> {
  const db = deps.db ?? getFirestore();
  const now = deps.now ?? new Date();
  const jobQueue = deps.jobQueue ?? defaultJobQueue;

  const snap = await db
    .collectionGroup('subscription')
    .where('status', 'in', ['active', 'grace'])
    .get();

  const summary: ExpireSubscriptionsSummary = {
    scanned: 0,
    toGrace: 0,
    toExpired: 0,
    reminders7d: 0,
    reminders1d: 0,
  };

  for (const doc of snap.docs) {
    summary.scanned++;
    const data = doc.data() as Record<string, unknown>;
    const uid = doc.ref.parent.parent?.id ?? String(data.uid ?? '');
    const status = String(data.status ?? '');
    const planName = String(data.planName ?? data.planId ?? 'Plan');
    const validUntil = parseFirestoreDate(data.validUntil);
    const graceUntil = parseFirestoreDate(data.graceUntil);
    const remindersSent = (
      data.remindersSent && typeof data.remindersSent === 'object'
        ? data.remindersSent
        : {}
    ) as Record<string, unknown>;

    const updates: Record<string, unknown> = {};

    if (status === 'active' && validUntil) {
      if (now.getTime() >= validUntil.getTime()) {
        if (graceUntil && now.getTime() < graceUntil.getTime()) {
          updates.status = 'grace';
          updates.updatedBy = 'system:expireSubscriptions';
          updates.updatedAt = FieldValue.serverTimestamp();
          summary.toGrace++;
        } else {
          updates.status = 'expired';
          updates.updatedBy = 'system:expireSubscriptions';
          updates.updatedAt = FieldValue.serverTimestamp();
          summary.toExpired++;
          if (!remindersSent.expired && uid) {
            updates['remindersSent.expired'] = true;
            await jobQueue.enqueueNotification({
              uid,
              type: 'subscription_expiring',
              args: {
                templateVariant: 'subscription_expired',
                planName,
                daysLeft: 0,
              },
              deepLink: '/settings/subscription',
            });
          }
        }
      } else {
        const left = daysUntil(validUntil, now);
        if (left <= 1 && !remindersSent.d1 && uid) {
          updates['remindersSent.d1'] = true;
          summary.reminders1d++;
          await jobQueue.enqueueNotification({
            uid,
            type: 'subscription_expiring',
            args: {
              templateVariant: 'subscription_expiring_1d',
              planName,
              daysLeft: 1,
            },
            deepLink: '/settings/subscription',
          });
        } else if (left <= 7 && left > 1 && !remindersSent.d7 && uid) {
          updates['remindersSent.d7'] = true;
          summary.reminders7d++;
          await jobQueue.enqueueNotification({
            uid,
            type: 'subscription_expiring',
            args: {
              templateVariant: 'subscription_expiring_7d',
              planName,
              daysLeft: left,
            },
            deepLink: '/settings/subscription',
          });
        }
      }
    } else if (status === 'grace') {
      const deadline = graceUntil ?? validUntil;
      if (deadline && now.getTime() >= deadline.getTime()) {
        updates.status = 'expired';
        updates.updatedBy = 'system:expireSubscriptions';
        updates.updatedAt = FieldValue.serverTimestamp();
        summary.toExpired++;
        if (!remindersSent.expired && uid) {
          updates['remindersSent.expired'] = true;
          await jobQueue.enqueueNotification({
            uid,
            type: 'subscription_expiring',
            args: {
              templateVariant: 'subscription_expired',
              planName,
              daysLeft: 0,
            },
            deepLink: '/settings/subscription',
          });
        }
      }
    }

    if (Object.keys(updates).length > 0) {
      await doc.ref.update(updates);
    }
  }

  return summary;
}

export const expireSubscriptions = onSchedule(
  {
    region: REGION,
    schedule: 'every 24 hours',
    timeZone: 'Africa/Algiers',
  },
  async () => {
    await runExpireSubscriptions();
  },
);
