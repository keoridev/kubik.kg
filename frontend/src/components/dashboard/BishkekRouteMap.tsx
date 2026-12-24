import React, { useState, useEffect } from 'react';
import {
  Play,
  Pause,
  RotateCcw,
  Truck,
  Navigation,
  CheckCircle2,
  FileText,
  Image as ImageIcon,
} from 'lucide-react';
import type { BatchTrip, WaypointStop } from '../../types/jolcargo';

interface BishkekRouteMapProps {
  trip: BatchTrip;
  onPreviewPhoto?: (url: string) => void;
  onPreviewWbPass?: (stop: WaypointStop) => void;
}

export const BishkekRouteMap: React.FC<BishkekRouteMapProps> = ({
  trip,
  onPreviewPhoto,
  onPreviewWbPass,
}) => {
  const [isPlaying, setIsPlaying] = useState<boolean>(false);
  const [truckProgress, setTruckProgress] = useState<number>(0.25);
  const [activeStopIndex, setActiveStopIndex] = useState<number>(0);

  // Coordinate normalization to SVG viewport (800x420)
  const toSvgCoords = (lat: number, lng: number) => {
    const minLng = 74.50;
    const maxLng = 74.70;
    const minLat = 42.83;
    const maxLat = 42.91;

    const x = ((lng - minLng) / (maxLng - minLng)) * 740 + 30;
    const y = 390 - ((lat - minLat) / (maxLat - minLat)) * 340;
    // Дордой севернее границы схемы: прижимаем точку к краю, а не теряем за кадром
    return { x: Math.min(700, Math.max(80, Math.round(x))), y: Math.min(385, Math.max(40, Math.round(y))) };
  };

  const stopPoints = trip.waypoints.map((w) => ({
    ...w,
    svg: toSvgCoords(w.lat, w.lng),
  }));

  const hubCoords = toSvgCoords(trip.hubLocation.lat, trip.hubLocation.lng);
  const isWb = trip.hubId === 'wb_abakanskaya';

  const allPathPoints = [
    ...stopPoints.map((s) => s.svg),
    hubCoords,
  ];

  const pathData = allPathPoints.reduce((acc, pt, i) => {
    return i === 0 ? `M ${pt.x} ${pt.y}` : `${acc} L ${pt.x} ${pt.y}`;
  }, '');

  const getTruckPosition = (t: number) => {
    if (allPathPoints.length < 2) return { ...hubCoords, angle: 0 };
    const totalSegments = allPathPoints.length - 1;
    const segFloat = t * totalSegments;
    const segIndex = Math.min(Math.floor(segFloat), totalSegments - 1);
    const subT = segFloat - segIndex;

    const p1 = allPathPoints[segIndex];
    const p2 = allPathPoints[segIndex + 1];

    const x = p1.x + (p2.x - p1.x) * subT;
    const y = p1.y + (p2.y - p1.y) * subT;
    const angle = (Math.atan2(p2.y - p1.y, p2.x - p1.x) * 180) / Math.PI;

    return { x, y, angle };
  };

  const truckPos = getTruckPosition(truckProgress);

  useEffect(() => {
    if (!isPlaying) return;
    const interval = setInterval(() => {
      setTruckProgress((prev) => {
        if (prev >= 1) {
          setIsPlaying(false);
          return 1;
        }
        return prev + 0.015;
      });
    }, 120);
    return () => clearInterval(interval);
  }, [isPlaying]);

  return (
    <div className="space-y-4">
      {/* Light Clean Controls Bar */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 bg-white border border-slate-200 p-3.5 rounded-2xl shadow-xs">
        <div className="flex items-center gap-3 min-w-0">
          <div className="w-8 h-8 rounded-xl bg-blue-50 text-blue-600 flex items-center justify-center font-bold shrink-0">
            <Truck className="w-4 h-4" />
          </div>
          <div className="min-w-0">
            <div className="text-xs font-bold text-slate-800 flex items-center gap-2 flex-wrap">
              <span>Карта маршрута (Бишкек)</span>
              <span className="text-[11px] font-mono font-medium text-slate-400">
                {trip.truckPlate}
              </span>
            </div>
            <div className="text-[11px] text-slate-500 truncate" title={trip.corridorName}>
              {trip.corridorName}
            </div>
          </div>
        </div>

        <div className="flex items-center gap-2 shrink-0 self-end sm:self-auto">
          <button
            onClick={() => setIsPlaying((p) => !p)}
            className={`px-3 py-1.5 rounded-xl font-semibold text-xs flex items-center gap-1.5 transition-all ${isPlaying
              ? 'bg-slate-100 hover:bg-slate-200 text-slate-700'
              : 'bg-blue-600 hover:bg-blue-700 text-white shadow-xs'
              }`}
          >
            {isPlaying ? (
              <>
                <Pause className="w-3.5 h-3.5" /> <span>Пауза</span>
              </>
            ) : (
              <>
                <Play className="w-3.5 h-3.5 fill-current" />
                <span className="hidden sm:inline">Смоделировать движение</span>
                <span className="sm:hidden">Движение</span>
              </>
            )}
          </button>

          <button
            onClick={() => {
              setIsPlaying(false);
              setTruckProgress(0);
            }}
            title="Сбросить в начало"
            className="p-1.5 rounded-xl bg-slate-50 hover:bg-slate-100 text-slate-500 border border-slate-200"
          >
            <RotateCcw className="w-4 h-4" />
          </button>
        </div>
      </div>

      {/* Daytime 2GIS Style Light Vector Map */}
      <div className="relative bg-[#F1F5F9] rounded-2xl border border-slate-200 overflow-hidden shadow-xs">
        <svg
          viewBox="0 0 800 420"
          className="w-full h-auto select-none font-sans"
          style={{ maxHeight: '420px' }}
        >
          {/* Daytime base */}
          <rect width="100%" height="100%" fill="#F1F5F9" />

          {/* District blocks (subtle light gray/green patches) */}
          <rect x="420" y="240" width="160" height="120" rx="16" fill="#E2E8F0" opacity="0.4" />
          <rect x="520" y="80" width="180" height="130" rx="16" fill="#E2E8F0" opacity="0.4" />
          <rect x="60" y="220" width="160" height="140" rx="16" fill="#E2E8F0" opacity="0.3" />

          {/* White Street Network (like 2GIS / Apple Maps) */}
          {/* Chuy Ave (Main East-West) */}
          <line x1="30" y1="210" x2="770" y2="210" stroke="#CBD5E1" strokeWidth="10" strokeLinecap="round" />
          <line x1="30" y1="210" x2="770" y2="210" stroke="#FFFFFF" strokeWidth="8" strokeLinecap="round" />
          <text x="50" y="200" fill="#64748B" fontSize="10" fontWeight="600">пр. Чуй</text>

          {/* Jibek Jolu (North East-West) */}
          <line x1="30" y1="130" x2="770" y2="130" stroke="#CBD5E1" strokeWidth="8" />
          <line x1="30" y1="130" x2="770" y2="130" stroke="#FFFFFF" strokeWidth="6" />
          <text x="50" y="122" fill="#94A3B8" fontSize="9" fontWeight="500">пр. Жибек Жолу</text>

          {/* Shabdan Baatyr / 7 April (North-South) */}
          <line x1="560" y1="40" x2="560" y2="390" stroke="#CBD5E1" strokeWidth="8" strokeLinecap="round" />
          <line x1="560" y1="40" x2="560" y2="390" stroke="#FFFFFF" strokeWidth="6" strokeLinecap="round" />
          <text x="568" y="65" fill="#64748B" fontSize="9" fontWeight="600">ул. 7 Апреля</text>

          {/* Auezov (East) */}
          <line x1="680" y1="60" x2="680" y2="370" stroke="#CBD5E1" strokeWidth="6" />
          <line x1="680" y1="60" x2="680" y2="370" stroke="#FFFFFF" strokeWidth="4" />
          <text x="686" y="80" fill="#94A3B8" fontSize="9">ул. Ауэзова</text>

          {/* Deng Xiaoping (West) */}
          <line x1="180" y1="60" x2="180" y2="370" stroke="#CBD5E1" strokeWidth="6" />
          <line x1="180" y1="60" x2="180" y2="370" stroke="#FFFFFF" strokeWidth="4" />
          <text x="110" y="80" fill="#94A3B8" fontSize="9">пр. Дэн Сяопина</text>

          {/* Abakanskaya */}
          <line x1="120" y1="50" x2="120" y2="280" stroke="#94A3B8" strokeWidth="5" strokeDasharray="6 3" />
          <text x="60" y="70" fill="#475569" fontSize="9" fontWeight="bold">ул. Абаканская</text>

          {/* District Labels */}
          <text x="440" y="270" fill="#94A3B8" fontSize="12" fontWeight="700">Восток-5</text>
          <text x="530" y="330" fill="#94A3B8" fontSize="12" fontWeight="700">Район ТЭЦ</text>
          <text x="630" y="170" fill="#94A3B8" fontSize="12" fontWeight="700">Аламедин-1</text>
          <text x="120" y="320" fill="#94A3B8" fontSize="12" fontWeight="700">Ак-Орго</text>

          {/* Solid Clean Blue Route Line (No Neon Glow!) */}
          <path
            d={pathData}
            fill="none"
            stroke="#93C5FD"
            strokeWidth="8"
            strokeLinecap="round"
            strokeLinejoin="round"
          />
          <path
            d={pathData}
            fill="none"
            stroke="#2563EB"
            strokeWidth="4"
            strokeLinecap="round"
            strokeLinejoin="round"
          />

          {/* Waypoint Stops Markers */}
          {stopPoints.map((s, idx) => {
            const isLoaded = s.status === 'loaded';
            const isCurrent = s.status === 'current';
            const isSelected = activeStopIndex === idx;

            return (
              <g
                key={s.order}
                onClick={() => setActiveStopIndex(idx)}
                className="cursor-pointer transition-transform"
              >
                {/* Pin Circle */}
                <circle
                  cx={s.svg.x}
                  cy={s.svg.y}
                  r={isSelected ? "11" : "9"}
                  fill={isLoaded ? "#10B981" : isCurrent ? "#2563EB" : "#F59E0B"}
                  stroke="#FFFFFF"
                  strokeWidth="2"
                />

                <text
                  x={s.svg.x}
                  y={s.svg.y + 3}
                  fill="#FFFFFF"
                  fontSize="9"
                  fontWeight="bold"
                  textAnchor="middle"
                >
                  {s.order}
                </text>

                {/* Clean White Label above Pin */}
                <rect
                  x={s.svg.x - 45}
                  y={s.svg.y - 25}
                  width="90"
                  height="16"
                  rx="4"
                  fill="#FFFFFF"
                  stroke="#E2E8F0"
                  strokeWidth="1"
                />
                <text
                  x={s.svg.x}
                  y={s.svg.y - 14}
                  fill="#1E293B"
                  fontSize="8.5"
                  fontWeight="600"
                  textAnchor="middle"
                >
                  {s.workshopName}
                </text>
              </g>
            );
          })}

          {/* Destination Hub (Wildberries Hub) */}
          <g transform={`translate(${hubCoords.x}, ${hubCoords.y})`}>
            <circle r="12" fill="#2563EB" stroke="#FFFFFF" strokeWidth="2.5" />
            <text y="3.5" fill="#FFFFFF" fontSize="9" fontWeight="bold" textAnchor="middle">
              {isWb ? 'WB' : 'Х'}
            </text>
            <rect
              x="-75"
              y="-30"
              width="150"
              height="18"
              rx="5"
              fill="#FFFFFF"
              stroke="#CBD5E1"
              strokeWidth="1"
            />
            <text x="0" y="-18" fill="#0F172A" fontSize="8.5" fontWeight="bold" textAnchor="middle">
              {isWb ? 'СЦ WB Абаканская, 121' : trip.destinationHub.split(',')[0]}
            </text>
          </g>

          {/* Clean Blue Minimalist Porter Truck Marker */}
          <g
            transform={`translate(${truckPos.x}, ${truckPos.y}) rotate(${truckPos.angle})`}
            className="transition-all duration-75"
          >
            <rect x="-12" y="-7" width="24" height="14" rx="3" fill="#0F172A" stroke="#FFFFFF" strokeWidth="1.5" />
            <rect x="4" y="-6" width="6" height="12" rx="1.5" fill="#2563EB" />
          </g>
        </svg>

        {/* Minimal Bottom Legend */}
        <div className="absolute bottom-3 left-3 bg-white/95 px-3 py-1.5 rounded-xl border border-slate-200 text-[11px] text-slate-600 flex flex-wrap items-center gap-2 sm:gap-3 max-w-[calc(100%-24px)] backdrop-blur-xs">
          <div className="flex items-center gap-1.5">
            <span className="w-2.5 h-2.5 rounded-full bg-emerald-500 shrink-0"></span>
            <span>Загружен</span>
          </div>
          <div className="flex items-center gap-1.5">
            <span className="w-2.5 h-2.5 rounded-full bg-blue-600 shrink-0"></span>
            <span>На точке</span>
          </div>
          <div className="flex items-center gap-1.5">
            <span className="w-2.5 h-2.5 rounded-full bg-amber-500 shrink-0"></span>
            <span>В очереди</span>
          </div>
          <div className="flex items-center gap-1.5">
            <span className="w-2.5 h-2.5 rounded-full bg-slate-900 shrink-0"></span>
            <span>Porter</span>
          </div>
        </div>
      </div>

      {/* LIFO Ordered Stops List */}
      <div className="space-y-2">
        <div className="flex items-center justify-between">
          <h4 className="text-xs font-semibold text-slate-500 uppercase tracking-wider flex items-center gap-1.5">
            <Navigation className="w-3.5 h-3.5 text-blue-600" />
            <span>Точки сбора груза (LIFO)</span>
          </h4>
          <span className="text-[11px] text-slate-400 font-medium">
            Точек: {trip.waypoints.length}
          </span>
        </div>

        {trip.waypoints.length === 0 && (
          <p className="text-xs text-slate-500">Броней пока нет. Найдите груз через подбор вверху страницы.</p>
        )}
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
          {trip.waypoints.map((stop, idx) => {
            const isLoaded = stop.status === 'loaded';
            const lifoLocation =
              stop.slotsBooked[0]?.startsWith('A')
                ? 'У кабины'
                : stop.slotsBooked[0]?.startsWith('C')
                  ? 'У дверей (LIFO)'
                  : 'Центр';

            return (
              <div
                key={stop.order}
                onClick={() => setActiveStopIndex(idx)}
                className={`p-3.5 rounded-2xl border transition-all cursor-pointer flex flex-col justify-between overflow-hidden ${activeStopIndex === idx
                  ? 'bg-blue-50/50 border-blue-500 shadow-xs ring-1 ring-blue-500/20'
                  : 'bg-white border-slate-200 hover:border-slate-300'
                  }`}
              >
                <div>
                  <div className="flex items-center justify-between gap-2 mb-1.5">
                    <div className="flex items-center gap-2 min-w-0">
                      <span className="w-5 h-5 rounded-full bg-slate-100 text-slate-700 font-bold text-[10px] flex items-center justify-center border border-slate-200 shrink-0">
                        {stop.order}
                      </span>
                      <span className="font-bold text-xs text-slate-900 truncate" title={stop.workshopName}>
                        {stop.workshopName}
                      </span>
                    </div>
                    <span className="text-[10px] text-slate-500 font-medium shrink-0 whitespace-nowrap bg-slate-100/80 px-2 py-0.5 rounded-md">
                      {lifoLocation}
                    </span>
                  </div>

                  <div className="text-[11px] text-slate-500 truncate mb-2.5" title={stop.address}>
                    {stop.address}
                  </div>
                </div>


                <div className="pt-2 border-t border-slate-100 flex items-center justify-between gap-2 text-[11px] min-h-[32px]">
                  <div className="min-w-0 shrink">
                    {isLoaded ? (
                      <span className="inline-flex items-center gap-1 text-[10px] font-medium text-emerald-600 truncate">
                        <CheckCircle2 className="w-3.5 h-3.5 shrink-0" />
                        <span className="truncate">Загружен</span>
                      </span>
                    ) : (
                      <span className="text-[10px] text-slate-400 truncate block">
                        Ожидает погрузки
                      </span>

                    )}


                  </div>


                  <div className="flex items-center gap-1.5 shrink-0">
                    {stop.checkInPhotoUrl && onPreviewPhoto && (
                      <button
                        onClick={(e) => {
                          e.stopPropagation();
                          onPreviewPhoto(stop.checkInPhotoUrl!);
                        }}
                        type="button"
                        className="p-1.5 rounded-lg bg-slate-100 hover:bg-slate-200 text-slate-600 text-[10px] transition-colors flex items-center justify-center shrink-0"
                        title="Фотоконтроль мешков"
                      >
                        <ImageIcon className="w-3.5 h-3.5" />
                      </button>
                    )}

                    {stop.wbPassAttached && onPreviewWbPass && (
                      <button
                        onClick={(e) => {
                          e.stopPropagation();
                          onPreviewWbPass(stop);
                        }}
                        type="button"
                        className="px-2.5 py-1 rounded-lg bg-slate-100 hover:bg-slate-200 text-slate-700 font-semibold text-[10px] transition-colors flex items-center gap-1 shrink-0 whitespace-nowrap"
                      >
                        <FileText className="w-3.5 h-3.5 text-blue-600 shrink-0" />
                        Талон WB
                      </button>
                    )}
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
};
