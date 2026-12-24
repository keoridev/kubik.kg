import React, { useState } from 'react';
import { 
  Truck, 
  MapPin, 
  Layers, 
  Map as MapIcon, 
} from 'lucide-react';
import type { BatchTrip, CargoSlot, SlotCode, WaypointStop } from '../../types/jolcargo';
import { BishkekRouteMap } from './BishkekRouteMap';
import { PorterXrayBay } from './PorterXrayBay';
import type { PhoneOrder } from './PorterXrayBay';
import { HUBS } from '../../services/demoMatch';
import { tripLabel } from '../../services/apiClient';

interface LiveDispatchCenterProps {
  trips: BatchTrip[];
  activeTrip: BatchTrip;
  onSelectTrip: (id: string) => void;
  /** Только в демо: на сервере скидок и пересадки пока нет */
  onTriggerRescueHotDrop?: (tripId: string) => void;
  onAddOrder: (slot: CargoSlot, order: PhoneOrder) => Promise<void>;
  onSwapSlots?: (fromCode: SlotCode, toCode: SlotCode) => void;
  onPreviewPhoto: (url: string) => void;
  onPreviewWbPass: (stop: WaypointStop) => void;
}

export const LiveDispatchCenter: React.FC<LiveDispatchCenterProps> = ({
  trips,
  activeTrip,
  onSelectTrip,
  onTriggerRescueHotDrop,
  onAddOrder,
  onSwapSlots,
  onPreviewPhoto,
  onPreviewWbPass,
}) => {
  const [hubFilter, setHubFilter] = useState<string>('all');
  const [activeInspectorTab, setActiveInspectorTab] = useState<'map' | 'xray'>('map');
  const [rescuingTripId, setRescuingTripId] = useState<string | null>(null);

  const hubs = [
    { id: 'all', label: 'Все' },
    ...HUBS,
  ];

  const filteredTrips = trips.filter((t) => {
    if (hubFilter === 'all') return true;
    return t.hubId === hubFilter;
  });

  const handleRescueClick = (e: React.MouseEvent, tripId: string) => {
    e.stopPropagation();
    setRescuingTripId(tripId);
    setTimeout(() => {
      onTriggerRescueHotDrop?.(tripId);
      setRescuingTripId(null);
    }, 1200);
  };

  return (
    <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
      {/* ========================================================= */}
      {/* LEFT COLUMN (5 cols) — Очередь сборных рейсов             */}
      {/* ========================================================= */}
      <div className="lg:col-span-5 space-y-4">
        {/* Hub Filters */}
        <div className="bg-white rounded-2xl border border-slate-200 p-4 shadow-xs space-y-2.5">
          <div className="flex items-center justify-between">
            <h3 className="font-bold text-slate-800 text-xs uppercase tracking-wider flex items-center gap-2">
              <Truck className="w-4 h-4 text-blue-600" />
              <span>Сборные рейсы</span>
            </h3>
            <span className="text-xs text-slate-400">
              {filteredTrips.length} на линии
            </span>
          </div>

          <div className="flex flex-wrap items-center gap-1.5">
            {hubs.map((hub) => (
              <button
                key={hub.id}
                onClick={() => setHubFilter(hub.id)}
                className={`px-3 py-1.5 rounded-xl text-xs font-medium transition-all ${
                  hubFilter === hub.id
                    ? 'bg-blue-600 text-white shadow-xs'
                    : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
                }`}
              >
                {hub.label}
              </button>
            ))}
          </div>
        </div>

        {/* Trips List Cards */}
        <div className="space-y-3">
          {filteredTrips.length === 0 && (
            <p className="p-5 rounded-2xl border border-dashed border-slate-300 text-sm text-slate-500">
              Рейсов не нашлось. Измените поиск или выберите другой хаб.
            </p>
          )}
          {filteredTrips.map((trip) => {
            const isSelected = trip.id === activeTrip.id;
            const occupiedCount = trip.slots.filter((s) => s.status !== 'available').length;
            const percent = Math.round((occupiedCount / 6) * 100);
            const isNeedsDiscount = occupiedCount < 4;
            const isRescuingThis = rescuingTripId === trip.id;

            return (
              <div
                key={trip.id}
                onClick={() => onSelectTrip(trip.id)}
                className={`p-5 rounded-2xl border transition-all cursor-pointer bg-white ${
                  isSelected
                    ? 'border-blue-600 ring-2 ring-blue-500/10 shadow-sm'
                    : 'border-slate-200 hover:border-slate-300'
                }`}
              >
                {/* Header: Batch ID, Driver & Plate */}
                <div className="flex items-center justify-between gap-2 mb-1.5">
                  <div className="flex items-center gap-2">
                    <span className="font-mono text-xs font-bold text-slate-900">
                      {tripLabel(trip.id)}
                    </span>
                    <span className="text-slate-300">•</span>
                    <span className="text-xs font-semibold text-slate-800">
                      {trip.driverName}
                    </span>
                  </div>
                  <span className="font-mono text-[11px] text-slate-400">
                    {trip.truckPlate}
                  </span>
                </div>

                {/* Corridor & Destination */}
                <div className="mb-3">
                  <div className="text-xs font-medium text-slate-700">
                    {trip.destinationHub}
                  </div>
                  <div className="text-[11px] text-slate-400 truncate flex items-center gap-1 mt-0.5">
                    <MapPin className="w-3 h-3 shrink-0" />
                    <span>{trip.corridorName}</span>
                  </div>
                </div>

                {/* Slender Neat Progress Bar + Text */}
                <div className="space-y-1.5 mb-3">
                  <div className="flex items-center justify-between text-xs text-slate-600">
                    <span className="font-medium">
                      Занято {occupiedCount} из 6 мест
                    </span>
                    <span className="text-slate-400">
                      {trip.minutesToDeparture < 0 ? 'Выехал в' : 'Выезд в'} {trip.departureTime}
                    </span>
                  </div>
                  <div className="w-full bg-slate-100 rounded-full h-1.5 overflow-hidden">
                    <div 
                      className={`h-full rounded-full transition-all duration-300 ${
                        occupiedCount >= 5 ? 'bg-blue-600' : 'bg-slate-400'
                      }`}
                      style={{ width: `${percent}%` }}
                    />
                  </div>
                </div>

                {/* Quiet Financial Summary & Optional Small Discount Button */}
                <div className="flex flex-wrap items-center justify-between gap-2 pt-2 border-t border-slate-100 text-[11px] text-slate-500">
                  <div className="min-w-0">
                    Собрано: <span className="font-bold text-slate-800">{trip.totalCollectedSom} с</span>
                    {' • '}
                    Водителю: <span className="font-semibold text-slate-700">{trip.driverPayoutSom} с</span>
                  </div>

                  {/* Small Neat Button: "Сделать скидку -30%" */}
                  {onTriggerRescueHotDrop && isNeedsDiscount && (
                    <button
                      onClick={(e) => handleRescueClick(e, trip.id)}
                      disabled={isRescuingThis}
                      className="px-2.5 py-1 rounded-lg text-[11px] font-semibold bg-slate-100 hover:bg-slate-200 text-slate-700 transition-colors shrink-0"
                    >
                      {isRescuingThis ? 'Отправка...' : 'Сделать скидку -30%'}
                    </button>
                  )}
                </div>
              </div>
            );
          })}
        </div>
      </div>

      {/* ========================================================= */}
      {/* RIGHT COLUMN (7 cols) — Инспектор выбранного рейса        */}
      {/* ========================================================= */}
      <div className="lg:col-span-7 space-y-4">
        <div className="bg-white rounded-2xl border border-slate-200 p-4 sm:p-6 shadow-xs space-y-4">
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 pb-3 border-b border-slate-100">
            <div className="min-w-0">
              <div className="flex items-center gap-2 flex-wrap">
                <span className="font-mono text-xs font-bold px-2 py-0.5 rounded bg-slate-100 text-slate-800 shrink-0">
                  {tripLabel(activeTrip.id)}
                </span>
                <h3 className="font-bold text-slate-900 text-sm truncate">
                  {activeTrip.destinationHub}
                </h3>
              </div>
              <p className="text-xs text-slate-400 mt-0.5 truncate">
                Водитель: {activeTrip.driverName} • Отправление в {activeTrip.departureTime} (ETA {activeTrip.etaTime})
              </p>
            </div>

            {/* Minimalist Tabs: Map vs Cargo Bay */}
            <div className="flex items-center p-1 bg-slate-100 rounded-xl w-full sm:w-auto shrink-0">
              <button
                onClick={() => setActiveInspectorTab('map')}
                className={`flex-1 sm:flex-initial flex items-center justify-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-semibold transition-all ${
                  activeInspectorTab === 'map'
                    ? 'bg-white text-slate-900 shadow-xs'
                    : 'text-slate-500 hover:text-slate-900'
                }`}
              >
                <MapIcon className="w-3.5 h-3.5 text-blue-600 shrink-0" />
                <span>Карта маршрута</span>
              </button>

              <button
                onClick={() => setActiveInspectorTab('xray')}
                className={`flex-1 sm:flex-initial flex items-center justify-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-semibold transition-all ${
                  activeInspectorTab === 'xray'
                    ? 'bg-white text-slate-900 shadow-xs'
                    : 'text-slate-500 hover:text-slate-900'
                }`}
              >
                <Layers className="w-3.5 h-3.5 text-blue-600 shrink-0" />
                <span>Схема кузова 6 мест</span>
              </button>
            </div>
          </div>

          {/* TAB A: Daytime Map */}
          {activeInspectorTab === 'map' && (
            <BishkekRouteMap
              key={activeTrip.id}
              trip={activeTrip}
              onPreviewPhoto={onPreviewPhoto}
              onPreviewWbPass={onPreviewWbPass}
            />
          )}

          {/* TAB B: Porter 6-Slot Bay */}
          {activeInspectorTab === 'xray' && (
            <PorterXrayBay
              key={activeTrip.id}
              slots={activeTrip.slots}
              truckPlate={activeTrip.truckPlate}
              driverName={activeTrip.driverName}
              onAddOrder={onAddOrder}
              onSwapSlots={onSwapSlots}
              onPreviewPhoto={onPreviewPhoto}
            />
          )}
        </div>
      </div>
    </div>
  );
};
