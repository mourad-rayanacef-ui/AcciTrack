import { Timestamp } from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';
import type { Ctx } from '../../core/context.js';
import { defaultJobQueue, type JobQueue } from '../../core/jobQueue.js';
import type { TransitionClaimInputType } from './schemas.js';
import { applyClaimTransition } from './transitionEngine.js';

export interface TransitionClaimDeps {
  jobQueue?: JobQueue;
}

export interface TransitionClaimResponse {
  claimId: string;
  action: TransitionClaimInputType['action'];
  from: string;
  to: string;
  assignedAdjusterUid?: string;
  assignedAdjusterName?: string;
}

export async function handleTransitionClaim(
  ctx: Ctx,
  deps: TransitionClaimDeps = {},
): Promise<TransitionClaimResponse> {
  if (ctx.role !== 'adjuster') {
    throw new HttpsError(
      'permission-denied',
      'Only adjusters can transition claims.',
    );
  }

  const input = ctx.input as TransitionClaimInputType;
  const callerInsurer = ctx.claims?.insurerId;
  if (!callerInsurer) {
    throw new HttpsError(
      'permission-denied',
      'Adjuster is missing insurer claim.',
      { code: 'tenant_mismatch' },
    );
  }

  let assignedAdjusterName: string | undefined;
  if (input.action === 'assign') {
    assignedAdjusterName = await resolveAdjusterName(ctx);
  }

  const basePrecondition = (claim: Record<string, unknown>) => {
    if (String(claim.insurerId ?? '') !== callerInsurer) {
      throw new HttpsError(
        'permission-denied',
        'Tenant mismatch for claim transition.',
        { code: 'tenant_mismatch' },
      );
    }
    if (input.action === 'assign') {
      const currentStatus = String(claim.status ?? '');
      const existingAdjuster = String(claim.assignedAdjusterUid ?? '').trim();
      if (currentStatus !== 'awaiting_review' || existingAdjuster.length > 0) {
        throw new HttpsError(
          'failed-precondition',
          'Claim has already been taken or is not awaiting review.',
          { code: 'conflict' },
        );
      }
    }
  };

  const jobQueue = deps.jobQueue ?? defaultJobQueue;
  const spec = buildTransitionSpec(ctx, input, assignedAdjusterName);

  const result = await applyClaimTransition(ctx.db, {
    claimId: input.claimId,
    to: spec.to,
    actorUid: ctx.uid,
    actorRole: 'adjuster',
    guards: spec.guards,
    updateFields: {
      ...spec.updateFields,
      lastTransitionBy: 'transitionClaim',
    },
    eventType: spec.eventType,
    eventPayload: spec.eventPayload,
    auditAction: `claim.transition.${input.action}`,
    allowIdempotentNoOp: false,
    precondition: basePrecondition,
    extraWrites: spec.extraWrites,
  });

  const driverUid = String(result.claimData.driverUid ?? '').trim();
  const claimNumber = String(result.claimData.claimNumber ?? input.claimId);
  if (driverUid) {
    await jobQueue.enqueueNotification({
      uid: driverUid,
      type: spec.notifType,
      args: {
        claimNumber,
        status: result.to,
        from: result.from,
      },
      deepLink: spec.deepLink,
    });
  }

  return {
    claimId: result.claimId,
    action: input.action,
    from: result.from,
    to: result.to,
    ...(input.action === 'assign'
      ? {
          assignedAdjusterUid: ctx.uid,
          assignedAdjusterName,
        }
      : {}),
  };
}

async function resolveAdjusterName(ctx: Ctx): Promise<string> {
  const tokenName =
    typeof ctx.claims?.name === 'string' ? ctx.claims.name.trim() : '';
  if (tokenName) return tokenName;
  try {
    const snap = await ctx.db.collection('users').doc(ctx.uid).get();
    if (snap.exists) {
      const d = snap.data() as Record<string, unknown>;
      const name = String(d.displayName ?? d.fullName ?? '').trim();
      if (name) return name;
    }
  } catch {
    // Fall back to default label.
  }
  return 'Adjuster';
}

interface TransitionSpec {
  to: string;
  guards: Record<string, boolean>;
  updateFields: Record<string, unknown>;
  eventType: string;
  eventPayload: Record<string, unknown>;
  notifType: string;
  deepLink: string;
  extraWrites?: (
    tx: FirebaseFirestore.Transaction,
    claimRef: FirebaseFirestore.DocumentReference,
    serverNow: FirebaseFirestore.FieldValue,
  ) => void;
}

function buildTransitionSpec(
  ctx: Ctx,
  input: TransitionClaimInputType,
  assignedAdjusterName?: string,
): TransitionSpec {
  switch (input.action) {
    case 'assign':
      return {
        to: 'under_review',
        guards: { same_insurer: true },
        updateFields: {
          assignedAdjusterUid: ctx.uid,
          assignedAdjusterName: assignedAdjusterName ?? 'Adjuster',
        },
        eventType: 'claim_under_review',
        eventPayload: { assignedAdjusterUid: ctx.uid },
        notifType: 'status_changed',
        deepLink: `accitrack://claims/${input.claimId}`,
      };

    case 'requestInfo':
      return {
        to: 'requires_info',
        guards: { info_items_present: input.items.length > 0 },
        updateFields: {},
        eventType: 'claim_requires_info',
        eventPayload: {
          itemCount: input.items.length,
          message: input.message ?? null,
        },
        notifType: 'info_requested',
        deepLink: `accitrack://claims/${input.claimId}/respond`,
        extraWrites: (
          tx: FirebaseFirestore.Transaction,
          claimRef: FirebaseFirestore.DocumentReference,
          serverNow: FirebaseFirestore.FieldValue,
        ) => {
          tx.update(claimRef, {
            infoRequest: {
              status: 'open',
              itemCount: input.items.length,
              message: input.message ?? '',
              requestedAt: serverNow,
            },
          });
          input.items.forEach((item, idx) => {
            const itemId = `item_${idx + 1}`;
            tx.set(claimRef.collection('infoResponses').doc(itemId), {
              itemId,
              type: item.type,
              label: item.label,
              status: 'pending',
              requestedAt: serverNow,
            });
          });
        },
      };

    case 'reject':
      return {
        to: 'rejected',
        guards: { reason_present: input.note.trim().length >= 10 },
        updateFields: {},
        eventType: 'claim_rejected',
        eventPayload: { reasonCode: input.reasonCode },
        notifType: 'status_changed',
        deepLink: `accitrack://claims/${input.claimId}`,
        extraWrites: (
          tx: FirebaseFirestore.Transaction,
          claimRef: FirebaseFirestore.DocumentReference,
          serverNow: FirebaseFirestore.FieldValue,
        ) => {
          tx.update(claimRef, {
            decision: {
              type: 'rejected',
              reasonCode: input.reasonCode,
              note: input.note.trim(),
              decidedBy: ctx.uid,
              decidedAt: serverNow,
            },
          });
        },
      };

    case 'approve': {
      const start = new Date(input.officeVisit.windowStart);
      const end = new Date(input.officeVisit.windowEnd);
      if (Number.isNaN(start.getTime()) || Number.isNaN(end.getTime()) || end <= start) {
        throw new HttpsError(
          'invalid-argument',
          'officeVisit.windowEnd must be after windowStart.',
        );
      }
      return {
        to: 'approved',
        guards: { office_visit_scheduled: true },
        updateFields: {},
        eventType: 'claim_approved',
        eventPayload: {
          branchId: input.officeVisit.branchId,
          ...(input.approvedAmountDzd != null
            ? { approvedAmountDzd: input.approvedAmountDzd }
            : {}),
        },
        notifType: 'visit_scheduled',
        deepLink: `accitrack://claims/${input.claimId}/visit`,
        extraWrites: (
          tx: FirebaseFirestore.Transaction,
          claimRef: FirebaseFirestore.DocumentReference,
          serverNow: FirebaseFirestore.FieldValue,
        ) => {
          tx.update(claimRef, {
            decision: {
              type: 'approved',
              decidedBy: ctx.uid,
              decidedAt: serverNow,
              ...(input.approvedAmountDzd != null
                ? { approvedAmountDzd: input.approvedAmountDzd }
                : {}),
            },
            officeVisit: {
              branchId: input.officeVisit.branchId,
              windowStart: Timestamp.fromDate(start),
              windowEnd: Timestamp.fromDate(end),
              documents: input.officeVisit.documents,
              instructions: input.officeVisit.instructions ?? '',
              status: 'scheduled',
            },
          });
        },
      };
    }

    case 'close':
      return {
        to: 'closed',
        guards: {},
        updateFields: {},
        eventType: 'claim_closed',
        eventPayload: {},
        notifType: 'status_changed',
        deepLink: `accitrack://claims/${input.claimId}`,
        extraWrites: (
          tx: FirebaseFirestore.Transaction,
          claimRef: FirebaseFirestore.DocumentReference,
          serverNow: FirebaseFirestore.FieldValue,
        ) => {
          tx.update(claimRef, { closedAt: serverNow });
        },
      };
  }
}
