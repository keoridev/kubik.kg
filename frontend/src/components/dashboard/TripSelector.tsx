import React from 'react';
import { 
  Truck, 
  MapPin, 
  Clock, 
  Flame, 
} from 'lucide-react';
import type { BatchTrip } from '../../types/jolcargo';

interface TripSelectorProps {
  trips: BatchTrip[];
  selectedTripId: string;
  onSelectTrip: (tripId: string) => void;
}

export const TripSelector: React.FC<TripSelectorProps> = ({
  trips,
  selectedTripId,
  onSelectTrip,
}) => {
  return (
    <div className="space-y-3">
      <div className="flex items-center justify-between">
        <h2 className="text-sm font-bold text-slate-800 uppercase tracking-wider flex items-center gap-2">
          <Truck className="w-4 h-4 text-blue-600" />
          <span>Активные сборные рейсы</span>
          <span className="text-xs px-2 py-0.5 rounded-full bg-slate-200 text-slate-700 font-semibold">
            {trips.length}
          </span>
        </h2>
        <span className="text-xs text-slate-600">Нажмите на рейс для анализа кузова</span>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-3.5">
        {trips.map((trip) => {
          const isSelected = trip.id === selectedTripId;
          const occupiedSlotsCount = trip.slots.filter((s) => s.status !== 'available').length;
          const isFull = occupiedSlotsCount === trip.slots.length;

          return (
            <button
              key={trip.id}
              onClick={() => onSelectTrip(trip.id)}
              className={`w-full text-left p-4 rounded-2xl border transition-all duration-200 relative group flex flex-col justify-between ${
                isSelected
                  ? 'bg-blue-50/70 border-blue-600 ring-2 ring-blue-500/20 shadow-md'
                  : 'bg-white border-slate-200/80 hover:border-slate-300 hover:shadow-soft'
              }`}
            >
              {/* Hot drop indicator */}
              {trip.isHotDropActive && (
                <div className="absolute -top-2 right-3 px-2 py-0.5 bg-gradient-to-r from-amber-500 to-orange-500 text-white text-[10px] font-black rounded-full shadow-sm flex items-center gap-1 uppercase tracking-wide">
                  <Flame className="w-3 h-3 fill-white" />
                  Hot Drop
                </div>
              )}

              <div>
                {/* Header: ID + Time */}
                <div className="flex items-center justify-between mb-2">
                  <div className="flex items-center gap-2">
                    <span className={`font-mono text-xs font-bold px-2.5 py-1 rounded-lg ${
                      isSelected ? 'bg-blue-600 text-white' : 'bg-slate-100 text-slate-800'
                    }`}>
                      {trip.id}
                    </span>
                    <span className="text-xs font-semibold text-slate-600 flex items-center gap-1">
                      <Clock className="w-3 h-3 text-slate-400" />
                      {trip.departureTime}
                    </span>
                  </div>
                  <span className="text-[11px] font-semibold text-slate-600">
                    ETA: {trip.etaTime}
                  </span>
                </div>

                {/* Destination Hub */}
                <div className="font-bold text-sm text-slate-900 group-hover:text-blue-600 transition-colors line-clamp-1 mb-1">
                  {trip.destinationHub}
                </div>

                {/* Corridor */}
                <div className="text-xs text-slate-600 line-clamp-1 mb-3 flex items-center gap-1">
                  <MapPin className="w-3 h-3 text-slate-400 shrink-0" />
                  <span className="truncate">{trip.corridorName}</span>
                </div>
              </div>

              {/* Bottom: Porter details & Slot Mini Matrix */}
              <div className="pt-2 border-t border-slate-200/60 flex items-center justify-between">
                <div>
                  <div className="text-xs font-semibold text-slate-800">{trip.driverName}</div>
                  <div className="text-[10px] font-mono text-slate-600">{trip.truckPlate}</div>
                </div>

                {/* Mini Slot Dots (6 slots: A1, A2, B1, B2, C1, C2) */}
                <div className="flex flex-col items-end gap-1">
                  <div className="grid grid-cols-3 gap-1">
                    {trip.slots.map((s) => (
                      <div
                        key={s.id}
                        title={`Слот ${s.slotCode}: ${s.status === 'occupied' ? 'Занят' : s.status === 'reserved' ? 'Бронь' : 'Свободен'}`}
                        className={`w-2.5 h-2.5 rounded-sm transition-all ${
                          s.status === 'occupied'
                            ? 'bg-emerald-500'
                            : s.status === 'reserved'
                            ? 'bg-amber-400'
                            : 'bg-slate-200 border border-slate-300'
                        }`}
                      />
                    ))}
                  </div>
                  <span className={`text-[10px] font-bold ${isFull ? 'text-emerald-600' : 'text-slate-500'}`}>
                    {occupiedSlotsCount}/6 слотов
                  </span>
                </div>
              </div>
            </button>
          );
        })}
      </div>
    </div>
  );
};
