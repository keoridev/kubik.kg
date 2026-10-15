import React from 'react';
import { 
  Package, 
  Box, 
  Scroll, 
  CheckCircle2, 
  Clock, 
  PlusCircle, 
  Lock,
  Maximize2
} from 'lucide-react';
import type { CargoSlot, SlotCode, UnitType } from '../../types/jolcargo';

interface CargoBayVisualizerProps {
  slots: CargoSlot[];
  tripId: string;
  driverName: string;
  truckPlate: string;
  onSlotClick: (slot: CargoSlot) => void;
  selectedSlotCode?: SlotCode | null;
}

export const CargoBayVisualizer: React.FC<CargoBayVisualizerProps> = ({
  slots,
  tripId,
  driverName,
  truckPlate,
  onSlotClick,
  selectedSlotCode,
}) => {
  // Sort slots: A1, A2, B1, B2, C1, C2
  const slotMap = new Map<SlotCode, CargoSlot>();
  slots.forEach((s) => slotMap.set(s.slotCode, s));

  const rows: { rowLabel: string; subtitle: string; codes: [SlotCode, SlotCode]; isLifo?: boolean }[] = [
    { rowLabel: 'Ряд А: Вглубь у кабины', subtitle: 'Погрузка первыми, дальний ряд', codes: ['A1', 'A2'] },
    { rowLabel: 'Ряд B: Центр кузова', subtitle: 'Оптимальная развесовка', codes: ['B1', 'B2'] },
    { rowLabel: 'Ряд C: У дверей (LIFO)', subtitle: 'Быстрая экспресс-выгрузка на СЦ WB', codes: ['C1', 'C2'], isLifo: true },
  ];

  const renderUnitIcon = (type?: UnitType) => {
    switch (type) {
      case 'boxes':
        return <Box className="w-3.5 h-3.5 text-blue-600" />;
      case 'rolls':
        return <Scroll className="w-3.5 h-3.5 text-purple-600" />;
      case 'bags':
      default:
        return <Package className="w-3.5 h-3.5 text-amber-600" />;
    }
  };

  const getUnitLabel = (type?: UnitType, count?: number) => {
    if (!type || !count) return '';
    switch (type) {
      case 'boxes':
        return `${count} кор. WB`;
      case 'rolls':
        return `${count} рул.`;
      case 'bags':
      default:
        return `${count} баула`;
    }
  };

  return (
    <div className="bg-white rounded-2xl border border-slate-200/80 shadow-soft p-5">
      {/* Visualizer Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 pb-4 mb-4 border-b border-slate-100">
        <div>
          <div className="flex items-center gap-2">
            <h3 className="font-extrabold text-slate-900 text-base">
              Кузов Hyundai Porter II — Рейс {tripId}
            </h3>
            <span className="text-[11px] font-mono px-2 py-0.5 bg-blue-100 text-blue-800 rounded font-bold">
              {truckPlate}
            </span>
          </div>
          <p className="text-xs text-slate-600 mt-0.5">
            Стандартизированные отсеки кузова • Принцип LIFO • Водитель: {driverName}
          </p>
        </div>

        {/* Legend */}
        <div className="flex items-center gap-3 text-xs">
          <div className="flex items-center gap-1.5">
            <span className="w-3 h-3 rounded-md bg-emerald-500"></span>
            <span className="text-slate-600 font-medium">Загружено (Оплачено)</span>
          </div>
          <div className="flex items-center gap-1.5">
            <span className="w-3 h-3 rounded-md bg-amber-400"></span>
            <span className="text-slate-600 font-medium">Бронь (Escrow)</span>
          </div>
          <div className="flex items-center gap-1.5">
            <span className="w-3 h-3 rounded-md bg-slate-100 border border-slate-300"></span>
            <span className="text-slate-600 font-medium">Свободно</span>
          </div>
        </div>
      </div>

      {/* Truck Representation Container */}
      <div className="max-w-xl mx-auto bg-slate-50 rounded-2xl p-4 border border-slate-200">
        {/* Hyundai Porter Cabin (Front) */}
        <div className="relative bg-gradient-to-b from-slate-800 to-slate-700 text-white rounded-t-2xl py-3 px-4 shadow-sm mb-3">
          <div className="flex items-center justify-between text-xs">
            <div className="flex items-center gap-2">
              <span className="w-2 h-2 rounded-full bg-emerald-400 animate-pulse"></span>
              <span className="font-bold tracking-wide uppercase text-[11px] text-slate-200">
                Кабина водителя Hyundai Porter II
              </span>
            </div>
            <span className="text-[10px] bg-slate-900/60 text-slate-300 px-2 py-0.5 rounded font-mono">
              Передняя ось
            </span>
          </div>
          {/* Windshield visual reflection */}
          <div className="mt-2 h-1.5 w-3/4 mx-auto bg-blue-400/30 rounded-full blur-[1px]"></div>
        </div>

        {/* Cargo Compartment Grid */}
        <div className="space-y-3">
          {rows.map((row) => (
            <div key={row.rowLabel} className="space-y-1">
              <div className="flex items-center justify-between px-1">
                <span className="text-[11px] font-bold text-slate-600 uppercase tracking-wider">
                  {row.rowLabel}
                </span>
                <span className="text-[10px] text-slate-600 font-medium">{row.subtitle}</span>
              </div>

              <div className="grid grid-cols-2 gap-3">
                {row.codes.map((code) => {
                  const slot = slotMap.get(code);
                  if (!slot) return null;

                  const isSelected = selectedSlotCode === code;
                  const isOccupied = slot.status === 'occupied';
                  const isReserved = slot.status === 'reserved';
                  const isAvailable = slot.status === 'available';

                  return (
                    <div
                      key={code}
                      onClick={() => onSlotClick(slot)}
                      className={`relative cursor-pointer rounded-xl p-3.5 transition-all duration-200 border-2 select-none group ${
                        isSelected
                          ? 'ring-4 ring-blue-500/30 shadow-lg scale-[1.01]'
                          : ''
                      } ${
                        isOccupied
                          ? 'bg-emerald-50/80 border-emerald-400 text-emerald-950 hover:bg-emerald-100/80 shadow-sm'
                          : isReserved
                          ? 'bg-amber-50/90 border-amber-400 text-amber-950 hover:bg-amber-100/90 shadow-sm'
                          : 'bg-white border-dashed border-slate-300 text-slate-600 hover:border-blue-400 hover:bg-blue-50/40 shadow-xs'
                      }`}
                    >
                      {/* Top Bar inside Slot: Code + Price */}
                      <div className="flex items-center justify-between mb-2">
                        <div className="flex items-center gap-1.5">
                          <span
                            className={`font-mono font-black text-sm px-2 py-0.5 rounded-md ${
                              isOccupied
                                ? 'bg-emerald-600 text-white'
                                : isReserved
                                ? 'bg-amber-500 text-white'
                                : 'bg-slate-200 text-slate-700'
                            }`}
                          >
                            {slot.slotCode}
                          </span>

                          {row.isLifo && (
                            <span className="text-[9px] font-black uppercase px-1.5 py-0.5 rounded bg-blue-100 text-blue-700">
                              LIFO
                            </span>
                          )}
                        </div>

                        <div className="text-right">
                          <span className="font-extrabold text-xs text-slate-800">
                            {slot.basePriceSom} сом
                          </span>
                        </div>
                      </div>

                      {/* Slot Content Body */}
                      {isAvailable ? (
                        <div className="py-2.5 flex flex-col items-center justify-center text-center">
                          <div className="flex items-center gap-1 text-slate-400 group-hover:text-blue-600 transition-colors">
                            <PlusCircle className="w-4 h-4" />
                            <span className="text-xs font-semibold">Свободно</span>
                          </div>
                          <span className="text-[10px] text-slate-400 mt-0.5">
                            Готово к бронированию цехом
                          </span>
                        </div>
                      ) : (
                        <div className="space-y-1.5">
                          {/* Workshop Name */}
                          <div className="font-bold text-xs truncate" title={slot.occupiedByWorkshop}>
                            {slot.occupiedByWorkshop}
                          </div>

                          {/* Packaging info & QR Verification */}
                          <div className="flex items-center justify-between gap-1 pt-1 border-t border-slate-200/50">
                            <div className="flex items-center gap-1 bg-white/80 px-2 py-0.5 rounded text-[11px] font-medium text-slate-700">
                              {renderUnitIcon(slot.unitType)}
                              <span>{getUnitLabel(slot.unitType, slot.unitsCount)}</span>
                            </div>

                            {slot.qrVerified ? (
                              <span 
                                title="QR-код талона проверен водителем при погрузке"
                                className="flex items-center gap-0.5 text-[10px] font-bold text-emerald-700 bg-emerald-100 px-1.5 py-0.5 rounded"
                              >
                                <CheckCircle2 className="w-3 h-3" />
                                QR OK
                              </span>
                            ) : (
                              <span 
                                title="Ожидается сканирование QR-кода водителем"
                                className="flex items-center gap-0.5 text-[10px] font-bold text-amber-700 bg-amber-100 px-1.5 py-0.5 rounded"
                              >
                                <Clock className="w-3 h-3" />
                                Ожидает
                              </span>
                            )}
                          </div>
                        </div>
                      )}

                      {/* Click hint */}
                      <div className="absolute right-2 bottom-1.5 opacity-0 group-hover:opacity-100 transition-opacity">
                        <Maximize2 className="w-3 h-3 text-slate-400" />
                      </div>
                    </div>
                  );
                })}
              </div>
            </div>
          ))}
        </div>

        {/* Hyundai Porter Rear Doors (LIFO Exit) */}
        <div className="relative mt-3 bg-gradient-to-r from-slate-200 via-slate-300 to-slate-200 border-2 border-slate-400/80 rounded-b-2xl py-2.5 px-4 text-center">
          <div className="flex items-center justify-center gap-2 text-xs font-bold text-slate-700">
            <span>🚪 Распашные задние двери кузова</span>
            <span className="text-[10px] bg-blue-600 text-white px-2 py-0.5 rounded-full font-semibold">
              LIFO: Разгрузка на WB за 7 мин
            </span>
          </div>
        </div>
      </div>

      {/* Safety Notice: Go Concurrency Locking */}
      <div className="mt-4 p-3 bg-blue-50/60 rounded-xl border border-blue-200/60 flex items-start gap-2.5 text-xs text-blue-900">
        <Lock className="w-4 h-4 text-blue-600 shrink-0 mt-0.5" />
        <div className="leading-relaxed">
          <span className="font-bold">Пессимистическая защита от Double-Booking:</span> При попытке одновременного выбора ячейки бэкенд блокирует запись в PostgreSQL через <code className="px-1 py-0.2 bg-white rounded font-mono text-[11px] text-blue-700 border border-blue-200">SELECT FOR UPDATE</code>. Риск накладки двух цехов на один слот = 0%.
        </div>
      </div>
    </div>
  );
};
