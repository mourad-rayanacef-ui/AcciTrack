import { readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { describe, expect, it } from 'vitest';
import {
  canTransitionClaim,
  loadClaimStateMachine,
  type TransitionActor,
} from '../../src/shared/stateMachines.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

const fixtures = JSON.parse(
  readFileSync(
    resolve(
      __dirname,
      '../../../../../shared/state_machines/fixtures/claim_transitions.json',
    ),
    'utf8',
  ),
) as Array<{
  name: string;
  from: string;
  to: string;
  actor: TransitionActor;
  guards: string[];
  expected: boolean;
}>;

describe('Claim State Machine Parity (S6.7)', () => {
  const machine = loadClaimStateMachine();

  it.each(fixtures)('$name', (fx) => {
    const res = canTransitionClaim(
      fx.from,
      fx.to,
      fx.actor,
      new Set(fx.guards),
      machine,
    );
    expect(res.allowed).toBe(fx.expected);
  });
});
