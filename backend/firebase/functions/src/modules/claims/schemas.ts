import { z } from 'zod';

export const SubmitClaimEvidenceSchema = z
  .object({
    evidenceId: z.string().uuid(),
    slotKey: z.string().min(1).max(64),
    type: z.enum([
      'scene',
      'plate',
      'damage',
      'constat',
      'other_party',
      'document',
    ]),
    stagingPath: z
      .string()
      .regex(/^staging\/[A-Za-z0-9_-]{3,64}\/[0-9a-f-]{36}\.webp$/),
    thumbStagingPath: z
      .string()
      .regex(/^staging\/[A-Za-z0-9_-]{3,64}\/[0-9a-f-]{36}_thumb\.webp$/),
    sha256: z.string().regex(/^[0-9a-f]{64}$/),
    originalSha256: z.string().regex(/^[0-9a-f]{64}$/),
    width: z.number().int().min(320).max(4096),
    height: z.number().int().min(320).max(4096),
    sizeBytes: z.number().int().positive().max(2_000_000),
    capturedAt: z.string().datetime(),
    gps: z
      .object({
        lat: z.number().min(-90).max(90),
        lng: z.number().min(-180).max(180),
        accuracyM: z.number().min(0).max(5000),
      })
      .strict()
      .nullable(),
  })
  .strict();

export const SubmitClaimInput = z
  .object({
    clientRequestId: z.string().uuid(),
    schemaId: z.string().min(1).max(64),
    schemaVersion: z.number().int().positive(),
    vehicleId: z.string().min(1).max(64),
    answers: z.record(z.string().max(64), z.unknown()),
    groups: z.record(
      z.string().max(64),
      z.array(z.record(z.string().max(64), z.unknown())).max(10),
    ),
    evidence: z.array(SubmitClaimEvidenceSchema).min(1).max(40),
    declaration: z
      .object({
        acceptedAt: z.string().datetime(),
        textVersion: z.string().min(1).max(32),
      })
      .strict(),
  })
  .strict();

export const AddEvidenceToClaimInput = z
  .object({
    clientRequestId: z.string().uuid(),
    claimId: z.string().min(1).max(128),
    evidence: z.array(SubmitClaimEvidenceSchema).min(1).max(10),
    notes: z.string().max(800).optional(),
  })
  .strict();

export const WithdrawClaimInput = z
  .object({
    claimId: z.string().min(1).max(128),
    reason: z.string().max(500).optional(),
  })
  .strict();

export const SetPlateCheckInput = z
  .object({
    claimId: z.string().trim().min(1).max(128),
    result: z.enum(['match', 'mismatch']),
  })
  .strict();

const TransitionClaimId = z.string().trim().min(1).max(128);

export const TransitionClaimInput = z.discriminatedUnion('action', [
  z
    .object({
      action: z.literal('assign'),
      claimId: TransitionClaimId,
    })
    .strict(),
  z
    .object({
      action: z.literal('requestInfo'),
      claimId: TransitionClaimId,
      items: z
        .array(
          z
            .object({
              type: z.enum(['text', 'photo']),
              label: z.string().trim().min(1).max(300),
            })
            .strict(),
        )
        .min(1)
        .max(10),
      message: z.string().trim().max(500).optional(),
    })
    .strict(),
  z
    .object({
      action: z.literal('reject'),
      claimId: TransitionClaimId,
      reasonCode: z.string().trim().min(1).max(64),
      note: z.string().trim().min(10).max(1000),
    })
    .strict(),
  z
    .object({
      action: z.literal('approve'),
      claimId: TransitionClaimId,
      officeVisit: z
        .object({
          branchId: z.string().trim().min(1).max(64),
          windowStart: z.string().datetime(),
          windowEnd: z.string().datetime(),
          documents: z.array(z.string().trim().min(1).max(120)).min(1).max(20),
          instructions: z.string().trim().max(500).optional(),
        })
        .strict(),
      approvedAmountDzd: z
        .number()
        .int()
        .nonnegative()
        .max(100_000_000)
        .optional(),
    })
    .strict(),
  z
    .object({
      action: z.literal('close'),
      claimId: TransitionClaimId,
    })
    .strict(),
]);

export type SubmitClaimEvidenceInput = z.infer<
  typeof SubmitClaimEvidenceSchema
>;
export type SubmitClaimInputType = z.infer<typeof SubmitClaimInput>;
export type AddEvidenceToClaimInputType = z.infer<
  typeof AddEvidenceToClaimInput
>;
export type WithdrawClaimData = z.infer<typeof WithdrawClaimInput>;
export type SetPlateCheckInputType = z.infer<typeof SetPlateCheckInput>;
export type TransitionClaimInputType = z.infer<typeof TransitionClaimInput>;
