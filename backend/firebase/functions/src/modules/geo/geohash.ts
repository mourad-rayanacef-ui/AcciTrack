const BASE32_ALPHABET = '0123456789bcdefghjkmnpqrstuvwxyz';

export function encodeGeohash7(lat: number, lng: number): string {
  let latMin = -90.0;
  let latMax = 90.0;
  let lngMin = -180.0;
  let lngMax = 180.0;

  let hash = '';
  let bit = 0;
  let ch = 0;
  let isEvenBit = true;

  while (hash.length < 7) {
    if (isEvenBit) {
      const mid = (lngMin + lngMax) / 2;
      if (lng >= mid) {
        ch = (ch << 1) | 1;
        lngMin = mid;
      } else {
        ch = ch << 1;
        lngMax = mid;
      }
    } else {
      const mid = (latMin + latMax) / 2;
      if (lat >= mid) {
        ch = (ch << 1) | 1;
        latMin = mid;
      } else {
        ch = ch << 1;
        latMax = mid;
      }
    }

    isEvenBit = !isEvenBit;
    bit += 1;

    if (bit === 5) {
      hash += BASE32_ALPHABET[ch];
      bit = 0;
      ch = 0;
    }
  }

  return hash;
}

export function formatCoordinateFallback(lat: number, lng: number): string {
  return `${lat.toFixed(4)}, ${lng.toFixed(4)}`;
}
