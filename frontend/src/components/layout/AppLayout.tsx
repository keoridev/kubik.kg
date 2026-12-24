import React, { useState } from 'react';
import { TopBar } from './TopBar';
import { Sidebar } from './Sidebar';
import type { SidebarTab } from './Sidebar';

interface AppLayoutProps {
  activeTab: SidebarTab;
  onSelectTab: (tab: SidebarTab) => void;
  searchQuery: string;
  onSearchChange: (query: string) => void;
  isLive: boolean;
  children: React.ReactNode;
}

export const AppLayout: React.FC<AppLayoutProps> = ({
  activeTab,
  onSelectTab,
  searchQuery,
  onSearchChange,
  isLive,
  children,
}) => {
  const [isMobileSidebarOpen, setIsMobileSidebarOpen] = useState(false);

  return (
    <div className="min-h-screen bg-[#F8FAFC] flex flex-col font-sans text-slate-800 antialiased">
      {/* Minimal TopBar */}
      <TopBar
        searchQuery={searchQuery}
        onSearchChange={onSearchChange}
        isLive={isLive}
        onToggleMobileMenu={() => setIsMobileSidebarOpen(true)}
      />

      {/* Main Content Area */}
      <div className="flex flex-1">
        {/* Desktop Sidebar */}
        <div className="hidden lg:block">
          <Sidebar
            activeTab={activeTab}
            onSelectTab={onSelectTab}
          />
        </div>

        {/* Mobile Sidebar overlay */}
        {isMobileSidebarOpen && (
          <div
            onClick={() => setIsMobileSidebarOpen(false)}
            className="fixed inset-0 z-50 bg-black/40 backdrop-blur-xs lg:hidden flex"
          >
            <div
              onClick={(e) => e.stopPropagation()}
              className="w-72 bg-white h-full shadow-2xl overflow-y-auto animate-in slide-in-from-left duration-200"
            >
              <Sidebar
                activeTab={activeTab}
                onSelectTab={(tab) => {
                  onSelectTab(tab);
                  setIsMobileSidebarOpen(false);
                }}
                onClose={() => setIsMobileSidebarOpen(false)}
              />
            </div>
          </div>
        )}

        {/* Dynamic Workspace Container */}
        <main className="flex-1 p-4 sm:p-6 lg:p-8 max-w-[1600px] mx-auto w-full space-y-6 overflow-x-hidden">
          {children}
        </main>
      </div>
    </div>
  );
};
