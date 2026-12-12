import { getFirestore, Timestamp, type Firestore } from 'firebase-admin/firestore';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { REGION } from '../../config/regions.js';
import { DAY_MS, daysUntil, parseFirestoreDate } from '../../core/dateUtils.js';
import { defaultJobQueue, type JobQueue } from '../../core/jobQueue.js';

export interface PolicyExpiryRemindersDeps {
  db?: Firestore;
  now?: Date;
  jobQueue?: JobQueue;
}

export interface PolicyExpiryRemindersSummary {
  scanned: number;
  reminders30d: number;
  reminders7d: number;
}

export async function runPolicyExpiryReminders(
  deps: PolicyExpiryRemindersDeps = {},
): Promise<PolicyExpiryRemindersSummary> {
  const db = deps.db ?? getFirestore();
  const now = deps.now ?? new Date();
  const jobQueue = deps.jobQueue ?? defaultJobQueue;

  const horizon = new Date(now.getTime() + 31 * DAY_MS);
  const snap = await db
    .collection('vehicles')
    .where('policyExpiry', '<=', Timestamp.fromDate(horizon))
    .get();

  const summary: PolicyExpiryRemindersSummary = {
    scanned: 0,
    reminders30d: 0,
    reminders7d: 0,
  };

  for (const doc of snap.docs) {
    summary.scanned++;
    const data = doc.data() as Record<string, unknown>;
    if (data.deletedAt != null) continue;

    const ownerUid = String(data.ownerUid ?? '').trim();
    if (!ownerUid) continue;

    const policyExpiry = parseFirestoreDate(data.policyExpiry);
    if (!policyExpiry) continue;

    const left = daysUntil(policyExpiry, now);
    if (left <= 0 || left > 30) continue;

    const plate = String(data.plate ?? doc.id);
    const sent = (
      data.expiryRemindersSent && typeof data.expiryRemindersSent === 'object'
        ? data.expiryRemindersSent
        : {}
    ) as Record<string, unknown>;

    const updates: Record<string, unknown> = {};
    if (left <= 7 && !sent.policy7d) {
      updates['expiryRemindersSent.policy7d'] = true;
      summary.reminders7d++;
      await jobQueue.enqueueNotification({
        uid: ownerUid,
        type: 'policy_expiry',
        args: {
          templateVariant: 'policy_expiry_7d',
          plate,
          daysLeft: left,
        },
        deepLink: '/settings/vehicles',
      });
    } else if (left > 7 && left <= 30 && !sent.policy30d) {
      updates['expiryRemindersSent.policy30d'] = true;
      summary.reminders30d++;
      await jobQueue.enqueueNotification({
        uid: ownerUid,
        type: 'policy_expiry',
        args: {
          templateVariant: 'policy_expiry_30d',
          plate,
          daysLeft: left,
        },
        deepLink: '/settings/vehicles',
      });
    }

    if (Object.keys(updates).length > 0) {
      await doc.ref.update(updates);
    }
  }

  return summary;
}

export const policyExpiryReminders = onSchedule(
  {
    region: REGION,
    schedule: 'every 24 hours',
    timeZone: 'Africa/Algiers',
  },
  async () => {
    await runPolicyExpiryReminders();
  },
);
