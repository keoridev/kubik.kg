import React from 'react';
import { Flame, ArrowRight, Zap } from 'lucide-react';
import type { BatchTrip } from '../../types/jolcargo';

interface HotDropBannerProps {
  trip: BatchTrip;
  onBookHotDrop?: () => void;
}

export const HotDropBanner: React.FC<HotDropBannerProps> = ({ trip, onBookHotDrop }) => {
  if (!trip.isHotDropActive) return null;

  const availableLifoSlots = trip.slots.filter(
    (s) => s.status === 'available' && (s.slotCode === 'C1' || s.slotCode === 'C2')
  );

  return (
    <div className="bg-gradient-to-r from-amber-500 via-orange-500 to-amber-600 rounded-2xl p-4 text-white shadow-soft flex flex-col sm:flex-row sm:items-center justify-between gap-3">
      <div className="flex items-center gap-3">
        <div className="w-10 h-10 rounded-xl bg-white/20 backdrop-blur-xs flex items-center justify-center shrink-0">
          <Flame className="w-6 h-6 text-white animate-bounce" />
        </div>
        <div>
          <div className="flex items-center gap-2">
            <span className="font-black text-sm uppercase tracking-wider text-amber-100 flex items-center gap-1">
              <Zap className="w-3.5 h-3.5 fill-current" />
              Горящий LIFO-слот (Hot Drop)
            </span>
            <span className="px-2 py-0.5 rounded-full bg-white/25 text-white text-[10px] font-extrabold uppercase">
              Скидка 15%
            </span>
          </div>
          <p className="text-xs text-white/95 mt-0.5">
            Рейс {trip.id} ({trip.corridorName}) отправляется в {trip.departureTime}. Осталось {availableLifoSlots.length > 0 ? availableLifoSlots.length : 1} место у задних дверей!
          </p>
        </div>
      </div>

      <div className="flex items-center gap-2 shrink-0">
        <button
          onClick={onBookHotDrop}
          className="w-full sm:w-auto px-4 py-2 bg-white text-slate-900 hover:bg-amber-50 font-bold text-xs rounded-xl shadow-md transition-all flex items-center justify-center gap-1.5"
        >
          <span>Предложить цеху за 400 сом</span>
          <ArrowRight className="w-3.5 h-3.5" />
        </button>
      </div>
    </div>
  );
};
