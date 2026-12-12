import { z } from 'zod';

export const GetEvidenceUrlsInput = z
  .object({
    claimId: z.string().min(1).max(128),
    evidenceIds: z.array(z.string().min(1).max(128)).min(1).max(20),
  })
  .strict();

export type GetEvidenceUrlsInputType = z.infer<typeof GetEvidenceUrlsInput>;
