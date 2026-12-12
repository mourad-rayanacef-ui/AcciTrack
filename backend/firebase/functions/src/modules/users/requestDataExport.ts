import { FieldValue } from 'firebase-admin/firestore';
import type { Ctx } from '../../core/context.js';

export async function handleRequestDataExport(ctx: Ctx) {
  const uid = ctx.uid;
  const now = FieldValue.serverTimestamp();

  const jobRef = ctx.db.collection('jobs').doc();
  await jobRef.set({
    type: 'export_user_data',
    uid,
    status: 'queued',
    createdAt: now,
    updatedAt: now,
  });

  return {
    jobId: jobRef.id,
    status: 'queued',
    message: 'Data export request queued successfully.',
  };
}
