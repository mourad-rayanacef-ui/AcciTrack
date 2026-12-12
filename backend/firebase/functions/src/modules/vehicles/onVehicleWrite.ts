import { onDocumentWritten } from 'firebase-functions/v2/firestore';
import { FieldValue } from 'firebase-admin/firestore';
import { REGION } from '../../config/regions.js';

export const onVehicleWrite = onDocumentWritten(
  {
    document: 'vehicles/{vehicleId}',
    region: REGION,
  },
  async (event) => {
    const before = event.data?.before;
    const after = event.data?.after;

    if (!before?.exists || !after?.exists) {
      return;
    }

    const beforeData = before.data();
    const afterData = after.data();

    if (!beforeData || !afterData) {
      return;
    }

    const insurerChanged = beforeData.insurerId !== afterData.insurerId;
    const policyChanged = beforeData.policyNumber !== afterData.policyNumber;

    if (insurerChanged || policyChanged) {
      const currentVerification = afterData.policyVerification?.status;

      if (currentVerification && currentVerification !== 'unverified') {
        await after.ref.update({
          'policyVerification.status': 'unverified',
          'policyVerification.resetAt': FieldValue.serverTimestamp(),
          'policyVerification.resetReason': insurerChanged
            ? 'insurer_changed'
            : 'policy_number_changed',
          updatedAt: FieldValue.serverTimestamp(),
        });
      }
    }
  },
);
