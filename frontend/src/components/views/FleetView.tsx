import React from 'react';
import { Truck, Star } from 'lucide-react';
import { mockBatchTrips } from '../../data/mockBishkekData';

export const FleetView: React.FC = () => {
  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-extrabold text-slate-900 flex items-center gap-2">
            <Truck className="w-6 h-6 text-blue-600" />
            <span>Автопарк Hyundai Porter II (Бишкек)</span>
          </h2>
          <p className="text-sm text-slate-500 mt-1">
            Верифицированные водители, госномера КР, технический контроль и рейтинги выполнения
          </p>
        </div>

        <div className="flex items-center gap-2">
          <span className="px-3 py-1.5 bg-emerald-50 text-emerald-700 text-xs font-bold rounded-xl border border-emerald-200">
            🟢 4 машины онлайн
          </span>
        </div>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
        {mockBatchTrips.map((trip) => (
          <div
            key={trip.id}
            className="bg-white rounded-2xl border border-slate-200/80 p-5 shadow-soft space-y-4 hover:shadow-soft-lg transition-all"
          >
            <div className="flex items-start justify-between">
              <div>
                <span className="text-[10px] font-mono font-black px-2 py-0.5 rounded bg-blue-100 text-blue-800">
                  {trip.id}
                </span>
                <h3 className="text-base font-extrabold text-slate-900 mt-1.5">{trip.driverName}</h3>
                <div className="font-mono text-xs font-bold text-slate-700 bg-slate-100 px-2 py-0.5 rounded inline-block mt-0.5">
                  🇰🇬 {trip.truckPlate}
                </div>
              </div>

              <div className="flex items-center gap-1 text-xs font-black text-amber-500 bg-amber-50 px-2 py-1 rounded-lg">
                <Star className="w-3.5 h-3.5 fill-current" />
                <span>{trip.driverRating}</span>
              </div>
            </div>

            <div className="space-y-1.5 text-xs text-slate-600">
              <div className="flex items-center justify-between">
                <span>Модель:</span>
                <span className="font-semibold text-slate-800">{trip.truckModel}</span>
              </div>
              <div className="flex items-center justify-between">
                <span>Телефон:</span>
                <span className="font-mono font-medium text-slate-800">{trip.driverPhone}</span>
              </div>
              <div className="flex items-center justify-between">
                <span>Коридор:</span>
                <span className="font-medium text-blue-600 truncate max-w-[140px]">{trip.corridorName}</span>
              </div>
            </div>

            {/* Progress */}
            <div className="pt-2 border-t border-slate-100 space-y-1">
              <div className="flex items-center justify-between text-xs">
                <span className="text-slate-500">Прогресс маршрута:</span>
                <span className="font-bold text-slate-800">{trip.progressPercent}%</span>
              </div>
              <div className="w-full bg-slate-100 h-2 rounded-full overflow-hidden">
                <div 
                  className="bg-blue-600 h-full rounded-full transition-all"
                  style={{ width: `${trip.progressPercent}%` }}
                />
              </div>
            </div>

            <div className="p-2.5 bg-slate-50 rounded-xl border border-slate-200/80 flex items-center justify-between text-xs">
              <span className="text-slate-500">Доход за рейс:</span>
              <span className="font-black text-emerald-600">{trip.driverPayoutSom} сом</span>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
};
