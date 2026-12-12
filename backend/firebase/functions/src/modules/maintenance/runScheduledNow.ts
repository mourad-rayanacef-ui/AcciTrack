import { onRequest } from 'firebase-functions/v2/https';
import { REGION } from '../../config/regions.js';
import {
  runExpireSubscriptions,
  type ExpireSubscriptionsSummary,
} from '../subscription/expireSubscriptions.js';
import {
  runPolicyExpiryReminders,
  type PolicyExpiryRemindersSummary,
} from '../vehicles/policyExpiryReminders.js';

export interface RunScheduledRequest {
  query: Record<string, unknown>;
}

export interface RunScheduledResponse {
  status: (code: number) => RunScheduledResponse;
  json: (body: unknown) => void;
}

export interface RunScheduledDeps {
  isEmulator?: boolean;
  expireFn?: () => Promise<ExpireSubscriptionsSummary>;
  policyRemindersFn?: () => Promise<PolicyExpiryRemindersSummary>;
}

export async function handleRunScheduledRequest(
  req: RunScheduledRequest,
  res: RunScheduledResponse,
  deps: RunScheduledDeps = {},
): Promise<void> {

  const isEmulator =
    deps.isEmulator ??
    (process.env.FUNCTIONS_EMULATOR === 'true' ||
      Boolean(process.env.FIREBASE_EMULATOR_HUB));

  if (!isEmulator) {
    res.status(403).json({ error: 'emulator_only' });
    return;
  }

  const job = String(req.query.job ?? '').trim();
  const expireFn = deps.expireFn ?? (() => runExpireSubscriptions());
  const policyRemindersFn =
    deps.policyRemindersFn ?? (() => runPolicyExpiryReminders());

  switch (job) {
    case 'expireSubscriptions': {
      const result = await expireFn();
      res.status(200).json({ ok: true, job, result });
      return;
    }
    case 'policyExpiryReminders': {
      const result = await policyRemindersFn();
      res.status(200).json({ ok: true, job, result });
      return;
    }
    default: {
      res.status(400).json({
        error: 'unknown_job',
        allowed: ['expireSubscriptions', 'policyExpiryReminders'],
      });
    }
  }
}

export const runScheduledNow = onRequest(
  { region: REGION },
  async (req, res) => {
    await handleRunScheduledRequest(req, res);
  },
);
