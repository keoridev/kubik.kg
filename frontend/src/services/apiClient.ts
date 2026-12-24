import type {
  BatchTrip,
  BookingTicket,
  CargoSlot,
  EscrowTransaction,
  MatchOffer,
  MatchQuery,
  MatchResult,
  PickupZone,
  SlotCode,
  SlotPositionLabel,
  SlotStatus,
  UnitType,
} from '../types/jolcargo';

const API_URL = (import.meta.env.VITE_API_URL || 'http://localhost:8080/api/v1').replace(/\/$/, '');
const HEALTH_URL = API_URL.replace(/\/api\/v1$/, '') + '/health';
const PAYOUT_RATE = 0.85;

/** Ошибка, текст которой можно показать диспетчеру */
export class ApiError extends Error {
  code: string;

  constructor(message: string, code: string) {
    super(message);
    this.code = code;
  }
}

async function request<T>(path: string, body?: unknown): Promise<T> {
  let res: Response;
  try {
    res = await fetch(`${API_URL}${path}`, {
      method: body === undefined ? 'GET' : 'POST',
      headers: body === undefined ? undefined : { 'Content-Type': 'application/json' },
      body: body === undefined ? undefined : JSON.stringify(body),
      signal: AbortSignal.timeout(8000),
    });
  } catch {
    throw new ApiError('Нет связи с сервером. Проверьте соединение и повторите.', 'NETWORK');
  }
  const json = await res.json().catch(() => null);
  if (!res.ok || !json?.success) {
    throw new ApiError(json?.error?.message ?? `Сервер ответил кодом ${res.status}`, json?.error?.code ?? 'HTTP');
  }
  return json.data as T;
}

interface TripDto {
  id: string;
  corridor_name: string;
  destination_hub: string;
  hub_id: string;
  departure_time: string;
  departure_at: string;
  driver_name: string;
  truck_plate: string;
  full_truck_price_som: number;
}

interface SlotDto {
  id: string;
  slot_code: SlotCode;
  base_price_som: number;
  status: SlotStatus;
  occupied_by_workshop?: string;
  unit_type?: UnitType;
  units_count?: number;
}

interface RouteDto {
  hub: { id: string; name: string; location: { lat: number; lng: number } };
  hub_arrival_at: string;
  stops: {
    booking_id: string;
    payment_status: EscrowTransaction['status'];
    stop_number: number;
    workshop_name: string;
    address: string;
    location: { lat: number; lng: number };
    slot_codes: SlotCode[];
    unit_type: UnitType;
    units_count: number;
    order_status: string;
    price_som: number;
  }[];
}

const POSITION: Record<string, SlotPositionLabel> = {
  A: 'Вглубь у кабины',
  B: 'Центр кузова',
  C: 'У дверей (LIFO)',
};

export const UNIT_SHORT: Record<UnitType, string> = { bags: 'меш.', boxes: 'кор.', rolls: 'рул.' };

export const formatTime = (iso: string) =>
  new Date(iso).toLocaleTimeString('ru-RU', { hour: '2-digit', minute: '2-digit', timeZone: 'Asia/Bishkek' });

function toTrip(trip: TripDto, slots: SlotDto[], route: RouteDto): BatchTrip {
  const collected = route.stops.reduce((sum, s) => sum + s.price_som, 0);
  const payout = Math.round(collected * PAYOUT_RATE);
  const loaded = route.stops.filter((s) => s.order_status !== 'booked').length;
  const stopBySlot = new Map(route.stops.flatMap((s) => s.slot_codes.map((code) => [code, s] as const)));

  return {
    id: trip.id,
    corridorName: trip.corridor_name,
    destinationHub: trip.destination_hub,
    hubId: trip.hub_id,
    hubLocation: route.hub.location,
    departureTime: trip.departure_time,
    minutesToDeparture: Math.round((Date.parse(trip.departure_at) - Date.now()) / 60000),
    etaTime: formatTime(route.hub_arrival_at),
    driverName: trip.driver_name,
    truckPlate: trip.truck_plate,
    fullTruckPriceSom: trip.full_truck_price_som,
    totalCollectedSom: collected,
    driverPayoutSom: payout,
    platformFeeSom: collected - payout,
    isHotDropActive: false,
    slots: slots.map(
      (s): CargoSlot => ({
        id: s.id,
        slotCode: s.slot_code,
        positionLabel: POSITION[s.slot_code[0]],
        basePriceSom: s.base_price_som,
        status: s.status,
        occupiedByWorkshop: s.occupied_by_workshop,
        unitType: s.unit_type,
        unitsCount: s.units_count,
        qrVerified: (stopBySlot.get(s.slot_code)?.order_status ?? 'booked') !== 'booked',
      }),
    ),
    waypoints: route.stops.map((s, i) => ({
      order: s.stop_number,
      workshopName: s.workshop_name,
      district: '',
      address: s.address,
      lat: s.location.lat,
      lng: s.location.lng,
      slotsBooked: s.slot_codes,
      cargoDescription: `${s.units_count} ${UNIT_SHORT[s.unit_type]}`,
      landmark: '',
      status: s.order_status !== 'booked' ? 'loaded' : i === loaded ? 'current' : 'pending',
    })),
  };
}

export interface LiveSnapshot {
  trips: BatchTrip[];
  transactions: EscrowTransaction[];
}

export const apiClient = {
  async checkHealth(): Promise<boolean> {
    try {
      return (await fetch(HEALTH_URL, { signal: AbortSignal.timeout(1500) })).ok;
    } catch {
      return false;
    }
  },

  async getSnapshot(): Promise<LiveSnapshot> {
    const list = await request<TripDto[]>('/trips');
    const loaded = await Promise.all(
      list.map(async (trip) => {
        const [detail, route] = await Promise.all([
          request<{ slots: SlotDto[] }>(`/trips/${trip.id}/slots`),
          request<RouteDto>(`/trips/${trip.id}/route`),
        ]);
        return { trip: toTrip(trip, detail.slots, route), route };
      }),
    );
    return {
      trips: loaded.map((l) => l.trip),
      transactions: loaded.flatMap(({ trip, route }) =>
        route.stops.map((s) => ({
          id: s.booking_id.slice(0, 8),
          tripId: tripLabel(trip.id),
          workshopName: s.workshop_name,
          amountSom: s.price_som,
          paymentMethod: 'ELQR' as const,
          status: s.payment_status,
          createdAt: `Выезд в ${trip.departureTime}`,
          qrPinCode: 'у цеха',
          cargoSummary: `${s.units_count} ${UNIT_SHORT[s.unit_type]}, ячейки ${s.slot_codes.join(', ')}`,
        })),
      ),
    };
  },

  getPickupZones: () =>
    request<{ id: string; name: string; latitude: number; longitude: number }[]>('/pickup-zones').then((zones) =>
      zones.map((z): PickupZone => ({ id: z.id, name: z.name, lat: z.latitude, lng: z.longitude })),
    ),

  async match(q: MatchQuery): Promise<MatchResult> {
    interface OfferDto {
      trip_id: string;
      corridor_name: string;
      driver_name: string;
      truck_plate: string;
      slot_codes: SlotCode[];
      total_price_som: number;
      saved_som: number;
      whole_truck_cheaper: boolean;
      detour_km: number;
      detour_minutes: number;
      pickup_at: string;
      load_order_ok: boolean;
      driver_extra_som: number;
      score: number;
    }
    const data = await request<{ slots_needed: number; offers: OfferDto[] }>('/match', {
      hub: q.hubId,
      unit_type: q.unitType,
      units_count: q.unitsCount,
      pickup_coords: { lat: q.zone.lat, lng: q.zone.lng },
    });
    return {
      slotsNeeded: data.slots_needed,
      offers: data.offers.map(
        (o): MatchOffer => ({
          tripId: o.trip_id,
          corridorName: o.corridor_name,
          driverName: o.driver_name,
          truckPlate: o.truck_plate,
          slotCodes: o.slot_codes,
          totalPriceSom: o.total_price_som,
          savedSom: o.saved_som,
          wholeTruckCheaper: o.whole_truck_cheaper,
          detourKm: o.detour_km,
          detourMinutes: o.detour_minutes,
          pickupTime: formatTime(o.pickup_at),
          loadOrderOk: o.load_order_ok,
          driverExtraSom: o.driver_extra_som,
          score: o.score,
        }),
      ),
    };
  },

  async book(q: Pick<MatchQuery, 'unitType' | 'unitsCount'> & {
    tripId: string;
    slotCodes: SlotCode[];
    workshopName: string;
    phone: string;
    zone?: PickupZone;
  }): Promise<BookingTicket> {
    const data = await request<{ pin_code: string; total_price_som: number; selected_slot_codes: SlotCode[] }>('/bookings', {
      trip_id: q.tripId,
      slot_codes: q.slotCodes,
      unit_type: q.unitType,
      units_count: q.unitsCount,
      workshop_name: q.workshopName,
      contact_phone: q.phone,
      pickup_address: q.zone?.name ?? '',
      pickup_coords: q.zone ? { lat: q.zone.lat, lng: q.zone.lng } : undefined,
    });
    return { pin: data.pin_code, totalPriceSom: data.total_price_som, slotCodes: data.selected_slot_codes };
  },
};

/** UUID рейса слишком длинный для карточки: показываем короткий номер */
export const tripLabel = (id: string) => (id.length === 36 ? `JC-${id.slice(-4).toUpperCase()}` : id);
