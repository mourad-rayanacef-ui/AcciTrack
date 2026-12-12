import { FieldValue, getFirestore, type Firestore } from 'firebase-admin/firestore';
import { onTaskDispatched } from 'firebase-functions/v2/tasks';
import { REGION } from '../../config/regions.js';
import type { SendNotificationTaskPayload } from '../../core/jobQueue.js';
import { renderNotification } from './i18n.js';
import {
  EmulatorNoopPushGateway,
  FcmBackendPushGateway,
  type BackendPushGateway,
} from './pushGateway.js';

export interface SendNotificationDeps {
  db?: Firestore;
  gateway?: BackendPushGateway;
  isEmulator?: boolean;
}

export async function sendNotificationHandler(
  payload: SendNotificationTaskPayload,
  deps: SendNotificationDeps = {},
): Promise<{
  notificationId: string;
  locale: string;
  channelId: string;
  title: string;
  body: string;
  prunedTokens: number;
}> {
  const db = deps.db ?? getFirestore();
  const isEmulator =
    deps.isEmulator ??
    (process.env.FUNCTIONS_EMULATOR === 'true' ||
      Boolean(process.env.FIREBASE_EMULATOR_HUB));
  const gateway: BackendPushGateway =
    deps.gateway ??
    (isEmulator ? new EmulatorNoopPushGateway() : new FcmBackendPushGateway());

  const userRef = db.collection('users').doc(payload.uid);
  const [userSnap, devicesSnap] = await Promise.all([
    userRef.get(),
    userRef.collection('devices').get(),
  ]);

  const userData = userSnap.exists
    ? (userSnap.data() as Record<string, unknown>)
    : {};
  const rendered = renderNotification(
    userData.locale,
    payload.type,
    payload.args ?? {},
  );

  const tokenToDocIds = new Map<string, string[]>();
  const tokens: string[] = [];
  for (const docSnap of devicesSnap.docs) {
    const d = docSnap.data() as Record<string, unknown>;
    const token =
      typeof d.fcmToken === 'string' && d.fcmToken.trim().length > 0
        ? d.fcmToken.trim()
        : docSnap.id;
    if (!tokenToDocIds.has(token)) {
      tokenToDocIds.set(token, []);
      tokens.push(token);
    }
    tokenToDocIds.get(token)!.push(docSnap.id);
  }

  let prunedTokens = 0;
  if (tokens.length > 0) {
    const sendRes = await gateway.sendMulticast({
      tokens,
      title: rendered.title,
      body: rendered.body,
      channelId: rendered.channelId,
      deepLink: payload.deepLink,
      type: payload.type,
    });

    if (sendRes.invalidTokens.length > 0) {
      const batch = db.batch();
      for (const badToken of sendRes.invalidTokens) {
        const docIds = tokenToDocIds.get(badToken) ?? [badToken];
        for (const docId of docIds) {
          batch.delete(userRef.collection('devices').doc(docId));
          prunedTokens += 1;
        }
      }
      await batch.commit();
    }
  }

  const notifRef = userRef.collection('notifications').doc();
  await notifRef.set({
    type: payload.type,
    titleKey: rendered.title,
    bodyKey: rendered.body,
    args: payload.args ?? {},
    deepLink: payload.deepLink,
    channelId: rendered.channelId,
    createdAt: FieldValue.serverTimestamp(),
  });

  return {
    notificationId: notifRef.id,
    locale: rendered.locale,
    channelId: rendered.channelId,
    title: rendered.title,
    body: rendered.body,
    prunedTokens,
  };
}

export const sendNotificationJob = onTaskDispatched(
  {
    region: REGION,
    retryConfig: {
      maxAttempts: 5,
      minBackoffSeconds: 10,
      maxBackoffSeconds: 300,
      maxDoublings: 4,
    },
    rateLimits: {
      maxConcurrentDispatches: 20,
    },
  },
  async (req) => {
    const data = req.data as SendNotificationTaskPayload;
    const db = getFirestore();
    try {
      await sendNotificationHandler(data, { db });
    } catch (error) {
      if ((req.retryCount ?? 0) >= 4) {
        await db.collection('failedJobs').add({
          job: 'sendNotificationJob',
          data,
          error: String(error),
          at: FieldValue.serverTimestamp(),
        });
      }
      throw error;
    }
  },
);
