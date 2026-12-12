import { z } from 'zod';

export const DeleteVehicleInput = z
  .object({
    vehicleId: z.string().trim().min(1).max(64),
  })
  .strict();

export type DeleteVehicleInput = z.infer<typeof DeleteVehicleInput>;

export const VerifyPolicyInput = z
  .object({
    vehicleId: z.string().trim().min(1).max(64),
    claimId: z.string().trim().min(1).max(64),
    result: z.enum(['verified', 'rejected']),
    note: z.string().trim().max(500).optional(),
  })
  .strict();

export type VerifyPolicyInput = z.infer<typeof VerifyPolicyInput>;
