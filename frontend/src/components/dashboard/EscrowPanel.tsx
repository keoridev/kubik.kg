import React, { useState } from 'react';

import { 
  ShieldCheck, 
  CreditCard, 
  CheckCircle2, 
  Clock, 
  TrendingUp, 
  Percent,
  KeyRound,
  Sparkles,
} from 'lucide-react';
import type { EscrowTransaction, BatchTrip } from '../../types/jolcargo';

interface EscrowPanelProps {
  trip: BatchTrip;
  transactions: EscrowTransaction[];
  onVerifyPin?: (txId: string, pin: string) => void;
}

export const EscrowPanel: React.FC<EscrowPanelProps> = ({
  trip,
  transactions,
  onVerifyPin,
}) => {
  const [successToast, setSuccessToast] = useState<string | null>(null);

  // Filter transactions for this trip
  const tripTxs = transactions.filter((t) => t.tripId === trip.id);
  const totalHeld = tripTxs
    .filter((t) => t.status === 'escrow_held')
    .reduce((acc, t) => acc + t.amountSom, 0);
  const totalReleased = tripTxs
    .filter((t) => t.status === 'released_to_driver')
    .reduce((acc, t) => acc + t.amountSom, 0);

  const handleSimulatePinVerification = (txId: string, pin: string) => {
    if (onVerifyPin) {
      onVerifyPin(txId, pin);
    }
    setSuccessToast(`ПИН-код [${pin}] успешно подтвержден! Средства переведены на баланс водителя ${trip.driverName}.`);
    setTimeout(() => setSuccessToast(null), 4000);
  };

  return (
    <div className="bg-white rounded-2xl border border-slate-200/80 shadow-soft p-5 space-y-5">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 pb-3 border-b border-slate-100">
        <div>
          <h3 className="font-extrabold text-slate-900 text-base flex items-center gap-2">
            <ShieldCheck className="w-5 h-5 text-emerald-600" />
            <span>Escrow Защита & MBank B2B Расчеты</span>
          </h3>
          <p className="text-xs text-slate-600 mt-0.5">
            Заморозка средств до момента физической погрузки груза водителем Porter II
          </p>
        </div>

        {/* Quick summary badges */}
        <div className="flex items-center gap-2 text-xs">
          <div className="px-3 py-1 bg-emerald-50 text-emerald-800 rounded-xl font-bold border border-emerald-200">
            Выплачено: {totalReleased} KGS
          </div>
          <div className="px-3 py-1 bg-amber-50 text-amber-800 rounded-xl font-bold border border-amber-200">
            В холде: {totalHeld} KGS
          </div>
        </div>
      </div>

      {/* Toast Notification */}
      {successToast && (
        <div className="p-3 bg-emerald-500 text-white text-xs font-semibold rounded-xl flex items-center justify-between shadow-lg animate-in fade-in duration-200">
          <div className="flex items-center gap-2">
            <CheckCircle2 className="w-4 h-4 shrink-0" />
            <span>{successToast}</span>
          </div>
          <button onClick={() => setSuccessToast(null)} className="text-white/80 hover:text-white">✕</button>
        </div>
      )}

      {/* Financial Comparison: CargoPool vs Full Truck */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-3">
        {/* Metric 1: Workshop Savings */}
        <div className="p-3.5 bg-gradient-to-br from-emerald-50 to-teal-50/50 rounded-xl border border-emerald-200/80">
          <div className="flex items-center justify-between text-xs text-emerald-800 font-semibold mb-1">
            <span>Экономия 1 цеха</span>
            <Sparkles className="w-3.5 h-3.5 text-emerald-600" />
          </div>
          <div className="text-2xl font-black text-emerald-700">850 сом</div>
          <p className="text-[11px] text-emerald-800/80 mt-1 leading-tight">
            Слот 450 сом вместо индивидуального найма Портера (1 300 сом). Скидка 65%!
          </p>
        </div>

        {/* Metric 2: Driver Revenue Boost */}
        <div className="p-3.5 bg-gradient-to-br from-blue-50 to-indigo-50/50 rounded-xl border border-blue-200/80">
          <div className="flex items-center justify-between text-xs text-blue-800 font-semibold mb-1">
            <span>Сбор с рейса (Водителю)</span>
            <TrendingUp className="w-3.5 h-3.5 text-blue-600" />
          </div>
          <div className="text-2xl font-black text-blue-700">
            {trip.driverPayoutSom.toLocaleString('ru-RU')} сом
          </div>
          <p className="text-[11px] text-blue-800/80 mt-1 leading-tight">
            Сборный рейс приносит водителю на +{Math.round(((trip.driverPayoutSom - trip.fullTruckPriceSom) / trip.fullTruckPriceSom) * 100)}% больше, чем холостой рейс за 1 300 сом.
          </p>
        </div>

        {/* Metric 3: Platform Fee */}
        <div className="p-3.5 bg-slate-50 rounded-xl border border-slate-200">
          <div className="flex items-center justify-between text-xs text-slate-600 font-semibold mb-1">
            <span>Комиссия JolCargo</span>
            <Percent className="w-3.5 h-3.5 text-slate-500" />
          </div>
          <div className="text-2xl font-black text-slate-800">
            {trip.platformFeeSom.toLocaleString('ru-RU')} сом
          </div>
          <p className="text-[11px] text-slate-500 mt-1 leading-tight">
            15% сервисный сбор за маршрутизацию, Escrow-гарантии и интеграцию с WB.
          </p>
        </div>
      </div>

      {/* Escrow Transactions Table */}
      <div className="overflow-x-auto">
        <table className="w-full text-left text-xs">
          <thead>
            <tr className="border-b border-slate-200 text-slate-400 uppercase text-[10px] tracking-wider font-bold">
              <th className="pb-2">Швейный цех</th>
              <th className="pb-2">Сумма</th>
              <th className="pb-2">Оплата</th>
              <th className="pb-2">ПИН-код</th>
              <th className="pb-2">Статус сделки</th>
              <th className="pb-2 text-right">Действие</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {tripTxs.length === 0 ? (
              <tr>
                <td colSpan={6} className="py-6 text-center text-slate-400">
                  Нет транзакций для этого рейса
                </td>
              </tr>
            ) : (
              tripTxs.map((tx) => {
                const isReleased = tx.status === 'released_to_driver';
                const isHeld = tx.status === 'escrow_held';

                return (
                  <tr key={tx.id} className="hover:bg-slate-50/60 transition-colors">
                    {/* Workshop */}
                    <td className="py-3 font-bold text-slate-800">
                      {tx.workshopName}
                      <div className="text-[10px] text-slate-400 font-normal">Создано: {tx.createdAt}</div>
                    </td>

                    {/* Amount */}
                    <td className="py-3 font-extrabold text-slate-900">
                      {tx.amountSom} сом
                    </td>

                    {/* Payment Method Badge */}
                    <td className="py-3">
                      <span className={`inline-flex items-center gap-1 px-2 py-0.5 rounded-md font-bold text-[10px] ${
                        tx.paymentMethod === 'MBank B2B'
                          ? 'bg-blue-100 text-blue-800 border border-blue-200'
                          : 'bg-emerald-100 text-emerald-800 border border-emerald-200'
                      }`}>
                        <CreditCard className="w-2.5 h-2.5" />
                        {tx.paymentMethod}
                      </span>
                    </td>

                    {/* 4-digit PIN Code */}
                    <td className="py-3">
                      <span className="font-mono font-black text-xs px-2 py-1 rounded bg-slate-100 border border-slate-200 text-slate-800 tracking-widest">
                        {tx.qrPinCode}
                      </span>
                    </td>

                    {/* Escrow Status */}
                    <td className="py-3">
                      {isReleased ? (
                        <span className="inline-flex items-center gap-1 text-[11px] font-bold text-emerald-700 bg-emerald-50 border border-emerald-200 px-2 py-0.5 rounded-full">
                          <CheckCircle2 className="w-3 h-3 text-emerald-600" />
                          Выплачено водителю
                        </span>
                      ) : (
                        <span className="inline-flex items-center gap-1 text-[11px] font-bold text-amber-700 bg-amber-50 border border-amber-200 px-2 py-0.5 rounded-full">
                          <Clock className="w-3 h-3 text-amber-600" />
                          Escrow Заморозка
                        </span>
                      )}
                    </td>

                    {/* Action */}
                    <td className="py-3 text-right">
                      {isHeld ? (
                        <button
                          onClick={() => handleSimulatePinVerification(tx.id, tx.qrPinCode)}
                          className="px-2.5 py-1 bg-emerald-600 hover:bg-emerald-700 text-white text-[11px] font-bold rounded-lg shadow-xs hover:shadow transition-all flex items-center gap-1 ml-auto"
                        >
                          <KeyRound className="w-3 h-3" />
                          Проверить ПИН
                        </button>
                      ) : (
                        <span className="text-[11px] text-slate-400 font-medium">
                          Завершено
                        </span>
                      )}
                    </td>
                  </tr>
                );
              })
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
};
