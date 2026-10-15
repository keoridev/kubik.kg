import React, { useState } from 'react';
import { Factory, Truck } from 'lucide-react';
import { WorkshopsView } from './WorkshopsView';
import { FleetView } from './FleetView';

export const PartnersView: React.FC = () => {
  const [subTab, setSubTab] = useState<'workshops' | 'drivers'>('workshops');

  return (
    <div className="space-y-6">
      {/* Sub-navigation bar */}
      <div className="flex items-center justify-between border-b border-slate-200 pb-3">
        <div className="flex items-center gap-2">
          <button
            onClick={() => setSubTab('workshops')}
            className={`flex items-center gap-2 px-3.5 py-1.5 rounded-xl text-xs font-semibold transition-all ${
              subTab === 'workshops'
                ? 'bg-blue-600 text-white shadow-xs'
                : 'bg-white border border-slate-200 text-slate-600 hover:text-slate-900 hover:bg-slate-50'
            }`}
          >
            <Factory className="w-4 h-4" />
            <span>Швейные цехи Бишкека</span>
          </button>

          <button
            onClick={() => setSubTab('drivers')}
            className={`flex items-center gap-2 px-3.5 py-1.5 rounded-xl text-xs font-semibold transition-all ${
              subTab === 'drivers'
                ? 'bg-blue-600 text-white shadow-xs'
                : 'bg-white border border-slate-200 text-slate-600 hover:text-slate-900 hover:bg-slate-50'
            }`}
          >
            <Truck className="w-4 h-4" />
            <span>Водители Hyundai Porter II</span>
          </button>
        </div>
      </div>

      {subTab === 'workshops' ? <WorkshopsView /> : <FleetView />}
    </div>
  );
};
