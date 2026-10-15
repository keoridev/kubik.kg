import type { SlotCode, UnitType } from '../types/jolcargo';

const WS_URL = import.meta.env.VITE_WS_URL || 'ws://localhost:8080/ws';

export type WsEventType = 
  | 'SLOT_OCCUPIED' 
  | 'CARGO_LOADED_ON_BOARD' 
  | 'TRIP_COMPLETED' 
  | 'ESCROW_RELEASED'
  | 'HOT_DROP_ACTIVATED';

export interface WsMessage {
  type: WsEventType;
  tripId: string;
  slotCode?: SlotCode;
  workshopName?: string;
  phone?: string;
  unitsCount?: number;
  unitType?: UnitType;
  amountSom?: number;
  timestamp: string;
  message?: string;
}

type WsListener = (msg: WsMessage) => void;

class WsClient {
  private ws: WebSocket | null = null;
  private listeners: Set<WsListener> = new Set();
  private isConnected: boolean = false;
  private reconnectTimer: number | null = null;

  connect(tripId: string = 'BATCH-402') {
    if (this.ws) {
      try {
        this.ws.close();
      } catch {
        // ignore
      }
    }

    try {
      const url = `${WS_URL}?trip_id=${tripId}`;
      this.ws = new WebSocket(url);

      this.ws.onopen = () => {
        this.isConnected = true;
      };

      this.ws.onmessage = (event) => {
        try {
          const parsed = JSON.parse(event.data) as WsMessage;
          this.broadcast(parsed);
        } catch {
          // ignore malformed message
        }
      };

      this.ws.onclose = () => {
        this.isConnected = false;
        this.scheduleReconnect(tripId);
      };

      this.ws.onerror = () => {
        this.isConnected = false;
      };
    } catch {
      this.isConnected = false;
      this.scheduleReconnect(tripId);
    }
  }

  private scheduleReconnect(tripId: string) {
    if (this.reconnectTimer) return;
    this.reconnectTimer = window.setTimeout(() => {
      this.reconnectTimer = null;
      this.connect(tripId);
    }, 10000);
  }

  disconnect() {
    if (this.reconnectTimer) {
      clearTimeout(this.reconnectTimer);
      this.reconnectTimer = null;
    }
    if (this.ws) {
      try {
        this.ws.close();
      } catch {
        // ignore
      }
      this.ws = null;
    }
    this.isConnected = false;
  }

  subscribe(listener: WsListener): () => void {
    this.listeners.add(listener);
    return () => {
      this.listeners.delete(listener);
    };
  }

  broadcast(message: WsMessage) {
    this.listeners.forEach((fn) => {
      try {
        fn(message);
      } catch {
        // ignore subscriber errors
      }
    });
  }

  getIsConnected(): boolean {
    return this.isConnected;
  }

  /**
   * Simulation for interactive Demo mode:
   * Generates a realistic incoming order from a Bishkek sewing workshop via mobile app
   */
  simulateMobileOrder(targetTripId: string = 'BATCH-402', slotCode: SlotCode = 'B2'): WsMessage {
    const workshops = [
      { name: 'Швейный Цех Салкын', phone: '+996 555 881 990', cargo: '4 баула женских платьев WB', count: 4, type: 'bags' as UnitType },
      { name: 'StyleKG Atelier', phone: '+996 702 334 556', cargo: '5 коробок оверсайз WB', count: 5, type: 'boxes' as UnitType },
      { name: 'Текстиль Плюс Восток-5', phone: '+996 777 442 110', cargo: '3 баула трикотажа', count: 3, type: 'bags' as UnitType },
    ];
    const picked = workshops[Math.floor(Math.random() * workshops.length)];

    const msg: WsMessage = {
      type: 'SLOT_OCCUPIED',
      tripId: targetTripId,
      slotCode,
      workshopName: picked.name,
      phone: picked.phone,
      unitsCount: picked.count,
      unitType: picked.type,
      amountSom: 450,
      timestamp: new Date().toLocaleTimeString('ru-RU', { hour: '2-digit', minute: '2-digit' }),
      message: `Заказ с мобильного приложения JolCargo: ${picked.name} забронировал слот ${slotCode}`,
    };

    this.broadcast(msg);
    return msg;
  }
}

export const wsClient = new WsClient();
