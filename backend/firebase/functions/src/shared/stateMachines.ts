import { readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

export type TransitionActor = 'system' | 'adjuster' | 'driver';

export interface StateTransitionRule {
  from: string | string[];
  to: string;
  actor: TransitionActor;
  guard: string;
}

export interface ClaimStateMachineDefinition {
  initial: string;
  states: string[];
  transitions: StateTransitionRule[];
}

const FALLBACK_CLAIM_MACHINE: ClaimStateMachineDefinition = {
  initial: 'submitted',
  states: [
    'submitted',
    'awaiting_review',
    'under_review',
    'requires_info',
    'approved',
    'rejected',
    'closed',
    'withdrawn',
  ],
  transitions: [
    { from: 'submitted', to: 'awaiting_review', actor: 'system', guard: 'evidence_checked' },
    { from: 'awaiting_review', to: 'under_review', actor: 'adjuster', guard: 'same_insurer' },
    { from: 'under_review', to: 'requires_info', actor: 'adjuster', guard: 'info_items_present' },
    { from: 'requires_info', to: 'under_review', actor: 'driver', guard: 'all_items_answered' },
    { from: 'under_review', to: 'approved', actor: 'adjuster', guard: 'office_visit_scheduled' },
    { from: 'under_review', to: 'rejected', actor: 'adjuster', guard: 'reason_present' },
    { from: 'approved', to: 'closed', actor: 'adjuster', guard: 'none' },
    { from: 'rejected', to: 'closed', actor: 'system', guard: 'after_window' },
    {
      from: ['submitted', 'awaiting_review', 'under_review', 'requires_info'],
      to: 'withdrawn',
      actor: 'driver',
      guard: 'none',
    },
  ],
};

let cachedClaimMachine: ClaimStateMachineDefinition | null = null;

export function loadClaimStateMachine(): ClaimStateMachineDefinition {
  if (cachedClaimMachine) return cachedClaimMachine;
  try {
    const __filename = fileURLToPath(import.meta.url);
    const __dirname = dirname(__filename);
    const candidates = [
      resolve(__dirname, '../../../../shared/state_machines/claim.json'),
      resolve(__dirname, '../../../../../shared/state_machines/claim.json'),
    ];
    for (const candidate of candidates) {
      try {
        const raw = readFileSync(candidate, 'utf8');
        cachedClaimMachine = JSON.parse(raw) as ClaimStateMachineDefinition;
        return cachedClaimMachine;
      } catch {
        // Try next candidate path.
      }
    }
  } catch {
    // Fall back to embedded definition.
  }
  cachedClaimMachine = FALLBACK_CLAIM_MACHINE;
  return cachedClaimMachine;
}

export function findAllowedTransition(
  fromStatus: string,
  toStatus: string,
  actor: TransitionActor,
  machine: ClaimStateMachineDefinition = loadClaimStateMachine(),
): StateTransitionRule | null {
  for (const rule of machine.transitions) {
    const sources = Array.isArray(rule.from) ? rule.from : [rule.from];
    if (sources.includes(fromStatus) && rule.to === toStatus && rule.actor === actor) {
      return rule;
    }
  }
  return null;
}

export function canTransitionClaim(
  fromStatus: string,
  toStatus: string,
  actor: TransitionActor,
  guardsSatisfied: Set<string> | Record<string, boolean> = {},
  machine: ClaimStateMachineDefinition = loadClaimStateMachine(),
): { allowed: boolean; rule: StateTransitionRule | null; reason?: string } {
  const rule = findAllowedTransition(fromStatus, toStatus, actor, machine);
  if (!rule) {
    return {
      allowed: false,
      rule: null,
      reason: `No transition ${fromStatus} -> ${toStatus} for actor ${actor}`,
    };
  }
  if (rule.guard === 'none') {
    return { allowed: true, rule };
  }
  const passed =
    guardsSatisfied instanceof Set
      ? guardsSatisfied.has(rule.guard)
      : guardsSatisfied[rule.guard] === true;
  if (!passed) {
    return {
      allowed: false,
      rule,
      reason: `Guard "${rule.guard}" failed for ${fromStatus} -> ${toStatus}`,
    };
  }
  return { allowed: true, rule };
}
