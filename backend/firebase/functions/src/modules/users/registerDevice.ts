import { FieldValue } from 'firebase-admin/firestore';
import type { Ctx } from '../../core/context.js';
import type { RegisterDeviceInput } from './schemas.js';

export async function handleRegisterDevice(ctx: Ctx) {
  const input = ctx.input as RegisterDeviceInput;
  const uid = ctx.uid;

  const deviceRef = ctx.db
    .collection('users')
    .doc(uid)
    .collection('devices')
    .doc(input.fcmToken);

  await deviceRef.set(
    {
      fcmToken: input.fcmToken,
      platform: input.platform,
      appVersion: input.appVersion,
      locale: input.locale ?? 'ar',
      updatedAt: FieldValue.serverTimestamp(),
    },
    { merge: true },
  );

  return { success: true };
}
