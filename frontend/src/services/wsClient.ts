const WS_URL = import.meta.env.VITE_WS_URL || 'ws://localhost:8080/ws';
const RECONNECT_MS = 5000;

interface ServerEvent {
  type: 'SLOTS_UPDATED' | 'DRIVER_SCANNED' | 'TRIP_STATUS_CHANGE' | 'BOOKING_CONFIRMED';
  trip_id: string;
  payload: { workshop_name?: string; booked_slots?: string[]; message?: string };
}

const describe = ({ type, payload }: ServerEvent): string | null => {
  switch (type) {
    case 'SLOTS_UPDATED':
      return payload.workshop_name ? `${payload.workshop_name}: забронировано ${payload.booked_slots?.join(', ')}` : null;
    case 'DRIVER_SCANNED':
      return `${payload.workshop_name ?? 'Заказ'}: груз на борту`;
    default:
      return payload.message ?? null;
  }
};

/**
 * Подписка на события всех рейсов. onChange вызывается на каждое событие и после каждого
 * подключения (пока связи не было, данные могли устареть). Возвращает функцию отписки.
 */
export function subscribeToTrips(onChange: (message: string | null) => void): () => void {
  let socket: WebSocket | null = null;
  let timer: number | undefined;
  let stopped = false;

  const open = () => {
    socket = new WebSocket(WS_URL);
    socket.onopen = () => onChange(null);
    socket.onmessage = (event) => {
      try {
        onChange(describe(JSON.parse(event.data) as ServerEvent));
      } catch {
        console.warn('Непонятное событие WebSocket', event.data);
      }
    };
    socket.onclose = () => {
      if (!stopped) timer = window.setTimeout(open, RECONNECT_MS);
    };
  };
  open();

  return () => {
    stopped = true;
    window.clearTimeout(timer);
    socket?.close();
  };
}
