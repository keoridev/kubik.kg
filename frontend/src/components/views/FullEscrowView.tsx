import React, { useState } from 'react';
import { ShieldCheck, CreditCard, CheckCircle2, Clock, Search } from 'lucide-react';
import { mockEscrowTransactions } from '../../data/mockBishkekData';
import type { EscrowTransaction } from '../../types/jolcargo';

export const FullEscrowView: React.FC = () => {
  const [filterStatus, setFilterStatus] = useState<string>('all');
  const [search, setSearch] = useState<string>('');

  const filtered = mockEscrowTransactions.filter((tx: EscrowTransaction) => {
    const matchesFilter = filterStatus === 'all' || tx.status === filterStatus;
    const matchesSearch = 
      tx.workshopName.toLowerCase().includes(search.toLowerCase()) ||
      tx.tripId.toLowerCase().includes(search.toLowerCase()) ||
      tx.qrPinCode.includes(search);
    return matchesFilter && matchesSearch;
  });

  const totalHeld = mockEscrowTransactions
    .filter((t) => t.status === 'escrow_held')
    .reduce((a, b) => a + b.amountSom, 0);

  const totalReleased = mockEscrowTransactions
    .filter((t) => t.status === 'released_to_driver')
    .reduce((a, b) => a + b.amountSom, 0);

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-extrabold text-slate-900 flex items-center gap-2">
            <ShieldCheck className="w-6 h-6 text-emerald-600" />
            <span>Escrow Реестр & Финансовый Клиринг</span>
          </h2>
          <p className="text-sm text-slate-500 mt-1">
            Защищенные расчеты через MBank B2B и ELQR с подтверждением цифровым ПИН-кодом
          </p>
        </div>

        <div className="flex items-center gap-3">
          <div className="px-3.5 py-1.5 bg-emerald-50 rounded-xl border border-emerald-200 text-xs">
            <span className="text-emerald-700">Выплачено: </span>
            <span className="font-black text-emerald-900">{totalReleased.toLocaleString()} KGS</span>
          </div>
          <div className="px-3.5 py-1.5 bg-amber-50 rounded-xl border border-amber-200 text-xs">
            <span className="text-amber-700">В холде: </span>
            <span className="font-black text-amber-900">{totalHeld.toLocaleString()} KGS</span>
          </div>
        </div>
      </div>

      {/* Filter and Search Bar */}
      <div className="bg-white rounded-2xl border border-slate-200/80 p-4 shadow-soft flex flex-col sm:flex-row items-center justify-between gap-3">
        <div className="relative w-full sm:w-80">
          <Search className="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Поиск по цеху, рейсу или ПИН-коду..."
            className="w-full pl-9 pr-3 py-2 bg-slate-50 border border-slate-200 rounded-xl text-xs outline-none focus:border-blue-400 focus:bg-white"
          />
        </div>

        <div className="flex items-center gap-2 w-full sm:w-auto">
          <button
            onClick={() => setFilterStatus('all')}
            className={`px-3 py-1.5 rounded-xl text-xs font-bold transition-all ${
              filterStatus === 'all'
                ? 'bg-blue-600 text-white'
                : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
            }`}
          >
            Все ({mockEscrowTransactions.length})
          </button>
          <button
            onClick={() => setFilterStatus('escrow_held')}
            className={`px-3 py-1.5 rounded-xl text-xs font-bold transition-all ${
              filterStatus === 'escrow_held'
                ? 'bg-amber-500 text-white'
                : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
            }`}
          >
            В холде
          </button>
          <button
            onClick={() => setFilterStatus('released_to_driver')}
            className={`px-3 py-1.5 rounded-xl text-xs font-bold transition-all ${
              filterStatus === 'released_to_driver'
                ? 'bg-emerald-600 text-white'
                : 'bg-slate-100 text-slate-600 hover:bg-slate-200'
            }`}
          >
            Выплачено
          </button>
        </div>
      </div>

      {/* Table */}
      <div className="bg-white rounded-2xl border border-slate-200/80 shadow-soft overflow-hidden">
        <div className="overflow-x-auto">
          <table className="w-full text-left text-xs">
            <thead className="bg-slate-50 border-b border-slate-200 text-slate-400 uppercase text-[10px] tracking-wider font-bold">
              <tr>
                <th className="py-3 px-4">Транзакция / Рейс</th>
                <th className="py-3 px-4">Швейный цех</th>
                <th className="py-3 px-4">Сумма</th>
                <th className="py-3 px-4">Способ оплаты</th>
                <th className="py-3 px-4">ПИН-код</th>
                <th className="py-3 px-4">Время</th>
                <th className="py-3 px-4">Статус сделки</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {filtered.map((tx) => (
                <tr key={tx.id} className="hover:bg-slate-50/70 transition-colors">
                  <td className="py-3 px-4">
                    <div className="font-mono font-bold text-slate-800">{tx.id}</div>
                    <div className="text-[10px] font-semibold text-blue-600">{tx.tripId}</div>
                  </td>
                  <td className="py-3 px-4 font-bold text-slate-800">
                    {tx.workshopName}
                  </td>
                  <td className="py-3 px-4 font-black text-slate-900 text-sm">
                    {tx.amountSom} сом
                  </td>
                  <td className="py-3 px-4">
                    <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-lg bg-blue-50 text-blue-800 font-bold text-[10px] border border-blue-200">
                      <CreditCard className="w-2.5 h-2.5" />
                      {tx.paymentMethod}
                    </span>
                  </td>
                  <td className="py-3 px-4">
                    <span className="font-mono font-bold px-2 py-0.5 rounded bg-slate-100 border border-slate-200 text-slate-800 tracking-wider">
                      {tx.qrPinCode}
                    </span>
                  </td>
                  <td className="py-3 px-4 text-slate-500 font-mono">
                    {tx.createdAt}
                  </td>
                  <td className="py-3 px-4">
                    {tx.status === 'released_to_driver' ? (
                      <span className="inline-flex items-center gap-1 text-[11px] font-bold text-emerald-700 bg-emerald-50 border border-emerald-200 px-2 py-0.5 rounded-full">
                        <CheckCircle2 className="w-3 h-3 text-emerald-600" />
                        Выплачено водителю
                      </span>
                    ) : (
                      <span className="inline-flex items-center gap-1 text-[11px] font-bold text-amber-700 bg-amber-50 border border-amber-200 px-2 py-0.5 rounded-full">
                        <Clock className="w-3 h-3 text-amber-600" />
                        Заморожено (Escrow)
                      </span>
                    )}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
};
