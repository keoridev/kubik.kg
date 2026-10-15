import React from 'react';
import { X, QrCode, Download, Building2 } from 'lucide-react';
import type { WaypointStop } from '../../types/jolcargo';

interface WbPassModalProps {
  stop: WaypointStop | null;
  truckPlate: string;
  driverName: string;
  onClose: () => void;
}

export const WbPassModal: React.FC<WbPassModalProps> = ({
  stop,
  truckPlate,
  driverName,
  onClose,
}) => {
  if (!stop) return null;

  return (
    <div className="fixed inset-0 z-50 bg-black/40 backdrop-blur-xs flex items-center justify-center p-4">
      <div 
        onClick={(e) => e.stopPropagation()}
        className="bg-white rounded-2xl max-w-md w-full overflow-hidden shadow-xl border border-slate-200 animate-in fade-in zoom-in-95 duration-150"
      >
        {/* Clean Light Header */}
        <div className="bg-white border-b border-slate-100 p-5 flex items-center justify-between">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-blue-50 text-blue-600 flex items-center justify-center font-bold">
              <Building2 className="w-5 h-5" />
            </div>
            <div>
              <div className="text-[10px] font-semibold uppercase tracking-wider text-slate-400">
                Электронный пропуск на въезд
              </div>
              <h3 className="text-base font-bold text-slate-900">
                СЦ Wildberries Бишкек
              </h3>
            </div>
          </div>

          <button
            onClick={onClose}
            className="w-7 h-7 rounded-lg text-slate-400 hover:text-slate-600 hover:bg-slate-100 flex items-center justify-center transition-colors"
          >
            <X className="w-4 h-4" />
          </button>
        </div>

        {/* Pass Body */}
        <div className="p-6 space-y-4">
          <div className="flex items-center justify-between p-3 bg-slate-50 rounded-xl border border-slate-200 text-xs">
            <div>
              <span className="text-[10px] font-medium text-slate-400 uppercase">Хаб назначения</span>
              <div className="font-semibold text-slate-800 mt-0.5">
                ул. Абаканская, 121 (Рампа 3)
              </div>
            </div>
            <span className="text-[10px] font-mono font-medium bg-white text-slate-700 border border-slate-200 px-2 py-0.5 rounded">
              GATE-PASS-WB
            </span>
          </div>

          {/* Barcode & QR Box */}
          <div className="p-4 bg-slate-50 rounded-xl border border-slate-200 text-center space-y-2">
            <div className="w-28 h-28 mx-auto bg-white p-2 rounded-lg border border-slate-200 shadow-xs flex items-center justify-center">
              <QrCode className="w-24 h-24 text-slate-900" />
            </div>
            <div className="font-mono text-xs font-semibold text-slate-800 tracking-wider">
              WB-KG-88192-BATCH402
            </div>
            <div className="text-[11px] text-slate-400">
              Предъявить охране на КПП СЦ Wildberries для въезда
            </div>
          </div>

          {/* Details Table */}
          <div className="space-y-2 text-xs divide-y divide-slate-100">
            <div className="flex items-center justify-between pt-1">
              <span className="text-slate-500">Грузоотправитель (Цех):</span>
              <span className="font-semibold text-slate-900">{stop.workshopName}</span>
            </div>
            <div className="flex items-center justify-between pt-2">
              <span className="text-slate-500">Автомобиль & Госномер:</span>
              <span className="font-mono font-medium text-slate-900">Hyundai Porter • {truckPlate}</span>
            </div>
            <div className="flex items-center justify-between pt-2">
              <span className="text-slate-500">Водитель:</span>
              <span className="font-medium text-slate-800">{driverName}</span>
            </div>
            <div className="flex items-center justify-between pt-2">
              <span className="text-slate-500">Содержимое:</span>
              <span className="font-medium text-slate-800">{stop.cargoDescription}</span>
            </div>
          </div>

          {/* Action buttons */}
          <div className="pt-2 flex items-center gap-2">
            <button
              onClick={() => {
                alert('Пропуск отправлен в WhatsApp водителю ' + driverName);
                onClose();
              }}
              className="flex-1 py-2 bg-blue-600 hover:bg-blue-700 text-white font-semibold text-xs rounded-xl shadow-xs transition-colors flex items-center justify-center gap-1.5"
            >
              <Download className="w-3.5 h-3.5" />
              <span>Отправить водителю (WhatsApp)</span>
            </button>
            <button
              onClick={onClose}
              className="px-4 py-2 bg-slate-100 hover:bg-slate-200 text-slate-700 font-medium text-xs rounded-xl transition-colors"
            >
              Закрыть
            </button>
          </div>
        </div>
      </div>
    </div>
  );
};
