import { initializeApp, getApps } from 'firebase-admin/app';
import { setGlobalOptions } from 'firebase-functions/v2';
import { REGION } from './config/regions.js';
import { callable } from './core/callable.js';

if (getApps().length === 0) {
  initializeApp();
}
import {
  withAuth,
  withEntitlement,
  withIdempotency,
  withRateLimit,
  withTelemetry,
  withValidation,
} from './core/middleware/chain.js';
import {
  AddEvidenceToClaimInput,
  SetPlateCheckInput,
  SubmitClaimInput,
  TransitionClaimInput,
  WithdrawClaimInput,
} from './modules/claims/schemas.js';
import { handleSubmitClaim } from './modules/claims/submitClaim.js';
import { handleAddEvidenceToClaim } from './modules/claims/addEvidenceToClaim.js';
import { handleWithdrawClaim } from './modules/claims/withdrawClaim.js';
import { handleSetPlateCheck } from './modules/claims/setPlateCheck.js';
import { handleTransitionClaim } from './modules/claims/transitionClaim.js';
import {
  CompleteProfileInput,
  RegisterDeviceInput,
  DeleteAccountInput,
} from './modules/users/schemas.js';
import { handleCompleteProfile } from './modules/users/completeProfile.js';
import { handleRegisterDevice } from './modules/users/registerDevice.js';
import { handleRequestDataExport } from './modules/users/requestDataExport.js';
import { handleDeleteAccount } from './modules/users/deleteAccount.js';
import {
  DeleteVehicleInput,
  VerifyPolicyInput,
} from './modules/vehicles/schemas.js';
import { handleDeleteVehicle } from './modules/vehicles/deleteVehicle.js';
import { handleVerifyPolicy } from './modules/vehicles/verifyPolicy.js';
import { onVehicleWrite } from './modules/vehicles/onVehicleWrite.js';
import { ReverseGeocodeInputSchema } from './modules/geo/schemas.js';
import { handleReverseGeocode } from './modules/geo/reverseGeocode.js';
import {
  onEvidenceCreatedDev,
  verifyEvidenceJob,
} from './modules/evidence/verifyEvidenceJob.js';
import { sendNotificationJob } from './modules/notifications/sendNotificationJob.js';
import { onClaimStatusChanged } from './modules/notifications/triggers.js';
import { expireSubscriptions } from './modules/subscription/expireSubscriptions.js';
import { policyExpiryReminders } from './modules/vehicles/policyExpiryReminders.js';
import { runScheduledNow } from './modules/maintenance/runScheduledNow.js';
import { GetEvidenceUrlsInput } from './modules/evidence/schemas.js';
import { handleGetEvidenceUrls } from './modules/evidence/getEvidenceUrls.js';

setGlobalOptions({
  region: REGION,
  maxInstances: 20,
  memory: '256MiB',
  timeoutSeconds: 60,
});

export const completeProfile = callable(
  {},
  [
    withAuth(['driver', 'adjuster', 'tow_driver', 'admin', 'platform_admin']),
    withRateLimit('completeProfile', { limit: 10, windowSec: 3600 }),
    withValidation(CompleteProfileInput),
  ],
  handleCompleteProfile,
);

export const registerDevice = callable(
  {},
  [
    withAuth(['driver', 'adjuster', 'tow_driver', 'admin']),
    withRateLimit('registerDevice', { limit: 20, windowSec: 3600 }),
    withValidation(RegisterDeviceInput),
  ],
  handleRegisterDevice,
);

export const requestDataExport = callable(
  {},
  [
    withAuth(['driver', 'adjuster', 'tow_driver']),
    withRateLimit('requestDataExport', { limit: 2, windowSec: 86400 }),
  ],
  handleRequestDataExport,
);

export const deleteAccount = callable(
  {},
  [
    withAuth(['driver', 'adjuster', 'tow_driver']),
    withRateLimit('deleteAccount', { limit: 2, windowSec: 86400 }),
    withValidation(DeleteAccountInput),
  ],
  handleDeleteAccount,
);

export const deleteVehicle = callable(
  {},
  [
    withAuth(['driver', 'platform_admin']),
    withRateLimit('deleteVehicle', { limit: 20, windowSec: 3600 }),
    withValidation(DeleteVehicleInput),
  ],
  handleDeleteVehicle,
);

export const verifyPolicy = callable(
  {},
  [
    withAuth(['adjuster', 'platform_admin']),
    withRateLimit('verifyPolicy', { limit: 120, windowSec: 60 }),
    withValidation(VerifyPolicyInput),
  ],
  handleVerifyPolicy,
);

export const reverseGeocode = callable(
  {},
  [
    withAuth(['driver', 'tow_driver']),
    withRateLimit('reverseGeocode', { limit: 30, windowSec: 60 }),
    withValidation(ReverseGeocodeInputSchema),
  ],
  handleReverseGeocode,
);

export const submitClaim = callable(
  {
    consumeAppCheckToken: process.env.APP_ENV === 'prod',
  },
  [
    withTelemetry('submitClaim'),
    withAuth(['driver']),
    withRateLimit('submitClaim', { limit: 5, windowSec: 3600 }),
    withEntitlement('claims'),
    withValidation(SubmitClaimInput),
    withIdempotency(),
  ],
  handleSubmitClaim,
);

export const addEvidenceToClaim = callable(
  {},
  [
    withTelemetry('addEvidenceToClaim'),
    withAuth(['driver']),
    withRateLimit('addEvidenceToClaim', { limit: 60, windowSec: 3600 }),
    withValidation(AddEvidenceToClaimInput),
    withIdempotency(),
  ],
  handleAddEvidenceToClaim,
);

export const withdrawClaim = callable(
  {},
  [
    withTelemetry('withdrawClaim'),
    withAuth(['driver']),
    withRateLimit('withdrawClaim', { limit: 10, windowSec: 3600 }),
    withValidation(WithdrawClaimInput),
  ],
  handleWithdrawClaim,
);

export const getEvidenceUrls = callable(
  {},
  [
    withTelemetry('getEvidenceUrls'),
    withAuth(['driver', 'adjuster', 'admin']),
    withRateLimit('getEvidenceUrls', { limit: 120, windowSec: 3600 }),
    withValidation(GetEvidenceUrlsInput),
  ],
  handleGetEvidenceUrls,
);

export const setPlateCheck = callable(
  {},
  [
    withTelemetry('setPlateCheck'),
    withAuth(['adjuster']),
    withRateLimit('setPlateCheck', { limit: 120, windowSec: 60 }),
    withValidation(SetPlateCheckInput),
  ],
  handleSetPlateCheck,
);

export const transitionClaim = callable(
  {},
  [
    withTelemetry('transitionClaim'),
    withAuth(['adjuster']),
    withRateLimit('transitionClaim', { limit: 120, windowSec: 60 }),
    withValidation(TransitionClaimInput),
  ],
  handleTransitionClaim,
);

export {
  expireSubscriptions,
  onClaimStatusChanged,
  onEvidenceCreatedDev,
  onVehicleWrite,
  policyExpiryReminders,
  runScheduledNow,
  sendNotificationJob,
  verifyEvidenceJob,
};

export * from './config/regions.js';
export * from './config/params.js';
export * from './core/context.js';
export * from './core/errors.js';
export * from './core/callable.js';
export * from './core/middleware/chain.js';
export * from './modules/users/schemas.js';
export * from './modules/users/completeProfile.js';
export * from './modules/users/registerDevice.js';
export * from './modules/vehicles/schemas.js';
export * from './modules/vehicles/deleteVehicle.js';
export * from './modules/vehicles/verifyPolicy.js';
