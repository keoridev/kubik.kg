import React, { useState } from 'react';
import { 
  ShieldCheck, 
  CreditCard, 
  CheckCircle2, 
  Lock, 
  Unlock, 
  Image as ImageIcon, 
  Search 
} from 'lucide-react';
import type { EscrowTransaction } from '../../types/jolcargo';

interface EscrowFinancePanelProps {
  transactions: EscrowTransaction[];
  onReleasePayout: (txId: string) => void;
  onPreviewPhoto?: (url: string) => void;
}

export const EscrowFinancePanel: React.FC<EscrowFinancePanelProps> = ({
  transactions,
  onReleasePayout,
  onPreviewPhoto,
}) => {
  const [successToast, setSuccessToast] = useState<string | null>(null);
  const [search, setSearch] = useState<string>('');
  const [filterStatus, setFilterStatus] = useState<'all' | 'escrow_held' | 'released_to_driver'>('all');

  const totalHeld = transactions
    .filter((t) => t.status === 'escrow_held')
    .reduce((sum, t) => sum + t.amountSom, 0);

  const totalReleased = transactions
    .filter((t) => t.status === 'released_to_driver')
    .reduce((sum, t) => sum + t.amountSom, 0);

  const heldCount = transactions.filter((t) => t.status === 'escrow_held').length;
  const releasedCount = transactions.filter((t) => t.status === 'released_to_driver').length;

  const filteredTransactions = transactions.filter((tx) => {
    const matchesFilter = filterStatus === 'all' || tx.status === filterStatus;
    const query = search.toLowerCase().trim();
    const matchesSearch = 
      !query ||
      tx.workshopName.toLowerCase().includes(query) ||
      tx.tripId.toLowerCase().includes(query) ||
      tx.id.toLowerCase().includes(query) ||
      tx.qrPinCode.includes(query);
    return matchesFilter && matchesSearch;
  });

  const handlePayoutClick = (tx: EscrowTransaction) => {
    onReleasePayout(tx.id);
    setSuccessToast(`Выплата ${tx.amountSom} сом по брони ${tx.id} успешно разморожена через Payout API и зачислена водителю`);
    setTimeout(() => setSuccessToast(null), 3500);
  };

  return (
    <div className="bg-white rounded-2xl border border-slate-200 shadow-xs p-4 sm:p-6 space-y-5">
      {/* Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 pb-4 border-b border-slate-100">
        <div>
          <h2 className="font-bold text-slate-900 text-lg flex items-center gap-2">
            <ShieldCheck className="w-5 h-5 text-blue-600 shrink-0" />
            <span>Касса & Безопасная сделка (Escrow MBank B2B / ELQR)</span>
          </h2>
          <p className="text-xs text-slate-500 mt-0.5">
            100% защита денег швейных цехов: средства удерживаются до сдачи груза на СЦ Wildberries
          </p>
        </div>

        {/* Quick summary badges */}
        <div className="flex flex-wrap items-center gap-2 text-xs">
          <div className="px-3 py-1.5 bg-amber-50 rounded-xl border border-amber-200 text-amber-900 font-semibold flex items-center gap-1.5">
            <Lock className="w-3.5 h-3.5 text-amber-600 shrink-0" />
            <span>В холде: {totalHeld.toLocaleString('ru-RU')} сом</span>
          </div>
          <div className="px-3 py-1.5 bg-emerald-50 rounded-xl border border-emerald-200 text-emerald-900 font-semibold flex items-center gap-1.5">
            <CheckCircle2 className="w-3.5 h-3.5 text-emerald-600 shrink-0" />
            <span>Выплачено: {totalReleased.toLocaleString('ru-RU')} сом</span>
          </div>
        </div>
      </div>

      {/* Search and Filter Tabs */}
      <div className="flex flex-col sm:flex-row items-center justify-between gap-3">
        {/* Search Bar */}
        <div className="relative w-full sm:w-80">
          <Search className="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Поиск по цеху, рейсу или ПИН-коду..."
            className="w-full pl-9 pr-3 py-2 bg-slate-50 border border-slate-200 rounded-xl text-xs outline-none focus:border-blue-500 focus:bg-white text-slate-800 placeholder:text-slate-400 transition-all"
          />
        </div>

        {/* Filter Buttons */}
        <div className="flex flex-wrap items-center gap-1.5 w-full sm:w-auto">
          <button
            onClick={() => setFilterStatus('all')}
            className={`px-3 py-1.5 rounded-xl text-xs font-semibold transition-all ${
              filterStatus === 'all'
                ? 'bg-blue-600 text-white shadow-xs'
                : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
            }`}
          >
            Все ({transactions.length})
          </button>
          <button
            onClick={() => setFilterStatus('escrow_held')}
            className={`px-3 py-1.5 rounded-xl text-xs font-semibold transition-all ${
              filterStatus === 'escrow_held'
                ? 'bg-blue-600 text-white shadow-xs'
                : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
            }`}
          >
            В холде ({heldCount})
          </button>
          <button
            onClick={() => setFilterStatus('released_to_driver')}
            className={`px-3 py-1.5 rounded-xl text-xs font-semibold transition-all ${
              filterStatus === 'released_to_driver'
                ? 'bg-blue-600 text-white shadow-xs'
                : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
            }`}
          >
            Выплачено ({releasedCount})
          </button>
        </div>
      </div>

      {/* Success Notification */}
      {successToast && (
        <div className="p-3 bg-emerald-50 text-emerald-800 border border-emerald-200 rounded-xl text-xs font-medium flex items-center justify-between shadow-xs animate-in fade-in duration-200">
          <div className="flex items-center gap-2">
            <CheckCircle2 className="w-4 h-4 shrink-0 text-emerald-600" />
            <span>{successToast}</span>
          </div>
          <button onClick={() => setSuccessToast(null)} className="text-emerald-600 hover:text-emerald-800">✕</button>
        </div>
      )}

      {/* Transactions Table */}
      <div className="overflow-x-auto rounded-xl border border-slate-200">
        <table className="w-full text-left text-xs">
          <thead className="bg-slate-50/80 border-b border-slate-200 text-slate-400 uppercase text-[10px] tracking-wider font-semibold">
            <tr>
              <th className="py-3 px-3.5">ID брони</th>
              <th className="py-3 px-3.5">Швейный цех</th>
              <th className="py-3 px-3.5">Рейс</th>
              <th className="py-3 px-3.5">Сумма</th>
              <th className="py-3 px-3.5">ПИН-код</th>
              <th className="py-3 px-3.5">Фото-чек мешков</th>
              <th className="py-3 px-3.5">Статус сделки</th>
              <th className="py-3 px-3.5 text-right">Действие диспетчера</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {filteredTransactions.length === 0 ? (
              <tr>
                <td colSpan={8} className="py-8 text-center text-slate-400 text-xs">
                  Транзакции не найдены
                </td>
              </tr>
            ) : (
              filteredTransactions.map((tx) => {
                const isHeld = tx.status === 'escrow_held';

                return (
                  <tr key={tx.id} className="hover:bg-slate-50/70 transition-colors">
                    {/* ID */}
                    <td className="py-3 px-3.5 font-mono font-bold text-slate-800">
                      {tx.id}
                      <div className="text-[10px] text-slate-400 font-normal">{tx.createdAt}</div>
                    </td>

                    {/* Workshop */}
                    <td className="py-3 px-3.5 font-semibold text-slate-900">
                      {tx.workshopName}
                      <div className="text-[10px] text-slate-500 font-normal">
                        {tx.cargoSummary || 'Баулы WB'}
                      </div>
                    </td>

                    {/* Trip ID */}
                    <td className="py-3 px-3.5">
                      <span className="font-mono font-medium text-[11px] text-blue-700 bg-blue-50 border border-blue-200 px-2 py-0.5 rounded-lg">
                        {tx.tripId}
                      </span>
                    </td>

                    {/* Amount */}
                    <td className="py-3 px-3.5">
                      <div className="font-bold text-slate-900 text-sm">
                        {tx.amountSom.toLocaleString('ru-RU')} сом
                      </div>
                      <span className="text-[10px] text-slate-500 flex items-center gap-1">
                        <CreditCard className="w-2.5 h-2.5 text-slate-400" />
                        {tx.paymentMethod}
                      </span>
                    </td>

                    {/* 4-digit PIN */}
                    <td className="py-3 px-3.5">
                      <span className="font-mono font-bold text-xs px-2.5 py-1 rounded-lg bg-slate-100 border border-slate-200 text-slate-800 tracking-wider">
                        {tx.qrPinCode}
                      </span>
                    </td>

                    {/* Photo Proof */}
                    <td className="py-3 px-3.5">
                      {tx.photoProofUrl ? (
                        <button
                          onClick={() => onPreviewPhoto && onPreviewPhoto(tx.photoProofUrl!)}
                          className="flex items-center gap-1.5 text-[11px] font-semibold text-blue-600 hover:text-blue-800 bg-blue-50 hover:bg-blue-100/70 px-2.5 py-1 rounded-lg border border-blue-200 transition-colors"
                        >
                          <ImageIcon className="w-3.5 h-3.5" />
                          <span>Чек мешков</span>
                        </button>
                      ) : (
                        <span className="text-[11px] text-slate-400">Нет фото</span>
                      )}
                    </td>

                    {/* Status */}
                    <td className="py-3 px-3.5">
                      {isHeld ? (
                        <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-semibold text-amber-800 bg-amber-50 border border-amber-200">
                          <Lock className="w-3 h-3 text-amber-600" />
                          В холде (Escrow)
                        </span>
                      ) : (
                        <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-[11px] font-semibold text-emerald-800 bg-emerald-50 border border-emerald-200">
                          <CheckCircle2 className="w-3 h-3 text-emerald-600" />
                          Выплачено водителю
                        </span>
                      )}
                    </td>

                    {/* Action Button: Payout API */}
                    <td className="py-3 px-3.5 text-right">
                      {isHeld ? (
                        <button
                          onClick={() => handlePayoutClick(tx)}
                          className="px-3 py-1.5 bg-blue-600 hover:bg-blue-700 text-white font-semibold text-xs rounded-xl shadow-xs transition-colors flex items-center gap-1.5 ml-auto"
                          title="Подтвердить успешную сдачу на складе WB и перевести деньги водителю"
                        >
                          <Unlock className="w-3.5 h-3.5" />
                          <span>Разморозить и выплатить</span>
                        </button>
                      ) : (
                        <span className="text-[11px] text-slate-400 font-medium">
                          Сделка закрыта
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
