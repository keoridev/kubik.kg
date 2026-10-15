import React from 'react';
import { Radio, Database, Lock, Server } from 'lucide-react';

export const ApiDocsView: React.FC = () => {
  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-extrabold text-slate-900 flex items-center gap-2">
            <Radio className="w-6 h-6 text-purple-600" />
            <span>Go 1.23+ High-Concurrency Backend Architecture</span>
          </h2>
          <p className="text-sm text-slate-500 mt-1">
            Спецификация REST API Gin, WebSocket комнат и PostGIS слоя для г. Бишкек
          </p>
        </div>

        <div className="flex items-center gap-2">
          <span className="px-3 py-1 bg-purple-50 text-purple-700 text-xs font-bold rounded-xl border border-purple-200">
            Go 1.23 • Gin • pgx/v5
          </span>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Endpoints */}
        <div className="bg-white rounded-2xl border border-slate-200/80 p-5 shadow-soft space-y-4">
          <h3 className="font-bold text-slate-900 text-sm uppercase tracking-wider flex items-center gap-2">
            <Server className="w-4 h-4 text-blue-600" />
            <span>REST API Эндпоинты (v1)</span>
          </h3>

          <div className="space-y-3 font-mono text-xs">
            <div className="p-3 bg-slate-50 rounded-xl border border-slate-200">
              <div className="flex items-center gap-2 text-slate-800 font-bold">
                <span className="px-1.5 py-0.5 rounded bg-emerald-100 text-emerald-800 text-[10px]">GET</span>
                <span>/api/v1/trips/active</span>
              </div>
              <p className="text-[11px] font-sans text-slate-500 mt-1">
                Возвращает список всех активных сборных рейсов по коридорам с состоянием 6 ячеек кузова Porter II.
              </p>
            </div>

            <div className="p-3 bg-slate-50 rounded-xl border border-slate-200">
              <div className="flex items-center gap-2 text-slate-800 font-bold">
                <span className="px-1.5 py-0.5 rounded bg-blue-100 text-blue-800 text-[10px]">POST</span>
                <span>/api/v1/bookings</span>
              </div>
              <p className="text-[11px] font-sans text-slate-500 mt-1">
                Атомарная транзакция бронирования ячеек кузова швейным цехом. Пессимистическая блокировка `FOR UPDATE` исключает Double-Booking.
              </p>
            </div>

            <div className="p-3 bg-slate-50 rounded-xl border border-slate-200">
              <div className="flex items-center gap-2 text-slate-800 font-bold">
                <span className="px-1.5 py-0.5 rounded bg-blue-100 text-blue-800 text-[10px]">POST</span>
                <span>/api/v1/driver/scan</span>
              </div>
              <p className="text-[11px] font-sans text-slate-500 mt-1">
                Сверка 4-значного ПИН-кода водителя и QR-кода цеха. Размораживает Escrow-выплату на баланс водителя.
              </p>
            </div>

            <div className="p-3 bg-slate-50 rounded-xl border border-slate-200">
              <div className="flex items-center gap-2 text-slate-800 font-bold">
                <span className="px-1.5 py-0.5 rounded bg-purple-100 text-purple-800 text-[10px]">WS</span>
                <span>/api/v1/ws?trip_id=BATCH-402</span>
              </div>
              <p className="text-[11px] font-sans text-slate-500 mt-1">
                Двунаправленный канал передачи событий изменения статуса слотов (`SLOT_RESERVED`, `QR_VERIFIED`).
              </p>
            </div>
          </div>
        </div>

        {/* Double Booking & PostGIS details */}
        <div className="bg-white rounded-2xl border border-slate-200/80 p-5 shadow-soft space-y-4">
          <h3 className="font-bold text-slate-900 text-sm uppercase tracking-wider flex items-center gap-2">
            <Lock className="w-4 h-4 text-emerald-600" />
            <span>Пессимистическая защита & PostGIS</span>
          </h3>

          <div className="space-y-3 text-xs text-slate-700">
            <div className="p-3 bg-slate-900 text-emerald-400 rounded-xl font-mono text-[11px] leading-relaxed overflow-x-auto">
              <div className="text-slate-400">// SQL пессимистической блокировки слотов:</div>
              <div>SELECT id, trip_id, slot_code, status</div>
              <div>FROM cargo_slots</div>
              <div>WHERE trip_id = $1 AND slot_code = ANY($2)</div>
              <div className="text-amber-300 font-bold">FOR UPDATE;</div>
            </div>

            <p className="leading-relaxed text-slate-600">
              При попытке бронирования сервис мгновенно захватывает блокировку на уровне строк PostgreSQL. Если слот уже имеет статус <code className="text-amber-600 font-mono">reserved</code> или <code className="text-emerald-600 font-mono">occupied</code>, сервис возвращает <code className="text-rose-600 font-mono">409 Conflict: SLOT_ALREADY_BOOKED</code>.
            </p>

            <div className="pt-3 border-t border-slate-100 space-y-2">
              <div className="font-bold text-slate-900 flex items-center gap-1.5">
                <Database className="w-4 h-4 text-blue-600" />
                <span>Геометрия PostGIS 16 (г. Бишкек)</span>
              </div>
              <p className="text-slate-500">
                Используется spatial индекс <code className="font-mono text-slate-800">ST_DWithin</code> и полигоны швейных кластеров (ТЭЦ, Восток-5, Аламедин-1) для расчета оптимальной последовательности сбора LIFO.
              </p>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};
