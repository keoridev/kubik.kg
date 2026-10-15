import React, { useState } from 'react';
import { 
  MapPin, 
  CheckCircle2, 
  Clock, 
  Navigation, 
  FileText, 
  Image as ImageIcon, 
} from 'lucide-react';
import type { WaypointStop } from '../../types/jolcargo';

interface WaypointsTimelineProps {
  waypoints: WaypointStop[];
  destinationHub: string;
}

export const WaypointsTimeline: React.FC<WaypointsTimelineProps> = ({
  waypoints,
  destinationHub,
}) => {
  const [activePhoto, setActivePhoto] = useState<string | null>(null);

  return (
    <div className="bg-white rounded-2xl border border-slate-200/80 shadow-soft p-5">
      {/* Header */}
      <div className="flex items-center justify-between pb-3 mb-4 border-b border-slate-100">
        <div>
          <h3 className="font-extrabold text-slate-900 text-base flex items-center gap-2">
            <Navigation className="w-4 h-4 text-blue-600" />
            <span>Маршрут сбора груза (Бишкек)</span>
          </h3>
          <p className="text-xs text-slate-500 mt-0.5">
            Точки забора в цехах ➔ Финиш: {destinationHub}
          </p>
        </div>
        <span className="text-xs font-bold text-slate-700 bg-slate-100 px-2.5 py-1 rounded-lg">
          {waypoints.length} остановки
        </span>
      </div>

      {/* Timeline Steps */}
      <div className="relative pl-6 space-y-5 before:absolute before:left-2.5 before:top-3 before:bottom-3 before:w-0.5 before:bg-slate-200">
        {waypoints.map((stop) => {
          const isLoaded = stop.status === 'loaded';
          const isCurrent = stop.status === 'current';
          const isPending = stop.status === 'pending';

          return (
            <div key={stop.order} className="relative group">
              {/* Bullet on timeline */}
              <div
                className={`absolute -left-6 top-1.5 w-5 h-5 rounded-full flex items-center justify-center ring-4 ring-white ${
                  isLoaded
                    ? 'bg-emerald-500 text-white'
                    : isCurrent
                    ? 'bg-blue-600 text-white animate-pulse'
                    : 'bg-slate-200 text-slate-500'
                }`}
              >
                {isLoaded ? (
                  <CheckCircle2 className="w-3.5 h-3.5" />
                ) : isCurrent ? (
                  <span className="w-2 h-2 rounded-full bg-white"></span>
                ) : (
                  <span className="text-[10px] font-bold">{stop.order}</span>
                )}
              </div>

              {/* Card */}
              <div className="bg-slate-50/80 hover:bg-slate-50 border border-slate-200/80 rounded-xl p-3.5 transition-colors">
                {/* Top: Workshop name + Status badge */}
                <div className="flex items-center justify-between gap-2 mb-1">
                  <div className="flex items-center gap-2">
                    <span className="font-bold text-sm text-slate-900">
                      {stop.workshopName}
                    </span>
                    <span className="text-[11px] font-semibold px-2 py-0.5 rounded-full bg-blue-100/70 text-blue-800">
                      {stop.district}
                    </span>
                  </div>

                  <div>
                    {isLoaded && (
                      <span className="text-[11px] font-bold text-emerald-700 bg-emerald-100 px-2 py-0.5 rounded-full flex items-center gap-1">
                        <CheckCircle2 className="w-3 h-3" />
                        Загружен
                      </span>
                    )}
                    {isCurrent && (
                      <span className="text-[11px] font-bold text-blue-700 bg-blue-100 px-2 py-0.5 rounded-full flex items-center gap-1">
                        <span className="w-1.5 h-1.5 rounded-full bg-blue-600 animate-ping"></span>
                        На точке сбора
                      </span>
                    )}
                    {isPending && (
                      <span className="text-[11px] font-medium text-slate-500 bg-slate-200 px-2 py-0.5 rounded-full flex items-center gap-1">
                        <Clock className="w-3 h-3" />
                        В очереди
                      </span>
                    )}
                  </div>
                </div>

                {/* Address & Landmark */}
                <div className="text-xs text-slate-600 mb-2 flex items-start gap-1.5">
                  <MapPin className="w-3.5 h-3.5 text-slate-400 shrink-0 mt-0.5" />
                  <div>
                    <span className="font-medium text-slate-800">{stop.address}</span>
                    <span className="text-slate-500 ml-1">({stop.landmark})</span>
                  </div>
                </div>

                {/* Cargo Details & Slots */}
                <div className="flex flex-wrap items-center justify-between gap-2 pt-2 border-t border-slate-200/60 text-xs">
                  <div className="text-slate-500 font-medium">
                    {stop.cargoDescription}
                  </div>

                  <div className="flex items-center gap-2">
                    {/* Booked slots chips */}
                    <div className="flex items-center gap-1">
                      {stop.slotsBooked.map((s) => (
                        <span
                          key={s}
                          className="font-mono text-[10px] font-bold bg-slate-200 text-slate-700 px-1.5 py-0.5 rounded"
                        >
                          Слот {s}
                        </span>
                      ))}
                    </div>

                    {/* WB Pass badge */}
                    {stop.wbPassAttached && (
                      <span
                        title="Электронный пропуск и штрихкод WB Абаканская прикреплены"
                        className="text-[10px] font-bold text-purple-700 bg-purple-100 px-2 py-0.5 rounded flex items-center gap-1"
                      >
                        <FileText className="w-3 h-3" />
                        WB Талон
                      </span>
                    )}

                    {/* Check-in photo thumbnail */}
                    {stop.checkInPhotoUrl && (
                      <button
                        onClick={() => setActivePhoto(stop.checkInPhotoUrl || null)}
                        className="text-[10px] font-semibold text-blue-600 hover:text-blue-800 bg-blue-50 px-2 py-0.5 rounded border border-blue-200 flex items-center gap-1 transition-colors"
                      >
                        <ImageIcon className="w-3 h-3" />
                        Фото груза
                      </button>
                    )}
                  </div>
                </div>
              </div>
            </div>
          );
        })}

        {/* Final Hub Destination */}
        <div className="relative group">
          <div className="absolute -left-6 top-1.5 w-5 h-5 rounded-full bg-slate-900 text-white flex items-center justify-center ring-4 ring-white">
            <span className="text-[10px] font-black">🏁</span>
          </div>
          <div className="bg-slate-900 text-white rounded-xl p-3 shadow-md flex items-center justify-between">
            <div>
              <div className="text-[11px] text-blue-400 font-bold uppercase tracking-wider">
                Финальная точка сдачи
              </div>
              <div className="text-sm font-extrabold text-white">{destinationHub}</div>
            </div>
            <span className="text-xs bg-slate-800 text-slate-300 px-2.5 py-1 rounded-lg font-mono">
              LIFO выгрузка
            </span>
          </div>
        </div>
      </div>

      {/* Photo Modal Preview */}
      {activePhoto && (
        <div
          onClick={() => setActivePhoto(null)}
          className="fixed inset-0 z-50 bg-black/70 backdrop-blur-sm flex items-center justify-center p-4 cursor-pointer"
        >
          <div
            onClick={(e) => e.stopPropagation()}
            className="bg-white rounded-2xl overflow-hidden max-w-md w-full shadow-2xl animate-in fade-in zoom-in-95 duration-200"
          >
            <div className="p-3 bg-slate-900 text-white flex items-center justify-between">
              <span className="text-xs font-bold">Фотоконтроль погрузки водителя</span>
              <button
                onClick={() => setActivePhoto(null)}
                className="text-slate-400 hover:text-white text-xs px-2 py-0.5 rounded bg-slate-800"
              >
                ✕ Закрыть
              </button>
            </div>
            <img
              src={activePhoto}
              alt="Фотография груза цеха"
              className="w-full h-72 object-cover"
            />
            <div className="p-3 bg-slate-50 text-xs text-slate-500 flex items-center justify-between">
              <span>Снято в точке забора водителем Porter II</span>
              <span className="font-mono text-emerald-600 font-bold">Geo & Timestamp OK</span>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
