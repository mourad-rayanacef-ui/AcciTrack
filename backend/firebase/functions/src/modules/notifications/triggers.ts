import { onDocumentUpdated } from 'firebase-functions/v2/firestore';
import { REGION } from '../../config/regions.js';
import { defaultJobQueue, type JobQueue } from '../../core/jobQueue.js';

export interface ClaimStatusChangeDeps {
  jobQueue?: JobQueue;
}

export async function handleClaimStatusUpdated(
  claimId: string,
  beforeData: Record<string, unknown> | undefined,
  afterData: Record<string, unknown> | undefined,
  deps: ClaimStatusChangeDeps = {},
): Promise<boolean> {
  if (!beforeData || !afterData) return false;
  const beforeStatus = String(beforeData.status ?? '');
  const afterStatus = String(afterData.status ?? '');
  if (!afterStatus || beforeStatus === afterStatus) {
    return false;
  }

  if (afterData.lastTransitionBy === 'transitionClaim') {
    return false;
  }

  const driverUid = String(afterData.driverUid ?? '').trim();
  if (!driverUid) return false;

  const claimNumber = String(afterData.claimNumber ?? claimId);
  const jobQueue = deps.jobQueue ?? defaultJobQueue;

  await jobQueue.enqueueNotification({
    uid: driverUid,
    type: 'status_changed',
    args: {
      claimNumber,
      status: afterStatus,
      from: beforeStatus,
    },
    deepLink: `accitrack://claims/${claimId}`,
  });

  return true;
}

export const onClaimStatusChanged = onDocumentUpdated(
  {
    region: REGION,
    document: 'claims/{claimId}',
  },
  async (event) => {
    await handleClaimStatusUpdated(
      event.params.claimId,
      event.data?.before.data() as Record<string, unknown> | undefined,
      event.data?.after.data() as Record<string, unknown> | undefined,
    );
  },
);
