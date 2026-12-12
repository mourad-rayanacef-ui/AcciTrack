import { existsSync, readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { initializeApp, getApps } from 'firebase-admin/app';
import { FieldValue, getFirestore } from 'firebase-admin/firestore';

if (!process.env.FIREBASE_AUTH_EMULATOR_HOST) {
  process.env.FIREBASE_AUTH_EMULATOR_HOST = 'localhost:9099';
}
if (!process.env.FIRESTORE_EMULATOR_HOST) {
  process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8085';
}

const projectId =
  process.env.GCLOUD_PROJECT ||
  process.env.FIREBASE_PROJECT_ID ||
  'demo-accitrack';

if (getApps().length === 0) {
  initializeApp({ projectId });
}

const db = getFirestore();

const ALLOWED_STATUSES = [
  'submitted',
  'awaiting_review',
  'under_review',
  'requires_info',
  'decided',
  'closed',
  'withdrawn',
] as const;

type ClaimStatus = (typeof ALLOWED_STATUSES)[number];

function loadValidStatuses(): Set<string> {
  const here = dirname(fileURLToPath(import.meta.url));
  const machinePath = resolve(here, '../shared/state_machines/claim.json');
  if (existsSync(machinePath)) {
    try {
      const parsed = JSON.parse(readFileSync(machinePath, 'utf8')) as {
        states?: string[];
      };
      if (Array.isArray(parsed.states) && parsed.states.length > 0) {
        return new Set(parsed.states);
      }
    } catch {

    }
  }
  return new Set(ALLOWED_STATUSES);
}

function parseArgs(): {
  claim?: string;
  status?: string;
  decision?: string;
  note?: string;
  reason?: string;
} {
  const argv = process.argv.slice(2);
  const opts: Record<string, string> = {};
  const positional: string[] = [];

  for (let i = 0; i < argv.length; i++) {
    const token = argv[i]!;
    if (token.startsWith('--')) {
      const key = token.slice(2);
      const next = argv[i + 1];
      if (next && !next.startsWith('--')) {
        opts[key] = next;
        i++;
      } else {
        opts[key] = 'true';
      }
    } else {
      positional.push(token);
    }
  }

  return {
    claim: opts.claim ?? opts.claimNumber ?? positional[0],
    status: opts.status ?? positional[1],
    decision: opts.decision,
    note: opts.note,
    reason: opts.reason,
  };
}

function printUsage(): void {
  console.error(
    'Usage: npm run advance-claim -- --claim <claimId|claimNumber> --status <status> [--decision approved|rejected] [--note "..."] [--reason "..."]',
  );
  console.error(`Allowed statuses: ${ALLOWED_STATUSES.join(', ')}`);
}

async function resolveClaimRef(claimArg: string) {
  const directRef = db.collection('claims').doc(claimArg);
  const directSnap = await directRef.get();
  if (directSnap.exists) {
    return { ref: directRef, snap: directSnap };
  }

  const byNumber = await db
    .collection('claims')
    .where('claimNumber', '==', claimArg)
    .limit(1)
    .get();
  if (!byNumber.empty) {
    const docSnap = byNumber.docs[0]!;
    return { ref: docSnap.ref, snap: docSnap };
  }

  return null;
}

async function main() {
  const args = parseArgs();
  if (!args.claim || !args.status) {
    printUsage();
    process.exit(1);
  }

  const targetStatus = args.status.trim() as ClaimStatus;
  const validStatuses = loadValidStatuses();
  if (!validStatuses.has(targetStatus)) {
    console.error(
      `Invalid status "${targetStatus}". Must be one of: ${[...validStatuses].join(', ')}`,
    );
    process.exit(1);
  }

  const resolved = await resolveClaimRef(args.claim.trim());
  if (!resolved) {
    console.error(`Claim not found by ID or claimNumber: ${args.claim}`);
    process.exit(1);
  }

  const currentData = (resolved.snap.data() ?? {}) as Record<string, unknown>;
  const fromStatus = String(currentData.status ?? 'submitted');
  const claimId = resolved.snap.id;

  const updateFields: Record<string, unknown> = {
    status: targetStatus,
    statusUpdatedAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
    unreadForDriver: true,
  };

  const eventPayload: Record<string, unknown> = {};
  if (args.note) {
    eventPayload.note = args.note;
  }

  if (targetStatus === 'requires_info') {
    const infoReason =
      args.reason ??
      args.note ??
      'Please upload clearer rear damage and counterparty paper photos.';
    updateFields.infoRequest = {
      reason: infoReason,
      requestedAt: FieldValue.serverTimestamp(),
      requestedBy: 'tool:advance_claim',
    };
    eventPayload.reason = infoReason;
  }

  if (targetStatus === 'decided') {
    const outcome = args.decision === 'rejected' ? 'rejected' : 'approved';
    updateFields.decision = {
      outcome,
      decidedAt: FieldValue.serverTimestamp(),
      decidedBy: 'tool:advance_claim',
      ...(args.note ? { note: args.note } : {}),
    };
    eventPayload.outcome = outcome;
  }

  if (targetStatus === 'closed') {
    updateFields.closedAt = FieldValue.serverTimestamp();
  }

  if (targetStatus === 'withdrawn') {
    updateFields.withdrawnAt = FieldValue.serverTimestamp();
    updateFields.closedAt = FieldValue.serverTimestamp();
    if (args.reason) {
      updateFields.withdrawReason = args.reason;
      eventPayload.reason = args.reason;
    }
  }

  await db.runTransaction(async (tx) => {
    tx.update(resolved.ref, updateFields);
    tx.set(resolved.ref.collection('events').doc(), {
      type: `claim_${targetStatus}`,
      actorUid: 'tool:advance_claim',
      actorRole: 'adjuster',
      from: fromStatus,
      to: targetStatus,
      payload: eventPayload,
      at: FieldValue.serverTimestamp(),
    });
    tx.set(db.collection('auditLogs').doc(), {
      action: 'tool.advance_claim',
      actorUid: 'tool:advance_claim',
      actorRole: 'adjuster',
      entityType: 'claim',
      entityId: claimId,
      outcome: 'ok',
      meta: { from: fromStatus, to: targetStatus },
      at: FieldValue.serverTimestamp(),
    });
  });

  console.log(
    `✓ Advanced claim ${claimId} (${String(currentData.claimNumber ?? '-')}) : ${fromStatus} -> ${targetStatus}`,
  );
  console.log(
    '  (onClaimStatusChanged will trigger localized notification delivery in emulator)',
  );
}

main().catch((err) => {
  console.error('Failed to advance claim:', err);
  process.exit(1);
});
