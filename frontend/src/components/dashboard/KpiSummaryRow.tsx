import React from 'react';
import type { DispatcherKpiData } from '../../types/jolcargo';

interface KpiSummaryRowProps {
  kpi: DispatcherKpiData;
}

export const KpiSummaryRow: React.FC<KpiSummaryRowProps> = ({ kpi }) => {
  return (
    <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4 lg:gap-6">
      {/* 1. GMV Today */}
      <div className="bg-white rounded-2xl p-4 sm:p-5 lg:p-6 border border-slate-200 shadow-xs hover:border-slate-300 transition-colors">
        <div className="text-xs font-medium text-slate-500 mb-1.5 sm:mb-2">
          {kpi.gmvGrowthPercent === undefined ? 'Собрано по рейсам' : 'Оборот за сегодня (GMV)'}
        </div>
        <div className="flex items-baseline gap-1.5">
          <span className="text-2xl sm:text-3xl font-bold text-[#0F172A] tracking-tight">
            {kpi.todayGmvSom.toLocaleString('ru-RU')}
          </span>
          <span className="text-xs sm:text-sm font-semibold text-slate-400">сом</span>
        </div>
        <div className="mt-1.5 sm:mt-2 text-[11px] sm:text-xs text-slate-400">
          {kpi.gmvGrowthPercent === undefined ? 'По рейсам, открытым сейчас' : `+${kpi.gmvGrowthPercent}% по сравнению с вчера`}
        </div>
      </div>

      {/* 2. Platform Net Fee */}
      <div className="bg-white rounded-2xl p-4 sm:p-5 lg:p-6 border border-slate-200 shadow-xs hover:border-slate-300 transition-colors">
        <div className="text-xs font-medium text-slate-500 mb-1.5 sm:mb-2">
          Комиссия JolCargo
        </div>
        <div className="flex items-baseline gap-1.5">
          <span className="text-2xl sm:text-3xl font-bold text-[#0F172A] tracking-tight">
            {kpi.netFeeSom.toLocaleString('ru-RU')}
          </span>
          <span className="text-xs sm:text-sm font-semibold text-slate-400">сом</span>
        </div>
        <div className="mt-1.5 sm:mt-2 text-[11px] sm:text-xs text-slate-400">
          Эффективная ставка ~{kpi.takeRatePercent}%
        </div>
      </div>

      {/* 3. Average Porter Occupancy */}
      <div className="bg-white rounded-2xl p-4 sm:p-5 lg:p-6 border border-slate-200 shadow-xs hover:border-slate-300 transition-colors">
        <div className="text-xs font-medium text-slate-500 mb-1.5 sm:mb-2">
          Средняя загрузка кузовов
        </div>
        <div className="flex items-baseline gap-1.5 flex-wrap">
          <span className="text-2xl sm:text-3xl font-bold text-[#0F172A] tracking-tight">
            {kpi.avgOccupancyPercent}%
          </span>
          <span className="text-xs sm:text-sm font-medium text-slate-400">
            ({kpi.avgSlotsOccupied} из 6 мест)
          </span>
        </div>
        <div className="mt-2.5 sm:mt-3 w-full bg-slate-100 rounded-full h-1.5 overflow-hidden">
          <div 
            className="bg-blue-600 h-full rounded-full transition-all duration-300"
            style={{ width: `${kpi.avgOccupancyPercent}%` }}
          />
        </div>
      </div>

      {/* 4. Workshops Savings Today */}
      <div className="bg-white rounded-2xl p-4 sm:p-5 lg:p-6 border border-slate-200 shadow-xs hover:border-slate-300 transition-colors">
        <div className="text-xs font-medium text-slate-500 mb-1.5 sm:mb-2">
          Экономия цехов Бишкека
        </div>
        <div className="flex items-baseline gap-1.5">
          <span className="text-2xl sm:text-3xl font-bold text-[#0F172A] tracking-tight">
            {kpi.workshopsSavedTodaySom.toLocaleString('ru-RU')}
          </span>
          <span className="text-xs sm:text-sm font-semibold text-slate-400">сом</span>
        </div>
        <div className="mt-1.5 sm:mt-2 text-[11px] sm:text-xs text-slate-400">
          Сэкономлено за счет ячеечного пулинга
        </div>
      </div>
    </div>
  );
};
