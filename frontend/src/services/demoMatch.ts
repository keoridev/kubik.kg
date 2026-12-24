import type { BatchTrip, CargoSlot, MatchOffer, MatchQuery, MatchResult, PickupZone, UnitType } from '../types/jolcargo';

/**
 * Упрощенный подбор для демо без сервера: крюк по прямой и первые свободные ячейки.
 * Боевой алгоритм (порядок погрузки, время, балл) — backend/internal/service/match_service.go
 */
export const PER_SLOT: Record<UnitType, number> = { bags: 4, boxes: 6, rolls: 10 };

export const HUBS = [
  { id: 'wb_abakanskaya', label: 'СЦ WB Абаканская', lat: 42.8546, lng: 74.5612 },
  { id: 'dordoi', label: 'Дордой', lat: 42.9463, lng: 74.6295 },
  { id: 'madina', label: 'Мадина', lat: 42.8712, lng: 74.6534 },
  { id: 'fulfillment_alamedin', label: 'Фулфилмент', lat: 42.889, lng: 74.665 },
];

export const DEMO_ZONES: PickupZone[] = [
  { id: 'vostok_5', name: 'Восток-5', lat: 42.8712, lng: 74.6394 },
  { id: 'tec_area', name: 'Район ТЭЦ', lat: 42.8765, lng: 74.6345 },
  { id: 'tunguch', name: 'мкр. Тунгуч', lat: 42.845, lng: 74.678 },
  { id: 'alamedin_1', name: 'Аламедин-1', lat: 42.8795, lng: 74.665 },
  { id: 'ak_bosogo', name: 'Ак-Босого', lat: 42.865, lng: 74.52 },
  { id: 'kyzyl_asker', name: 'Кызыл-Аскер', lat: 42.885, lng: 74.54 },
];

type Point = { lat: number; lng: number };

const km = (a: Point, b: Point) =>
  Math.hypot((a.lat - b.lat) * 111.2, (a.lng - b.lng) * 81.5) * 1.35; // 81.5 км в градусе долготы на широте Бишкека

/** Скидка за объем, как на сервере: -50 сом за каждую следующую ячейку, но не ниже 300 */
export const priceFor = (slots: CargoSlot[]) =>
  slots.reduce((sum, s, i) => sum + Math.max(300, s.basePriceSom - i * 50), 0);

const addMinutes = (time: string, minutes: number) => {
  const [h, m] = time.split(':').map(Number);
  const total = h * 60 + m + minutes;
  return `${String(Math.floor(total / 60) % 24).padStart(2, '0')}:${String(total % 60).padStart(2, '0')}`;
};

export function demoMatch(trips: BatchTrip[], q: MatchQuery): MatchResult {
  const slotsNeeded = Math.ceil(q.unitsCount / PER_SLOT[q.unitType]);
  const hub = HUBS.find((h) => h.id === q.hubId)!;

  const offers = trips.flatMap((trip): MatchOffer[] => {
    const free = trip.slots.filter((s) => s.status === 'available').slice(0, slotsNeeded);
    if (trip.hubId !== q.hubId || free.length < slotsNeeded) return [];

    const path: Point[] = [...trip.waypoints, hub];
    const detourKm = Math.min(
      ...path.slice(1).map((next, i) => km(path[i], q.zone) + km(q.zone, next) - km(path[i], next)),
    );
    if (detourKm > 6) return [];

    const detourMinutes = Math.ceil((detourKm / 25) * 60) + 10;
    const price = priceFor(free);
    return [{
      tripId: trip.id,
      corridorName: trip.corridorName,
      driverName: trip.driverName,
      truckPlate: trip.truckPlate,
      slotCodes: free.map((s) => s.slotCode),
      totalPriceSom: price,
      savedSom: Math.max(0, trip.fullTruckPriceSom - price),
      wholeTruckCheaper: price > trip.fullTruckPriceSom,
      detourKm: Math.round(detourKm * 10) / 10,
      detourMinutes,
      pickupTime: addMinutes(trip.departureTime, detourMinutes),
      loadOrderOk: true,
      driverExtraSom: Math.round(price * 0.85),
      score: Math.max(0, Math.round(100 - detourKm * 8)),
    }];
  });

  return { slotsNeeded, offers: offers.sort((a, b) => b.score - a.score) };
}

export const randomPin = () => String(1000 + (crypto.getRandomValues(new Uint32Array(1))[0] % 9000));
