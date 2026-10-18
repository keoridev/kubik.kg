import React from 'react';
import { 
  Truck, 
  LayoutGrid, 
  CreditCard, 
  Users,
  Building2,
  X
} from 'lucide-react';

export type SidebarTab = 
  | 'trips' 
  | 'cargo-bay' 
  | 'escrow' 
  | 'partners'
  | 'warehouse';

interface SidebarProps {
  activeTab: SidebarTab;
  onSelectTab: (tab: SidebarTab) => void;
  onClose?: () => void;
}

export const Sidebar: React.FC<SidebarProps> = ({
  activeTab,
  onSelectTab,
  onClose,
}) => {
  const menuItems = [
    {
      id: 'trips' as SidebarTab,
      label: 'Рейсы и карта',
      icon: Truck,
    },
    {
      id: 'cargo-bay' as SidebarTab,
      label: 'Кузов и погрузка',
      icon: LayoutGrid,
    },
    {
      id: 'escrow' as SidebarTab,
      label: 'Касса (MBank / ELQR)',
      icon: CreditCard,
    },
    {
      id: 'partners' as SidebarTab,
      label: 'Цехи и водители',
      icon: Users,
    },
    {
      id: 'warehouse' as SidebarTab,
      label: 'Склад и рампа WB',
      icon: Building2,
    },
  ];

  return (
    <aside className="w-64 bg-white border-r border-slate-200/80 flex flex-col justify-between shrink-0 min-h-[calc(100vh-65px)] p-4">
      <div>
        <div className="flex items-center justify-between px-3 mb-3">
          <span className="text-[11px] font-semibold uppercase tracking-wider text-slate-400">
            Навигация
          </span>
          {onClose && (
            <button
              onClick={onClose}
              className="lg:hidden p-1.5 -mr-1.5 rounded-lg text-slate-400 hover:text-slate-700 hover:bg-slate-100 transition-colors"
              aria-label="Закрыть меню"
            >
              <X className="w-4 h-4" />
            </button>
          )}
        </div>
        <nav className="space-y-1">
          {menuItems.map((item) => {
            const Icon = item.icon;
            const isActive = activeTab === item.id;
            return (
              <button
                key={item.id}
                onClick={() => onSelectTab(item.id)}
                className={`w-full flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-semibold transition-all ${
                  isActive
                    ? 'bg-blue-600 text-white shadow-sm'
                    : 'text-slate-600 hover:text-slate-900 hover:bg-slate-100/70'
                }`}
              >
                <Icon className={`w-4 h-4 shrink-0 ${isActive ? 'text-white' : 'text-slate-400'}`} />
                <span className="truncate">{item.label}</span>
              </button>
            );
          })}
        </nav>
      </div>

      <div className="px-3 py-2 text-[11px] text-slate-400 border-t border-slate-100 flex items-center justify-between">
        <span>JolCargo B2B</span>
        <span className="font-mono">v1.2</span>
      </div>
    </aside>
  );
};
