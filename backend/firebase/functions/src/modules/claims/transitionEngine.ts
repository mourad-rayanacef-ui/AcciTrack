import {
  FieldValue,
  type DocumentReference,
  type Firestore,
  type Transaction,
} from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';
import {
  canTransitionClaim,
  type TransitionActor,
} from '../../shared/stateMachines.js';

export interface ApplyTransitionParams {
  claimId: string;
  to: string;
  actorUid: string;
  actorRole: TransitionActor;
  guards?: Record<string, boolean>;
  updateFields?: Record<string, unknown>;
  eventType?: string;
  eventPayload?: Record<string, unknown>;
  auditAction?: string;
  allowIdempotentNoOp?: boolean;
  precondition?: (claim: Record<string, unknown>) => void;
  extraWrites?: (
    tx: Transaction,
    claimRef: DocumentReference,
    serverNow: FieldValue,
    claim: Record<string, unknown>,
  ) => void;
}

export interface ApplyTransitionResult {
  claimId: string;
  from: string;
  to: string;
  changed: boolean;
  claimData: Record<string, unknown>;
}

export async function applyClaimTransition(
  db: Firestore,
  params: ApplyTransitionParams,
): Promise<ApplyTransitionResult> {
  const claimRef = db.collection('claims').doc(params.claimId);
  let fromStatus = '';
  let changed = false;
  let claimData: Record<string, unknown> = {};

  await db.runTransaction(async (tx) => {
    const snap = await tx.get(claimRef);
    if (!snap.exists) {
      throw new HttpsError('not-found', `Claim ${params.claimId} not found.`);
    }
    const claim = snap.data() as Record<string, unknown>;
    claimData = claim;
    fromStatus = String(claim.status ?? '');

    if (params.precondition) {
      params.precondition(claim);
    }

    if (params.allowIdempotentNoOp !== false && fromStatus === params.to) {
      changed = false;
      return;
    }

    const check = canTransitionClaim(
      fromStatus,
      params.to,
      params.actorRole,
      params.guards ?? {},
    );
    if (!check.allowed) {
      throw new HttpsError(
        'failed-precondition',
        check.reason ?? 'illegal_transition',
        {
          code: 'illegal_transition',
          from: fromStatus,
          to: params.to,
          actor: params.actorRole,
        },
      );
    }

    const serverNow = FieldValue.serverTimestamp();
    tx.update(claimRef, {
      ...(params.updateFields ?? {}),
      status: params.to,
      statusUpdatedAt: serverNow,
      updatedAt: serverNow,
    });

    if (params.extraWrites) {
      params.extraWrites(tx, claimRef, serverNow, claim);
    }

    const eventRef = claimRef.collection('events').doc();
    tx.set(eventRef, {
      type: params.eventType ?? `claim_${params.to}`,
      actorUid: params.actorUid,
      actorRole: params.actorRole,
      from: fromStatus,
      to: params.to,
      payload: params.eventPayload ?? {},
      at: serverNow,
    });

    const auditRef = db.collection('auditLogs').doc();
    tx.set(auditRef, {
      action: params.auditAction ?? `claim.transition.${params.to}`,
      actorUid: ctxUid(params.actorUid),
      actorRole: params.actorRole,
      entityType: 'claim',
      entityId: params.claimId,
      outcome: 'ok',
      meta: { from: fromStatus, to: params.to },
      at: serverNow,
    });

    changed = true;
  });

  return {
    claimId: params.claimId,
    from: fromStatus,
    to: params.to,
    changed,
    claimData,
  };
}

function ctxUid(uid: string): string {
  return uid;
}

export const transitionEngine = {
  apply: applyClaimTransition,
};
