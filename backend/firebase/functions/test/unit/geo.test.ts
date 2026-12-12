import { describe, it, expect, beforeEach, vi } from 'vitest';
import { ReverseGeocodeInputSchema } from '../../src/modules/geo/schemas.js';
import { encodeGeohash7 } from '../../src/modules/geo/geohash.js';
import { DevGeocoderProvider, type GeocoderProvider } from '../../src/modules/geo/geocoder.js';
import { createReverseGeocodeHandler } from '../../src/modules/geo/reverseGeocode.js';
import {
  composeMiddleware,
  resetRateLimits,
  withAuth,
  withRateLimit,
  withValidation,
} from '../../src/core/middleware/chain.js';
import type { Ctx } from '../../src/core/context.js';

describe('Geo Module - reverseGeocode callable', () => {
  beforeEach(() => {
    vi.clearAllMocks();
    resetRateLimits();
  });

  it('validates ReverseGeocodeInputSchema bounds and strictness', () => {
    expect(
      ReverseGeocodeInputSchema.safeParse({ lat: 36.7538, lng: 3.0588, locale: 'en' }).success,
    ).toBe(true);
    expect(ReverseGeocodeInputSchema.safeParse({ lat: 95, lng: 3.0588 }).success).toBe(false);
    expect(ReverseGeocodeInputSchema.safeParse({ lat: 36.7, lng: -181 }).success).toBe(false);
    expect(
      ReverseGeocodeInputSchema.safeParse({ lat: 36.7, lng: 3.05, extra: true }).success,
    ).toBe(false);
  });

  it('produces deterministic 7-character geohash keys', () => {
    const hash1 = encodeGeohash7(36.7538, 3.0588);
    const hash2 = encodeGeohash7(36.7538, 3.0588);
    expect(hash1).toBe(hash2);
    expect(hash1).toHaveLength(7);
    expect(encodeGeohash7(35.6971, -0.6308)).not.toBe(hash1);
  });

  it('DevGeocoderProvider resolves Algerian zones deterministically', async () => {
    const provider = new DevGeocoderProvider();
    expect(await provider.reverse(36.7538, 3.0588)).toContain('Algiers');
    expect(await provider.reverse(25.0, 5.0)).toContain('25.0000, 5.0000');
  });

  it('returns cached address without calling provider when geoCache entry is fresh', async () => {
    const now = new Date('2026-06-01T12:00:00Z');
    const futureExpire = new Date('2026-06-20T12:00:00Z');
    const mockGet = vi.fn().mockResolvedValue({
      exists: true,
      data: () => ({
        address: 'Cached Street, Algiers',
        expireAt: futureExpire,
      }),
    });
    const mockSet = vi.fn();
    const mockProvider: GeocoderProvider = {
      reverse: vi.fn().mockResolvedValue('Should not be called'),
    };

    const handler = createReverseGeocodeHandler(mockProvider);
    const ctx = {
      uid: 'drv_1',
      role: 'driver',
      claims: {},
      clock: { now: () => now },
      db: {
        collection: () => ({
          doc: () => ({ get: mockGet, set: mockSet }),
        }),
      } as any,
      req: { data: {} } as any,
      input: { lat: 36.7538, lng: 3.0588 },
    } as unknown as Ctx;

    const result = await handler(ctx);
    expect(result.cached).toBe(true);
    expect(result.address).toBe('Cached Street, Algiers');
    expect(mockProvider.reverse).not.toHaveBeenCalled();
    expect(mockSet).not.toHaveBeenCalled();
  });

  it('calls provider and writes 30-day geoCache entry on miss or expiry', async () => {
    const now = new Date('2026-06-01T12:00:00Z');
    const expired = new Date('2026-05-01T12:00:00Z');
    const mockGet = vi.fn().mockResolvedValue({
      exists: true,
      data: () => ({
        address: 'Stale Street',
        expireAt: expired,
      }),
    });
    const mockSet = vi.fn().mockResolvedValue(undefined);
    const mockProvider: GeocoderProvider = {
      reverse: vi.fn().mockResolvedValue('Fresh Avenue, Algiers'),
    };

    const handler = createReverseGeocodeHandler(mockProvider);
    const ctx = {
      uid: 'drv_1',
      role: 'driver',
      claims: {},
      clock: { now: () => now },
      db: {
        collection: () => ({
          doc: () => ({ get: mockGet, set: mockSet }),
        }),
      } as any,
      req: { data: {} } as any,
      input: { lat: 36.7538, lng: 3.0588 },
    } as unknown as Ctx;

    const result = await handler(ctx);
    expect(result.cached).toBe(false);
    expect(result.address).toBe('Fresh Avenue, Algiers');
    expect(mockProvider.reverse).toHaveBeenCalledTimes(1);
    expect(mockSet).toHaveBeenCalledWith(
      expect.objectContaining({
        geohash7: result.geohash7,
        address: 'Fresh Avenue, Algiers',
      }),
    );
  });

  it('enforces role auth and 30/min rate limit through middleware chain', async () => {
    const now = new Date('2026-06-01T12:00:00Z');
    const mockProvider: GeocoderProvider = {
      reverse: vi.fn().mockResolvedValue('Hydra, Algiers'),
    };
    const mockGet = vi.fn().mockResolvedValue({ exists: false });
    const mockSet = vi.fn().mockResolvedValue(undefined);

    const endpoint = composeMiddleware(
      [
        withAuth(['driver', 'tow_driver']),
        withRateLimit('reverseGeocode', { limit: 30, windowSec: 60 }),
        withValidation(ReverseGeocodeInputSchema),
      ],
      createReverseGeocodeHandler(mockProvider),
    );

    const makeCtx = (role: Ctx['role']): Ctx =>
      ({
        uid: 'usr_rate_test',
        role,
        claims: {},
        clock: { now: () => now },
        db: {
          collection: () => ({
            doc: () => ({ get: mockGet, set: mockSet }),
          }),
        } as any,
        req: { data: { lat: 36.7435, lng: 3.0398 } } as any,
      }) as unknown as Ctx;

    await expect(endpoint(makeCtx('admin'))).rejects.toThrow(/not authorized/);

    for (let i = 0; i < 30; i += 1) {
      await endpoint(makeCtx('driver'));
    }
    await expect(endpoint(makeCtx('driver'))).rejects.toThrow(/Rate limit exceeded/);
  });
});
