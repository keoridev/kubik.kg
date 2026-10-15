import React from 'react';
import { 
  Truck, 
  Boxes, 
  ShieldCheck, 
  Flame, 
  CheckCircle2,
  Percent
} from 'lucide-react';
import type { DispatcherStats } from '../../types/jolcargo';

interface StatsOverviewProps {
  stats: DispatcherStats;
}

export const StatsOverview: React.FC<StatsOverviewProps> = ({ stats }) => {
  const occupancyPercentage = Math.round((stats.occupiedSlotsCount / stats.totalSlotsCount) * 100);

  return (
    <section aria-label="Сводные показатели логистики" className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
      {/* 1. Active Porter Trucks */}
      <div className="bg-white rounded-2xl p-5 border border-slate-200/80 shadow-soft hover:shadow-soft-lg transition-all duration-200">
        <div className="flex items-center justify-between">
          <span className="text-xs font-semibold uppercase tracking-wider text-slate-500">
            Активные Портеры
          </span>
          <div className="w-9 h-9 rounded-xl bg-blue-50 text-blue-600 flex items-center justify-center">
            <Truck className="w-5 h-5" />
          </div>
        </div>
        <div className="mt-3 flex items-baseline gap-2">
          <span className="text-3xl font-extrabold text-slate-900 tracking-tight">
            {stats.activePortersCount}
          </span>
          <span className="text-xs font-semibold text-emerald-600 bg-emerald-50 px-2 py-0.5 rounded-full">
            100% на линии
          </span>
        </div>
        <div className="mt-2 text-xs text-slate-500 flex items-center justify-between">
          <span>Hyundai Porter II</span>
          <span className="font-medium text-slate-700">Коридоры Бишкека</span>
        </div>
      </div>

      {/* 2. Slot Occupancy */}
      <div className="bg-white rounded-2xl p-5 border border-slate-200/80 shadow-soft hover:shadow-soft-lg transition-all duration-200">
        <div className="flex items-center justify-between">
          <span className="text-xs font-semibold uppercase tracking-wider text-slate-500">
            Загрузка кузовов
          </span>
          <div className="w-9 h-9 rounded-xl bg-emerald-50 text-emerald-600 flex items-center justify-center">
            <Boxes className="w-5 h-5" />
          </div>
        </div>
        <div className="mt-3 flex items-baseline gap-2">
          <span className="text-3xl font-extrabold text-slate-900 tracking-tight">
            {stats.occupiedSlotsCount}
            <span className="text-lg font-medium text-slate-400">/{stats.totalSlotsCount}</span>
          </span>
          <span className="text-xs font-bold text-emerald-600 bg-emerald-50 px-2 py-0.5 rounded-full flex items-center gap-0.5">
            <Percent className="w-3 h-3" />
            {occupancyPercentage}%
          </span>
        </div>
        {/* Progress bar */}
        <div className="mt-3 w-full bg-slate-100 rounded-full h-2 overflow-hidden">
          <div 
            className="bg-gradient-to-r from-blue-600 to-emerald-500 h-full rounded-full transition-all duration-500"
            style={{ width: `${occupancyPercentage}%` }}
          />
        </div>
      </div>

      {/* 3. Escrow Held Amount */}
      <div className="bg-white rounded-2xl p-5 border border-slate-200/80 shadow-soft hover:shadow-soft-lg transition-all duration-200">
        <div className="flex items-center justify-between">
          <span className="text-xs font-semibold uppercase tracking-wider text-slate-500">
            Escrow Защита сделок
          </span>
          <div className="w-9 h-9 rounded-xl bg-emerald-50 text-emerald-600 flex items-center justify-center">
            <ShieldCheck className="w-5 h-5" />
          </div>
        </div>
        <div className="mt-3 flex items-baseline gap-2">
          <span className="text-3xl font-extrabold text-slate-900 tracking-tight">
            {stats.totalEscrowHeldSom.toLocaleString('ru-RU')}
          </span>
          <span className="text-sm font-bold text-slate-500">KGS</span>
        </div>
        <div className="mt-2 text-xs text-slate-500 flex items-center justify-between">
          <span className="flex items-center gap-1 text-emerald-600 font-medium">
            <CheckCircle2 className="w-3.5 h-3.5" /> MBank B2B + ELQR
          </span>
          <span className="text-slate-400">По ПИН-коду</span>
        </div>
      </div>

      {/* 4. Hot Drops */}
      <div className="bg-white rounded-2xl p-5 border border-slate-200/80 shadow-soft hover:shadow-soft-lg transition-all duration-200">
        <div className="flex items-center justify-between">
          <span className="text-xs font-semibold uppercase tracking-wider text-slate-500">
            Горящие LIFO-слоты
          </span>
          <div className="w-9 h-9 rounded-xl bg-amber-50 text-amber-500 flex items-center justify-center">
            <Flame className="w-5 h-5 animate-pulse" />
          </div>
        </div>
        <div className="mt-3 flex items-baseline gap-2">
          <span className="text-3xl font-extrabold text-amber-600 tracking-tight">
            {stats.hotDropsCount}
          </span>
          <span className="text-xs font-bold text-amber-700 bg-amber-100 px-2 py-0.5 rounded-full">
            Скидка 15%
          </span>
        </div>
        <div className="mt-2 text-xs text-slate-500 flex items-center justify-between">
          <span>Догруз у задних дверей</span>
          <span className="text-slate-700 font-medium">Быстрая посадка</span>
        </div>
      </div>
    </section>
  );
};
