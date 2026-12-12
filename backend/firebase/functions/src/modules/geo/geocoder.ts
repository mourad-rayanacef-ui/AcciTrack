import { formatCoordinateFallback } from './geohash.js';

export interface GeocoderProvider {
  reverse(lat: number, lng: number, locale?: string): Promise<string | null>;
}

type LandmarkZone = {
  name: string;
  lat: number;
  lng: number;
  radiusDeg: number;
};

const DEV_ZONES: LandmarkZone[] = [
  { name: 'Rue Didouche Mourad, Algiers Centre', lat: 36.7538, lng: 3.0588, radiusDeg: 0.04 },
  { name: 'Bab Ezzouar, Algiers', lat: 36.7167, lng: 3.1833, radiusDeg: 0.06 },
  { name: 'Hydra, Algiers', lat: 36.7435, lng: 3.0398, radiusDeg: 0.04 },
  { name: 'Oran Centre, Oran', lat: 35.6971, lng: -0.6308, radiusDeg: 0.1 },
  { name: 'Constantine Centre, Constantine', lat: 36.365, lng: 6.6147, radiusDeg: 0.1 },
  { name: 'Blida Centre, Blida', lat: 36.47, lng: 2.8288, radiusDeg: 0.08 },
  { name: 'Setif Centre, Setif', lat: 36.1911, lng: 5.4137, radiusDeg: 0.1 },
  { name: 'Annaba Centre, Annaba', lat: 36.9, lng: 7.7667, radiusDeg: 0.1 },
];

export class DevGeocoderProvider implements GeocoderProvider {
  async reverse(lat: number, lng: number): Promise<string | null> {
    for (const zone of DEV_ZONES) {
      const dLat = Math.abs(lat - zone.lat);
      const dLng = Math.abs(lng - zone.lng);
      if (dLat <= zone.radiusDeg && dLng <= zone.radiusDeg) {
        return zone.name;
      }
    }
    return `Algeria (${formatCoordinateFallback(lat, lng)})`;
  }
}
