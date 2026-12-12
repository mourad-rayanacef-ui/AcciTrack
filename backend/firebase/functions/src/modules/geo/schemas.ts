import { z } from 'zod';

export const ReverseGeocodeInputSchema = z
  .object({
    lat: z.number().min(-90).max(90),
    lng: z.number().min(-180).max(180),
    locale: z.enum(['en', 'fr', 'ar']).optional(),
  })
  .strict();

export type ReverseGeocodeInput = z.infer<typeof ReverseGeocodeInputSchema>;
