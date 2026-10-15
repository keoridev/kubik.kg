import React from 'react';
import type { 
  CargoSlot, 
  UnitType 
} from '../../types/jolcargo';
import { 
  X, 
  Package, 
  Box, 
  Scroll, 
  CheckCircle2, 
  Clock, 
  QrCode, 
  Camera, 
  Lock,
} from 'lucide-react';

interface SlotDetailModalProps {
  slot: CargoSlot | null;
  tripId: string;
  driverName: string;
  onClose: () => void;
  onQuickBook?: (slot: CargoSlot) => void;
}

export const SlotDetailModal: React.FC<SlotDetailModalProps> = ({
  slot,
  tripId,
  driverName,
  onClose,
  onQuickBook,
}) => {
  if (!slot) return null;

  const isOccupied = slot.status === 'occupied';
  const isReserved = slot.status === 'reserved';
  const isAvailable = slot.status === 'available';

  const renderUnitIcon = (type?: UnitType) => {
    switch (type) {
      case 'boxes':
        return <Box className="w-5 h-5 text-blue-600" />;
      case 'rolls':
        return <Scroll className="w-5 h-5 text-purple-600" />;
      case 'bags':
      default:
        return <Package className="w-5 h-5 text-amber-600" />;
    }
  };

  const getUnitTypeName = (type?: UnitType) => {
    switch (type) {
      case 'boxes':
        return 'Коробки стандарта Wildberries 60×40×40 см';
      case 'rolls':
        return 'Рулоны трикотажа / ткани';
      case 'bags':
      default:
        return 'Стандартные логистические баулы / мешки';
    }
  };

  return (
    <div className="fixed inset-0 z-50 bg-black/60 backdrop-blur-xs flex items-center justify-center p-4">
      <div 
        onClick={(e) => e.stopPropagation()} 
        className="bg-white rounded-3xl max-w-lg w-full overflow-hidden shadow-2xl border border-slate-200 animate-in fade-in zoom-in-95 duration-150"
      >
        {/* Header with Slot Identity */}
        <div className={`p-5 flex items-center justify-between ${
          isOccupied
            ? 'bg-emerald-600 text-white'
            : isReserved
            ? 'bg-amber-500 text-white'
            : 'bg-slate-900 text-white'
        }`}>
          <div className="flex items-center gap-3">
            <span className="font-mono text-2xl font-black px-3 py-1 bg-white/20 rounded-xl">
              {slot.slotCode}
            </span>
            <div>
              <div className="text-xs font-semibold uppercase tracking-wider text-white/80">
                Ячейка кузова Porter II • Рейс {tripId}
              </div>
              <h3 className="text-lg font-extrabold text-white">
                {slot.positionLabel}
              </h3>
            </div>
          </div>

          <button
            onClick={onClose}
            className="w-8 h-8 rounded-full bg-white/20 hover:bg-white/30 flex items-center justify-center text-white transition-colors"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        {/* Modal Body */}
        <div className="p-6 space-y-5">
          {/* Status & Price Row */}
          <div className="flex items-center justify-between p-4 bg-slate-50 rounded-2xl border border-slate-200/80">
            <div>
              <span className="text-xs text-slate-400 uppercase font-semibold">Базовый тариф</span>
              <div className="text-2xl font-black text-slate-900">
                {slot.basePriceSom} <span className="text-sm font-bold text-slate-400">сом</span>
              </div>
            </div>

            <div className="text-right">
              <span className="text-xs text-slate-400 uppercase font-semibold">Текущий статус</span>
              <div>
                {isOccupied && (
                  <span className="inline-flex items-center gap-1 text-xs font-bold px-2.5 py-1 rounded-full bg-emerald-100 text-emerald-800">
                    <CheckCircle2 className="w-3.5 h-3.5" />
                    Загружено и оплачено
                  </span>
                )}
                {isReserved && (
                  <span className="inline-flex items-center gap-1 text-xs font-bold px-2.5 py-1 rounded-full bg-amber-100 text-amber-800">
                    <Clock className="w-3.5 h-3.5" />
                    Забронировано (Escrow)
                  </span>
                )}
                {isAvailable && (
                  <span className="inline-flex items-center gap-1 text-xs font-bold px-2.5 py-1 rounded-full bg-blue-100 text-blue-800">
                    Свободная ячейка
                  </span>
                )}
              </div>
            </div>
          </div>

          {/* If occupied or reserved: workshop details */}
          {!isAvailable ? (
            <div className="space-y-4">
              {/* Workshop info */}
              <div className="p-4 rounded-2xl border border-slate-200 bg-white shadow-xs">
                <span className="text-xs text-slate-400 uppercase font-semibold">Заказчик / Швейный цех</span>
                <div className="text-base font-bold text-slate-900 mt-0.5">
                  {slot.occupiedByWorkshop}
                </div>

                <div className="mt-3 flex items-center gap-3 text-xs text-slate-600">
                  <div className="flex items-center gap-1.5 bg-slate-100 px-2.5 py-1 rounded-lg">
                    {renderUnitIcon(slot.unitType)}
                    <span className="font-semibold text-slate-800">{slot.unitsCount} единиц</span>
                  </div>
                  <span className="text-slate-500">{getUnitTypeName(slot.unitType)}</span>
                </div>
              </div>

              {/* Photo preview if available */}
              {slot.photoUrl && (
                <div className="space-y-1.5">
                  <div className="text-xs font-bold text-slate-700 flex items-center gap-1.5">
                    <Camera className="w-4 h-4 text-blue-600" />
                    <span>Фотоконтроль при погрузке в кузов</span>
                  </div>
                  <div className="rounded-2xl overflow-hidden border border-slate-200 h-44 bg-slate-100">
                    <img 
                      src={slot.photoUrl} 
                      alt="Фото ячейки кузова" 
                      className="w-full h-full object-cover"
                    />
                  </div>
                </div>
              )}

              {/* QR Verification Status */}
              <div className="p-3.5 bg-emerald-50 rounded-2xl border border-emerald-200 flex items-center justify-between text-xs">
                <div className="flex items-center gap-2">
                  <QrCode className="w-5 h-5 text-emerald-600" />
                  <div>
                    <div className="font-bold text-emerald-950">
                      {slot.qrVerified ? 'QR-код талона успешно верифицирован' : 'Ожидает сканирования водителем'}
                    </div>
                    <div className="text-[11px] text-emerald-700">
                      Водитель {driverName} сверяет цифровой штрихкод цеха
                    </div>
                  </div>
                </div>

                {slot.qrVerified && (
                  <span className="px-2 py-0.5 bg-emerald-600 text-white font-bold rounded-lg text-[10px]">
                    VERIFIED
                  </span>
                )}
              </div>
            </div>
          ) : (
            <div className="p-5 text-center space-y-3 bg-slate-50 rounded-2xl border border-slate-200">
              <p className="text-xs text-slate-500 leading-relaxed">
                Данная ячейка свободна. Швейный цех может забронировать её через мобильное приложение JolCargo или диспетчер может назначить заказ вручную.
              </p>
              {onQuickBook && (
                <button
                  onClick={() => onQuickBook(slot)}
                  className="w-full py-2.5 px-4 bg-blue-600 hover:bg-blue-700 text-white font-bold rounded-xl text-xs shadow-md shadow-blue-500/25 transition-all"
                >
                  ⚡ Быстрое назначение цеха на слот {slot.slotCode}
                </button>
              )}
            </div>
          )}

          {/* Go Lock Footer */}
          <div className="pt-3 border-t border-slate-100 flex items-center justify-between text-[11px] text-slate-400">
            <span className="flex items-center gap-1 font-mono">
              <Lock className="w-3 h-3 text-blue-600" />
              Slot-ID: {slot.id}
            </span>
            <span className="text-slate-500">PostgreSQL row-level lock OK</span>
          </div>
        </div>
      </div>
    </div>
  );
};
