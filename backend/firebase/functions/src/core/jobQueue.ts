import { getFunctions } from 'firebase-admin/functions';
import { logger } from 'firebase-functions/v2';
import { sendNotificationHandler } from '../modules/notifications/sendNotificationJob.js';

export interface VerifyEvidenceTaskPayload {
  claimId: string;
  evidenceId: string;
  storagePath: string;
  expectedSha256: string;
}

export interface SendNotificationTaskPayload {
  uid: string;
  type: string;
  args: Record<string, unknown>;
  deepLink: string;
}

export interface JobQueue {
  enqueueVerifyEvidence(payload: VerifyEvidenceTaskPayload): Promise<void>;
  enqueueNotification(payload: SendNotificationTaskPayload): Promise<void>;
}

export class FirebaseJobQueue implements JobQueue {
  private isEmulator(): boolean {
    return (
      process.env.FUNCTIONS_EMULATOR === 'true' ||
      Boolean(process.env.FIREBASE_EMULATOR_HUB)
    );
  }

  async enqueueVerifyEvidence(payload: VerifyEvidenceTaskPayload): Promise<void> {
    if (this.isEmulator()) {

      logger.debug('Emulator mode: skipping Cloud Tasks enqueueVerifyEvidence', {
        claimId: payload.claimId,
        evidenceId: payload.evidenceId,
      });
      return;
    }

    try {
      const queue = getFunctions().taskQueue('verifyEvidenceJob');
      await queue.enqueue(
        payload as unknown as Record<string, unknown>,
        {
          id: `verify_${payload.evidenceId}`,
          dispatchDeadlineSeconds: 120,
        },
      );
    } catch (error) {
      logger.warn('Failed to enqueue verifyEvidenceJob task', {
        claimId: payload.claimId,
        evidenceId: payload.evidenceId,
        error: String(error),
      });
    }
  }

  async enqueueNotification(payload: SendNotificationTaskPayload): Promise<void> {
    if (this.isEmulator()) {

      try {
        await sendNotificationHandler(payload, { isEmulator: true });
      } catch (error) {
        logger.warn('Emulator inline sendNotificationHandler failed', {
          type: payload.type,
          error: String(error),
        });
      }
      return;
    }

    try {
      const queue = getFunctions().taskQueue('sendNotificationJob');
      await queue.enqueue(payload as unknown as Record<string, unknown>);
    } catch (error) {
      logger.warn('Failed to enqueue sendNotificationJob task', {
        type: payload.type,
        error: String(error),
      });
    }
  }
}

export const defaultJobQueue: JobQueue = new FirebaseJobQueue();
