import { Timestamp } from 'firebase-admin/firestore';
import type { Ctx } from '../../core/context.js';
import { AppError } from '../../core/errors.js';
import { encodeGeohash7, formatCoordinateFallback } from './geohash.js';
import { DevGeocoderProvider, type GeocoderProvider } from './geocoder.js';
import type { ReverseGeocodeInput } from './schemas.js';

const GEO_CACHE_TTL_MS = 30 * 24 * 60 * 60 * 1000;

export type ReverseGeocodeResponse = {
  address: string;
  geohash7: string;
  cached: boolean;
};

export function createReverseGeocodeHandler(
  provider: GeocoderProvider = new DevGeocoderProvider(),
) {
  return async (ctx: Ctx): Promise<ReverseGeocodeResponse> => {
    if (!ctx.uid) {
      throw new AppError('unauthenticated', 'User must be authenticated');
    }

    const input = ctx.input as ReverseGeocodeInput;
    const geohash7 = encodeGeohash7(input.lat, input.lng);
    const now = ctx.clock.now();
    const cacheRef = ctx.db.collection('geoCache').doc(geohash7);

    const cachedSnap = await cacheRef.get();
    if (cachedSnap.exists) {
      const data = cachedSnap.data() ?? {};
      const expireAt = data.expireAt;
      const expireMs =
        expireAt instanceof Date
          ? expireAt.getTime()
          : typeof expireAt?.toDate === 'function'
            ? (expireAt.toDate() as Date).getTime()
            : 0;

      if (typeof data.address === 'string' && data.address.length > 0 && expireMs > now.getTime()) {
        return {
          address: data.address,
          geohash7,
          cached: true,
        };
      }
    }

    const resolved = await provider.reverse(input.lat, input.lng, input.locale);
    const address =
      resolved && resolved.trim().length > 0
        ? resolved.trim()
        : formatCoordinateFallback(input.lat, input.lng);

    const expireDate = new Date(now.getTime() + GEO_CACHE_TTL_MS);
    await cacheRef.set({
      geohash7,
      lat: Number(input.lat.toFixed(4)),
      lng: Number(input.lng.toFixed(4)),
      address,
      updatedAt: Timestamp.fromDate(now),
      expireAt: Timestamp.fromDate(expireDate),
    });

    return {
      address,
      geohash7,
      cached: false,
    };
  };
}

export const handleReverseGeocode = createReverseGeocodeHandler();
