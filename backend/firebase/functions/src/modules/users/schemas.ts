import { z } from 'zod';

export const CompleteProfileInput = z
  .object({
    consentVersion: z.union([
      z.string().min(1).max(32),
      z.number().int().positive().transform((n) => n.toString()),
    ]),
    fullName: z.string().trim().min(2).max(100),
    preferredLanguage: z.enum(['ar', 'fr', 'en']),
    analyticsConsent: z.boolean().optional().default(false),
  })
  .strict();

export type CompleteProfileInput = z.infer<typeof CompleteProfileInput>;

export const RegisterDeviceInput = z
  .object({
    fcmToken: z.string().trim().min(10).max(500),
    platform: z.enum(['android', 'ios', 'web']),
    appVersion: z.string().trim().min(1).max(32),
    locale: z.enum(['ar', 'fr', 'en']).optional(),
  })
  .strict();

export type RegisterDeviceInput = z.infer<typeof RegisterDeviceInput>;

export const DeleteAccountInput = z
  .object({
    reason: z.string().trim().max(500).optional(),
    confirmation: z.string().trim().min(1).max(32),
  })
  .strict();

export type DeleteAccountInput = z.infer<typeof DeleteAccountInput>;
