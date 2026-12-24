import React from 'react';
import { Truck, Search, ShieldCheck, Menu } from 'lucide-react';

interface TopBarProps {
  searchQuery: string;
  onSearchChange: (query: string) => void;
  onToggleMobileMenu?: () => void;
  isLive: boolean;
}

export const TopBar: React.FC<TopBarProps> = ({
  searchQuery,
  onSearchChange,
  onToggleMobileMenu,
  isLive,
}) => {
  return (
    <header className="sticky top-0 z-30 bg-white/95 backdrop-blur-md border-b border-slate-200/80 px-4 sm:px-6 py-3 transition-all">
      <div className="flex items-center justify-between gap-3 sm:gap-6 max-w-[1600px] mx-auto">
        {/* Brand & Mobile Menu Hamburger */}
        <div className="flex items-center gap-2.5 sm:gap-3">
          {onToggleMobileMenu && (
            <button
              onClick={onToggleMobileMenu}
              className="lg:hidden p-2 -ml-1 rounded-xl text-slate-600 hover:text-slate-900 hover:bg-slate-100 transition-colors"
              aria-label="Открыть меню навигации"
            >
              <Menu className="w-5 h-5" />
            </button>
          )}

          <div className="w-9 h-9 rounded-xl bg-blue-600 flex items-center justify-center text-white font-black shadow-xs shrink-0">
            <Truck className="w-5 h-5" />
          </div>
          <div className="flex items-center gap-2">
            <span className="font-extrabold text-base text-slate-900 tracking-tight">JolCargo</span>
            <span
              title={isLive ? 'Данные приходят с сервера' : 'Сервер недоступен: показаны примеры, изменения не сохраняются'}
              className={`text-xs font-semibold rounded-md px-2 py-0.5 ${
                isLive ? 'bg-emerald-100 text-emerald-800' : 'bg-amber-100 text-amber-900'
              }`}
            >
              {isLive ? 'На связи' : 'Демо'}
            </span>
          </div>
        </div>

        {/* Minimal Search Bar */}
        <div className="flex items-center flex-1 max-w-md mx-1 sm:mx-0">
          <div className="relative w-full">
            <Search className="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
            <input
              type="text"
              value={searchQuery}
              onChange={(e) => onSearchChange(e.target.value)}
              placeholder="Поиск по рейсам, цехам, водителям..."
              className="w-full pl-9 pr-3 sm:pr-4 py-2 bg-slate-50 hover:bg-slate-100/80 focus:bg-white text-xs rounded-xl border border-slate-200 focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-all placeholder:text-slate-400 text-slate-800"
            />
          </div>
        </div>

        {/* Minimal Dispatcher Profile */}
        <div className="flex items-center gap-2.5 shrink-0">
          <div className="w-8 h-8 rounded-xl bg-slate-100 text-slate-700 font-bold text-xs flex items-center justify-center border border-slate-200">
            ДС
          </div>
          <div className="hidden sm:block text-left text-xs">
            <div className="font-bold text-slate-800 flex items-center gap-1">
              <span>Диспетчер СЦ</span>
              <ShieldCheck className="w-3.5 h-3.5 text-blue-600" />
            </div>
            <div className="text-[11px] text-slate-400">Абаканская, 121</div>
          </div>
        </div>
      </div>
    </header>
  );
};
