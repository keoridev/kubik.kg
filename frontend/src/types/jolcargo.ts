/**
 * JolCargo (CargoPool KG) — B2B Logistics Platform
 * Strict TypeScript types matching Go 1.23+ Clean Architecture backend
 */

export type SlotStatus = 'available' | 'reserved' | 'occupied';

export type UnitType = 'bags' | 'boxes' | 'rolls';

export type SlotCode = 'A1' | 'A2' | 'B1' | 'B2' | 'C1' | 'C2';

export type SlotPositionLabel = 'Вглубь у кабины' | 'Центр кузова' | 'У дверей (LIFO)';

export type DestinationHub = 
  | 'СЦ Wildberries (ул. Абаканская, 121)'
  | 'Рынок Дордой'
  | 'Рынок Мадина'
  | 'Фулфилмент';

export type BishkekDistrict = 
  | 'Восток-5' 
  | 'Район ТЭЦ' 
  | 'Аламедин-1' 
  | 'Ак-Орго' 
  | 'Кызыл-Аскер' 
  | 'Кок-Жар' 
  | 'Дордой';

export type WaypointStatus = 'loaded' | 'current' | 'pending';

export type PaymentMethod = 'MBank B2B' | 'ELQR';

export type EscrowStatus = 'escrow_held' | 'released_to_driver' | 'refunded';

export type UserRole = 'dispatcher' | 'warehouse';

/**
 * CargoSlot — Ячейка в кузове грузового Hyundai Porter II
 * 6 стандартных мест (A1, A2, B1, B2, C1, C2)
 */
export interface CargoSlot {
  id: string;
  slotCode: SlotCode;
  positionLabel: SlotPositionLabel;
  basePriceSom: 450 | 500 | number;
  status: SlotStatus;
  occupiedByWorkshop?: string;
  unitsCount?: number;
  unitType?: UnitType;
  photoUrl?: string;
  qrVerified?: boolean;
  phone?: string;
  weightKg?: number;
  escrowPin?: string;
}

/**
 * WaypointStop — Точка маршрута (сбор груза в швейном цехе г. Бишкек)
 */
export interface WaypointStop {
  order: number; // 1..4
  workshopName: string; // e.g. 'Цех Айпери'
  district: BishkekDistrict | string;
  address: string; // e.g. 'ул. Мамбетова 24'
  lat: number;
  lng: number;
  slotsBooked: string[]; // e.g. ['A1', 'A2']
  cargoDescription: string; // e.g. '2 баула WB • 50 кг'
  landmark: string; // e.g. 'Синие ворота за АЗС'
  status: WaypointStatus;
  checkInPhotoUrl?: string;
  wbPassAttached?: boolean;
  qrVerifiedAi?: boolean;
}

/**
 * BatchTrip — Сборный рейс грузовика Hyundai Porter II
 */
export interface BatchTrip {
  id: string; // e.g. 'BATCH-402'
  corridorName: string; // e.g. 'Восток-5 ➔ ТЭЦ ➔ СЦ WB Абаканская'
  destinationHub: DestinationHub | string;
  hubId: string; // 'wb_abakanskaya'
  hubLocation: { lat: number; lng: number };
  departureTime: string; // e.g. '14:30'
  minutesToDeparture: number; // e.g. 18 min
  etaTime: string; // e.g. '15:15'
  driverName: string; // e.g. 'Азамат Касымов'
  driverPhone?: string; // e.g. '+996 700 987 654'
  truckModel?: string; // 'Hyundai Porter II'
  truckPlate: string; // e.g. '01KG 774 AB'
  driverRating?: number; // e.g. 4.9
  fullTruckPriceSom: number; // 1300
  totalCollectedSom: number;
  driverPayoutSom: number;
  platformFeeSom: number;
  isHotDropActive: boolean;
  progressPercent?: number;
  slots: CargoSlot[];
  waypoints: WaypointStop[];
}

/**
 * EscrowTransaction — Защищенная сделка в сомах через MBank B2B или ELQR
 */
export interface EscrowTransaction {
  id: string;
  tripId: string;
  workshopName: string;
  amountSom: number;
  paymentMethod: PaymentMethod;
  status: EscrowStatus;
  createdAt: string;
  qrPinCode: string; // e.g. '4829'
  photoProofUrl?: string;
  cargoSummary?: string;
}

/** JolMatch — подбор попутного рейса под груз */
export interface PickupZone {
  id: string;
  name: string;
  lat: number;
  lng: number;
}

export interface MatchQuery {
  hubId: string;
  zone: PickupZone;
  unitType: UnitType;
  unitsCount: number;
}

export interface MatchOffer {
  tripId: string;
  corridorName: string;
  driverName: string;
  truckPlate: string;
  slotCodes: SlotCode[];
  totalPriceSom: number;
  savedSom: number;
  wholeTruckCheaper: boolean;
  detourKm: number;
  detourMinutes: number;
  pickupTime: string;
  loadOrderOk: boolean;
  driverExtraSom: number;
  score: number;
}

export interface MatchResult {
  slotsNeeded: number;
  offers: MatchOffer[];
}

export interface BookingTicket {
  pin: string;
  totalPriceSom: number;
  slotCodes: SlotCode[];
}

/**
 * Dispatcher Stats Summary & KPI Row Data
 */
export interface DispatcherStats {
  activePortersCount: number;
  totalSlotsCount: number;
  occupiedSlotsCount: number;
  totalEscrowHeldSom: number;
  hotDropsCount: number;
  totalWorkshopsServedToday: number;
}

export interface DispatcherKpiData {
  todayGmvSom: number;
  gmvGrowthPercent?: number;
  netFeeSom: number;
  takeRatePercent: number;
  avgOccupancyPercent: number;
  avgSlotsOccupied: number;
  workshopsSavedTodaySom: number;
}

/**
 * Warehouse Ramp Arrivals (Airport Style)
 */
export interface WarehouseArrivalPorter {
  id: string;
  tripId: string;
  driverName: string;
  truckPlate: string;
  driverPhone: string;
  etaMinutes: number;
  rampNumber: string;
  destinationHub: string;
  totalBags: number;
  totalBoxes: number;
  totalRolls: number;
  status: 'on_the_way' | 'at_checkpoint' | 'unloading_lifo' | 'completed';
  manifestId: string;
  workshopsCount: number;
}

/**
 * AI-Parsed WhatsApp Order from Fulfillment Manager
 */
export interface ParsedWhatsAppOrder {
  id: string;
  workshopName: string;
  district: string;
  address: string;
  phone: string;
  cargo: string;
  unitsCount: number;
  unitType: UnitType;
  suggestedSlot: SlotCode;
}
