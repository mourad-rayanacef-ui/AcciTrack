import { FieldValue } from 'firebase-admin/firestore';
import type { Ctx } from './context.js';

export type AuditOutcome = 'ok' | 'denied' | 'error';

export async function audit(
  ctx: Ctx,
  action: string,
  entityType: string,
  entityId: string,
  outcome: AuditOutcome,
  meta: Record<string, unknown> = {},
): Promise<void> {
  if (!ctx.db || typeof ctx.db.collection !== 'function') {
    return;
  }
  try {
    await ctx.db.collection('auditLogs').add({
      action,
      actorUid: ctx.uid,
      actorRole: ctx.role,
      entityType,
      entityId,
      outcome,
      meta,
      at: FieldValue.serverTimestamp(),
    });
  } catch {
    // Best-effort audit write.
  }
}
