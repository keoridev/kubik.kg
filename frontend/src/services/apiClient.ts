import type { BatchTrip, SlotCode, UnitType } from '../types/jolcargo';
import { mockBatchTrips } from '../data/mockBishkekData';

const BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:8080/api/v1';
const HEALTH_URL = (import.meta.env.VITE_API_URL || 'http://localhost:8080').replace(/\/api\/v1\/?$/, '') + '/health';

export interface BookingPayload {
  tripId: string;
  slotCodes: SlotCode[];
  unitType: UnitType;
  unitsCount: number;
  workshopName: string;
  phone: string;
  weightKg?: number;
}

export interface BookingResult {
  success: boolean;
  bookingId: string;
  tripId: string;
  slotCodes: SlotCode[];
  totalPriceSom: number;
  escrowPin: string;
  isFallback: boolean;
}

export interface CheckinPayload {
  tripId: string;
  slotCode: SlotCode;
  pinCode: string;
  photoUrl?: string;
}

export interface CheckinResult {
  success: boolean;
  message: string;
  isFallback: boolean;
}

class ApiClient {
  private isLiveAvailable: boolean | null = null;

  async checkHealth(): Promise<boolean> {
    try {
      const controller = new AbortController();
      const timeoutId = setTimeout(() => controller.abort(), 1200);
      const res = await fetch(HEALTH_URL, {
        signal: controller.signal,
        method: 'GET',
      });
      clearTimeout(timeoutId);
      this.isLiveAvailable = res.ok;
      return res.ok;
    } catch {
      this.isLiveAvailable = false;
      return false;
    }
  }

  getIsLive(): boolean {
    return this.isLiveAvailable === true;
  }

  async getTrips(): Promise<{ data: BatchTrip[]; isFallback: boolean }> {
    try {
      const controller = new AbortController();
      const timeoutId = setTimeout(() => controller.abort(), 1500);
      const res = await fetch(`${BASE_URL}/trips`, {
        signal: controller.signal,
        headers: { 'Content-Type': 'application/json' },
      });
      clearTimeout(timeoutId);

      if (res.ok) {
        const json = await res.json();
        if (Array.isArray(json) && json.length > 0) {
          this.isLiveAvailable = true;
          return { data: json as BatchTrip[], isFallback: false };
        }
      }
    } catch {
      // transparent fallback to mock
    }

    this.isLiveAvailable = false;
    return { data: mockBatchTrips, isFallback: true };
  }

  async bookSlot(payload: BookingPayload): Promise<BookingResult> {
    const pin = Math.floor(1000 + Math.random() * 9000).toString();
    const pricePerSlot = 450;
    const totalPrice = payload.slotCodes.length * pricePerSlot;

    try {
      const controller = new AbortController();
      const timeoutId = setTimeout(() => controller.abort(), 2000);
      const res = await fetch(`${BASE_URL}/bookings`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        signal: controller.signal,
        body: JSON.stringify({
          trip_id: payload.tripId,
          slot_codes: payload.slotCodes,
          unit_type: payload.unitType,
          units_count: payload.unitsCount,
          workshop_name: payload.workshopName,
          phone: payload.phone,
        }),
      });
      clearTimeout(timeoutId);

      if (res.ok) {
        const json = await res.json();
        return {
          success: true,
          bookingId: json.booking_id || `BK-${Date.now()}`,
          tripId: payload.tripId,
          slotCodes: payload.slotCodes,
          totalPriceSom: totalPrice,
          escrowPin: json.escrow_pin || pin,
          isFallback: false,
        };
      }
    } catch {
      // transparent fallback
    }

    return {
      success: true,
      bookingId: `BK-MOCK-${Date.now().toString().slice(-4)}`,
      tripId: payload.tripId,
      slotCodes: payload.slotCodes,
      totalPriceSom: totalPrice,
      escrowPin: pin,
      isFallback: true,
    };
  }

  async checkinQr(payload: CheckinPayload): Promise<CheckinResult> {
    try {
      const controller = new AbortController();
      const timeoutId = setTimeout(() => controller.abort(), 2000);
      const res = await fetch(`${BASE_URL}/driver/checkin-qr`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        signal: controller.signal,
        body: JSON.stringify({
          pin_code: payload.pinCode,
          qr_code_hash: `qr_${payload.tripId}_${payload.slotCode}`,
          bag_photo_url: payload.photoUrl || '',
        }),
      });
      clearTimeout(timeoutId);

      if (res.ok) {
        return {
          success: true,
          message: `Груз в слоте ${payload.slotCode} успешно принят водителем на борту`,
          isFallback: false,
        };
      }
    } catch {
      // transparent fallback
    }

    return {
      success: true,
      message: `Груз в слоте ${payload.slotCode} верифицирован (ПИН ${payload.pinCode})`,
      isFallback: true,
    };
  }
}

export const apiClient = new ApiClient();
