import React, { useState } from 'react';
import { 
  Building2, 
  Truck, 
  Clock, 
  FileSpreadsheet, 
  Sparkles, 
  CheckCircle2, 
  Bot, 
  X,
  Send,
  ClipboardList
} from 'lucide-react';
import type { WarehouseArrivalPorter, ParsedWhatsAppOrder } from '../../types/jolcargo';

interface FulfillmentWarehouseViewProps {
  arrivals: WarehouseArrivalPorter[];
  onOrderCreated?: (newTripTitle: string) => void;
}

export const FulfillmentWarehouseView: React.FC<FulfillmentWarehouseViewProps> = ({
  arrivals,
  onOrderCreated,
}) => {
  const [isAiModalOpen, setIsAiModalOpen] = useState<boolean>(false);
  const [isDownloading, setIsDownloading] = useState<boolean>(false);
  const [downloadSuccessToast, setDownloadSuccessToast] = useState<string | null>(null);

  // WhatsApp text state
  const defaultWhatsAppText = `1. Цех Айпери, Восток-5, ул. Мамбетова 24, 3 баула WB, тел: +996 550 123 456
2. StyleKG, Район ТЭЦ, ул. Чолпон-Атинская 18, 6 коробок 60х40, тел: +996 702 334 556
3. Швейный цех Бермет, Аламедин-1, ул. Ауэзова 1/5, 4 баула, тел: +996 770 998 877
4. Bishkek Textile Mod, ул. Салиева 142, 8 рулонов ткани, тел: +996 777 665 443`;

  const [rawText, setRawText] = useState<string>(defaultWhatsAppText);
  const [isParsing, setIsParsing] = useState<boolean>(false);
  const [parsedOrders, setParsedOrders] = useState<ParsedWhatsAppOrder[] | null>(null);

  const handleDownloadManifest = () => {
    setIsDownloading(true);
    setTimeout(() => {
      setIsDownloading(false);
      setDownloadSuccessToast('Единый сводный реестр накладных (PDF/Excel) успешно сформирован');
      setTimeout(() => setDownloadSuccessToast(null), 3500);
    }, 900);
  };

  const handleParseWhatsApp = () => {
    setIsParsing(true);
    setTimeout(() => {
      setIsParsing(false);
      setParsedOrders([
        {
          id: 'po-1',
          workshopName: 'Цех Айпери',
          district: 'Восток-5',
          address: 'ул. Мамбетова 24',
          phone: '+996 550 123 456',
          cargo: '3 баула женских платьев WB',
          unitsCount: 3,
          unitType: 'bags',
          suggestedSlot: 'A1',
        },
        {
          id: 'po-2',
          workshopName: 'StyleKG',
          district: 'Район ТЭЦ',
          address: 'ул. Чолпон-Атинская 18',
          phone: '+996 702 334 556',
          cargo: '6 коробок оверсайз WB',
          unitsCount: 6,
          unitType: 'boxes',
          suggestedSlot: 'A2',
        },
        {
          id: 'po-3',
          workshopName: 'Швейный цех Бермет',
          district: 'Аламедин-1',
          address: 'ул. Ауэзова 1/5',
          phone: '+996 770 998 877',
          cargo: '4 баула детской одежды',
          unitsCount: 4,
          unitType: 'bags',
          suggestedSlot: 'B1',
        },
        {
          id: 'po-4',
          workshopName: 'Bishkek Textile Mod',
          district: 'Район ТЭЦ',
          address: 'ул. Салиева 142',
          phone: '+996 777 665 443',
          cargo: '8 рулонов ткани на фурнитуру',
          unitsCount: 8,
          unitType: 'rolls',
          suggestedSlot: 'C1',
        },
      ]);
    }, 700);
  };

  const handleConfirmAiTrip = () => {
    if (onOrderCreated) {
      onOrderCreated('Сборный рейс Восток-5 ➔ ТЭЦ ➔ Фулфилмент');
    }
    setIsAiModalOpen(false);
    setParsedOrders(null);
  };

  const renderStatusBadge = (status: WarehouseArrivalPorter['status']) => {
    switch (status) {
      case 'on_the_way':
        return (
          <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-semibold text-blue-700 bg-blue-50 border border-blue-200">
            <span className="w-1.5 h-1.5 rounded-full bg-blue-600 animate-pulse"></span>
            В пути к рампе
          </span>
        );
      case 'at_checkpoint':
        return (
          <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-semibold text-slate-700 bg-slate-100 border border-slate-200">
            <Clock className="w-3.5 h-3.5 text-slate-500" />
            На КПП СЦ WB
          </span>
        );
      case 'unloading_lifo':
        return (
          <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-semibold text-amber-800 bg-amber-50 border border-amber-200">
            <Truck className="w-3.5 h-3.5 text-amber-600" />
            Разгрузка LIFO
          </span>
        );
      case 'completed':
      default:
        return (
          <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-semibold text-emerald-800 bg-emerald-50 border border-emerald-200">
            <CheckCircle2 className="w-3.5 h-3.5 text-emerald-600" />
            Принят на склад
          </span>
        );
    }
  };

  return (
    <div className="space-y-6">
      {/* Clean White Top Header */}
      <div className="bg-white rounded-2xl border border-slate-200 p-6 shadow-xs flex flex-col lg:flex-row lg:items-center justify-between gap-4">
        <div className="flex items-center gap-3.5">
          <div className="w-10 h-10 rounded-xl bg-blue-50 text-blue-600 flex items-center justify-center font-bold">
            <Building2 className="w-5 h-5" />
          </div>
          <div>
            <div className="flex items-center gap-2">
              <h2 className="text-lg font-bold text-slate-900 tracking-tight">
                Кабинет Фулфилмента & Рампа СЦ Wildberries
              </h2>
              <span className="text-[11px] font-medium px-2.5 py-0.5 rounded-full bg-slate-100 text-slate-600 border border-slate-200">
                ул. Абаканская, 121
              </span>
            </div>
            <p className="text-xs text-slate-500 mt-0.5">
              Электронное табло прибытия сборных Портеров, разгрузочные рампы и единый прием накладных
            </p>
          </div>
        </div>

        {/* Calm Blue / Slate Action Buttons */}
        <div className="flex flex-wrap items-center gap-2.5">
          <button
            onClick={handleDownloadManifest}
            disabled={isDownloading}
            className="px-4 py-2 bg-white hover:bg-slate-50 text-slate-700 font-semibold text-xs rounded-xl border border-slate-200 shadow-xs flex items-center gap-2 transition-colors"
          >
            {isDownloading ? (
              <>
                <span className="w-3.5 h-3.5 border-2 border-slate-600 border-t-transparent rounded-full animate-spin"></span>
                <span>Формирование...</span>
              </>
            ) : (
              <>
                <FileSpreadsheet className="w-4 h-4 text-slate-500" />
                <span>Скачать сводный реестр (Excel)</span>
              </>
            )}
          </button>

          <button
            onClick={() => setIsAiModalOpen(true)}
            className="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white font-semibold text-xs rounded-xl shadow-xs transition-colors flex items-center gap-2"
          >
            <ClipboardList className="w-4 h-4" />
            <span>Заказать сборный рейс для списка цехов</span>
          </button>
        </div>
      </div>

      {/* Download Success Toast */}
      {downloadSuccessToast && (
        <div className="p-3.5 bg-emerald-50 text-emerald-800 border border-emerald-200 text-xs font-medium rounded-xl flex items-center justify-between">
          <div className="flex items-center gap-2">
            <CheckCircle2 className="w-4 h-4 text-emerald-600" />
            <span>{downloadSuccessToast}</span>
          </div>
          <button onClick={() => setDownloadSuccessToast(null)} className="text-emerald-600 hover:text-emerald-800">✕</button>
        </div>
      )}

      {/* Clean White Table (Replaced Black Cyberpunk Board) */}
      <div className="bg-white rounded-2xl border border-slate-200 shadow-xs overflow-hidden">
        {/* Table Header Bar */}
        <div className="p-4 bg-white border-b border-slate-100 flex items-center justify-between">
          <div className="flex items-center gap-2">
            <span className="w-2 h-2 rounded-full bg-emerald-500"></span>
            <span className="text-xs font-bold text-slate-800">
              Табло прибытия машин на рампу склада (Live Arrivals)
            </span>
          </div>
          <div className="text-[11px] text-slate-400">
            СЦ WB Бишкек • Обновление каждые 15 сек
          </div>
        </div>

        {/* Board Table */}
        <div className="overflow-x-auto">
          <table className="w-full text-left text-xs">
            <thead className="bg-slate-50/80 border-b border-slate-200 text-slate-400 uppercase text-[10px] tracking-wider font-semibold">
              <tr>
                <th className="py-3 px-4">Рейс / Манифест</th>
                <th className="py-3 px-4">Hyundai Porter II</th>
                <th className="py-3 px-4">Водитель</th>
                <th className="py-3 px-4">ETA к воротам</th>
                <th className="py-3 px-4">Рампа</th>
                <th className="py-3 px-4">Содержимое кузова</th>
                <th className="py-3 px-4">Статус</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100 text-slate-700">
              {arrivals.map((arr) => (
                <tr key={arr.id} className="hover:bg-slate-50/70 transition-colors">
                  {/* Trip / Manifest */}
                  <td className="py-3.5 px-4">
                    <div className="text-slate-900 font-bold font-mono">{arr.tripId}</div>
                    <div className="text-[10px] text-slate-400">{arr.manifestId}</div>
                  </td>

                  {/* Truck Plate */}
                  <td className="py-3.5 px-4">
                    <span className="px-2 py-0.5 rounded bg-slate-100 text-slate-800 font-mono font-semibold text-xs border border-slate-200">
                      🇰🇬 {arr.truckPlate}
                    </span>
                  </td>

                  {/* Driver */}
                  <td className="py-3.5 px-4">
                    <div className="font-semibold text-slate-900">{arr.driverName}</div>
                    <div className="text-[10px] text-slate-400 font-mono">{arr.driverPhone}</div>
                  </td>

                  {/* ETA */}
                  <td className="py-3.5 px-4">
                    {arr.etaMinutes > 0 ? (
                      <span className="text-slate-700 font-medium">
                        через {arr.etaMinutes} мин
                      </span>
                    ) : (
                      <span className="text-blue-600 font-bold">
                        На рампе
                      </span>
                    )}
                  </td>

                  {/* Ramp */}
                  <td className="py-3.5 px-4">
                    <span className="px-2.5 py-1 rounded-lg bg-slate-100 text-slate-700 font-semibold text-xs border border-slate-200">
                      {arr.rampNumber}
                    </span>
                  </td>

                  {/* Cargo breakdown */}
                  <td className="py-3.5 px-4 text-xs">
                    <div className="flex items-center gap-1.5 text-slate-800 font-medium">
                      <span>{arr.totalBags} баулов</span>
                      <span className="text-slate-300">•</span>
                      <span>{arr.totalBoxes} кор. WB</span>
                      {arr.totalRolls > 0 && (
                        <>
                          <span className="text-slate-300">•</span>
                          <span>{arr.totalRolls} рул.</span>
                        </>
                      )}
                    </div>
                    <div className="text-[10px] text-slate-400">
                      От {arr.workshopsCount} швейных цехов
                    </div>
                  </td>

                  {/* Status */}
                  <td className="py-3.5 px-4">
                    {renderStatusBadge(arr.status)}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      {/* AI WhatsApp Address Parser Modal (Clean SaaS Style) */}
      {isAiModalOpen && (
        <div className="fixed inset-0 z-50 bg-black/40 backdrop-blur-xs flex items-center justify-center p-4">
          <div 
            onClick={(e) => e.stopPropagation()}
            className="bg-white rounded-2xl max-w-xl w-full overflow-hidden shadow-xl border border-slate-200 animate-in fade-in zoom-in-95 duration-150"
          >
            {/* Modal Header */}
            <div className="p-5 bg-white border-b border-slate-100 flex items-center justify-between">
              <div className="flex items-center gap-3">
                <div className="w-9 h-9 rounded-xl bg-blue-50 text-blue-600 flex items-center justify-center">
                  <Bot className="w-5 h-5" />
                </div>
                <div>
                  <h3 className="font-bold text-sm text-slate-900">
                    Парсер заявок от цехов из WhatsApp
                  </h3>
                  <p className="text-xs text-slate-400">
                    Вставьте список адресов из чата для расчета LIFO-маршрута
                  </p>
                </div>
              </div>

              <button
                onClick={() => setIsAiModalOpen(false)}
                className="w-7 h-7 rounded-lg text-slate-400 hover:text-slate-600 hover:bg-slate-100 flex items-center justify-center"
              >
                <X className="w-4 h-4" />
              </button>
            </div>

            {/* Modal Body */}
            <div className="p-6 space-y-4 max-h-[80vh] overflow-y-auto">
              {!parsedOrders ? (
                <div className="space-y-3">
                  <label className="text-xs font-semibold text-slate-700">
                    Текст из WhatsApp чата:
                  </label>
                  <textarea
                    rows={6}
                    value={rawText}
                    onChange={(e) => setRawText(e.target.value)}
                    placeholder="Вставьте список точек..."
                    className="w-full p-3 bg-slate-50 border border-slate-200 rounded-xl text-xs font-mono outline-none focus:border-blue-500 focus:bg-white leading-relaxed"
                  />

                  <button
                    onClick={handleParseWhatsApp}
                    disabled={isParsing}
                    className="w-full py-2.5 bg-blue-600 hover:bg-blue-700 text-white font-semibold text-xs rounded-xl shadow-xs transition-colors flex items-center justify-center gap-2"
                  >
                    {isParsing ? (
                      <>
                        <span className="w-3.5 h-3.5 border-2 border-white border-t-transparent rounded-full animate-spin"></span>
                        <span>Оптимизация LIFO-маршрута...</span>
                      </>
                    ) : (
                      <>
                        <Sparkles className="w-4 h-4" />
                        <span>Разобрать адреса и составить рейс</span>
                      </>
                    )}
                  </button>
                </div>
              ) : (
                /* Parsed Results */
                <div className="space-y-4">
                  <div className="p-3 bg-slate-50 rounded-xl border border-slate-200 flex items-center justify-between text-xs">
                    <div className="flex items-center gap-2">
                      <CheckCircle2 className="w-4 h-4 text-emerald-600" />
                      <span className="font-semibold text-slate-800">
                        Распознано {parsedOrders.length} точки погрузки
                      </span>
                    </div>
                    <span className="text-slate-500 font-medium">
                      Заполнит 4 из 6 мест
                    </span>
                  </div>

                  <div className="space-y-2">
                    {parsedOrders.map((order, idx) => (
                      <div
                        key={order.id}
                        className="p-3 bg-white rounded-xl border border-slate-200 flex items-center justify-between gap-3 text-xs"
                      >
                        <div className="flex items-center gap-2.5">
                          <span className="w-5 h-5 rounded-md bg-slate-100 text-slate-700 font-bold flex items-center justify-center text-[10px]">
                            {idx + 1}
                          </span>
                          <div>
                            <div className="font-semibold text-slate-900">{order.workshopName}</div>
                            <div className="text-[11px] text-slate-400">{order.district} • {order.address}</div>
                          </div>
                        </div>

                        <div className="text-right">
                          <span className="font-mono text-xs font-semibold text-blue-700 bg-blue-50 px-2 py-0.5 rounded">
                            Слот {order.suggestedSlot}
                          </span>
                          <div className="text-[10px] text-slate-500 mt-0.5">
                            {order.cargo}
                          </div>
                        </div>
                      </div>
                    ))}
                  </div>

                  <div className="p-3 bg-slate-50 rounded-xl border border-slate-200 text-xs flex items-center justify-between">
                    <span className="text-slate-600">Стоимость пулинга для цехов:</span>
                    <span className="font-bold text-slate-900">1 850 сом (Экономия 3 350 сом)</span>
                  </div>

                  <div className="flex items-center gap-2 pt-2">
                    <button
                      onClick={handleConfirmAiTrip}
                      className="flex-1 py-2.5 bg-blue-600 hover:bg-blue-700 text-white font-semibold text-xs rounded-xl shadow-xs flex items-center justify-center gap-1.5 transition-colors"
                    >
                      <Send className="w-4 h-4" />
                      <span>Создать сборный рейс</span>
                    </button>
                    <button
                      onClick={() => setParsedOrders(null)}
                      className="px-4 py-2.5 bg-slate-100 hover:bg-slate-200 text-slate-700 font-medium text-xs rounded-xl transition-colors"
                    >
                      Назад
                    </button>
                  </div>
                </div>
              )}
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
