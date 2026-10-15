import { useState, useEffect } from 'react';
import { AppLayout } from './components/layout/AppLayout';
import type { SidebarTab } from './components/layout/Sidebar';
import { KpiSummaryRow } from './components/dashboard/KpiSummaryRow';
import { LiveDispatchCenter } from './components/dashboard/LiveDispatchCenter';
import { PorterXrayBay } from './components/dashboard/PorterXrayBay';
import { EscrowFinancePanel } from './components/dashboard/EscrowFinancePanel';
import { PartnersView } from './components/views/PartnersView';
import { FulfillmentWarehouseView } from './components/views/FulfillmentWarehouseView';
import { WbPassModal } from './components/dashboard/WbPassModal';
import { 
  mockBatchTrips, 
  mockEscrowTransactions, 
  mockDispatcherKpi,
  mockWarehouseArrivals 
} from './data/mockBishkekData';
import type { 
  CargoSlot, 
  BatchTrip, 
  EscrowTransaction, 
  DispatcherKpiData,
  WarehouseArrivalPorter,
  SlotCode,
  WaypointStop
} from './types/jolcargo';
import { apiClient } from './services/apiClient';
import { wsClient } from './services/wsClient';
import { Zap, CheckCircle2 } from 'lucide-react';

export function App() {
  const [activeTab, setActiveTab] = useState<SidebarTab>('trips');
  const [searchQuery, setSearchQuery] = useState<string>('');
  
  // Data states
  const [trips, setTrips] = useState<BatchTrip[]>(mockBatchTrips);
  const [transactions, setTransactions] = useState<EscrowTransaction[]>(mockEscrowTransactions);
  const [kpi, setKpi] = useState<DispatcherKpiData>(mockDispatcherKpi);
  const [arrivals] = useState<WarehouseArrivalPorter[]>(mockWarehouseArrivals);
  const [selectedTripId, setSelectedTripId] = useState<string>('BATCH-402');

  // Modals state
  const [previewPhotoUrl, setPreviewPhotoUrl] = useState<string | null>(null);
  const [wbPassStop, setWbPassStop] = useState<WaypointStop | null>(null);

  // Subtle clean notification toast (replaces black websocket banner)
  const [toastMessage, setToastMessage] = useState<string | null>(null);

  const showToast = (msg: string) => {
    setToastMessage(msg);
    setTimeout(() => {
      setToastMessage((current) => (current === msg ? null : current));
    }, 4000);
  };

  // Active selected trip
  const currentTrip = trips.find((t) => t.id === selectedTripId) || trips[0];

  // Try auto-connecting to backend on startup
  useEffect(() => {
    let isMounted = true;
    apiClient.checkHealth().then((isHealthy) => {
      if (isHealthy && isMounted) {
        apiClient.getTrips().then((res) => {
          if (!res.isFallback && isMounted) {
            setTrips(res.data);
          }
        });
      }
    });

    wsClient.connect(selectedTripId);
    const unsubscribe = wsClient.subscribe((msg) => {
      if (msg.message && isMounted) {
        showToast(msg.message);
      }
    });

    return () => {
      isMounted = false;
      unsubscribe();
      wsClient.disconnect();
    };
  }, [selectedTripId]);

  // Rescue Hot Drop (-30% discount on unfilled trips)
  const handleTriggerRescueHotDrop = (tripId: string) => {
    setTrips((prevTrips) =>
      prevTrips.map((trip) => {
        if (trip.id === tripId) {
          let bookedOne = false;
          const updatedSlots = trip.slots.map((s) => {
            if (s.status === 'available' && !bookedOne) {
              bookedOne = true;
              return {
                ...s,
                status: 'occupied' as const,
                occupiedByWorkshop: 'Швейный Цех Салкын (скидка -30%)',
                basePriceSom: 300,
                unitsCount: 3,
                unitType: 'bags' as const,
                phone: '+996 555 881 990',
                weightKg: 45,
                escrowPin: '9312',
                qrVerified: false,
              };
            }
            if (s.status === 'available') {
              return {
                ...s,
                basePriceSom: 300,
              };
            }
            return s;
          });

          return {
            ...trip,
            slots: updatedSlots,
            totalCollectedSom: trip.totalCollectedSom + 300,
            driverPayoutSom: trip.driverPayoutSom + 250,
            platformFeeSom: trip.platformFeeSom + 50,
            isHotDropActive: true,
          };
        }
        return trip;
      })
    );

    setKpi((prev) => ({
      ...prev,
      todayGmvSom: prev.todayGmvSom + 300,
      workshopsSavedTodaySom: prev.workshopsSavedTodaySom + 150,
      avgOccupancyPercent: Math.min(100, prev.avgOccupancyPercent + 3),
    }));

    showToast(`Скидка -30% активирована. Цех Салкын выкупил слот в рейсе ${tripId}`);
  };

  // Presentation Killer Demo: simulate incoming mobile booking
  const handleSimulateMobileOrder = () => {
    const tripToUpdate = currentTrip;
    const freeSlot = tripToUpdate.slots.find((s) => s.status === 'available');

    if (!freeSlot) {
      showToast(`Все 6 ячеек рейса ${tripToUpdate.id} уже заполнены`);
      return;
    }

    const workshopName = 'Швейный Цех Салкын (Бишкек)';
    const updatedSlot: CargoSlot = {
      ...freeSlot,
      status: 'occupied',
      occupiedByWorkshop: workshopName,
      unitsCount: 4,
      unitType: 'bags',
      phone: '+996 555 881 990',
      weightKg: 64,
      basePriceSom: 450,
      escrowPin: Math.floor(1000 + Math.random() * 9000).toString(),
      qrVerified: false,
    };

    handleUpdateSlot(updatedSlot);

    setKpi((prev) => ({
      ...prev,
      todayGmvSom: prev.todayGmvSom + 450,
      netFeeSom: prev.netFeeSom + 75,
      workshopsSavedTodaySom: prev.workshopsSavedTodaySom + 350,
      avgOccupancyPercent: Math.min(100, Math.round(((tripToUpdate.slots.filter(s => s.status === 'occupied').length + 1) / 6) * 100)),
    }));

    // Add escrow transaction
    const newTx: EscrowTransaction = {
      id: `TX-${Date.now().toString().slice(-4)}`,
      tripId: tripToUpdate.id,
      workshopName,
      amountSom: 450,
      paymentMethod: 'MBank B2B',
      status: 'escrow_held',
      qrPinCode: updatedSlot.escrowPin || '5829',
      createdAt: 'Только что',
      cargoSummary: '4 баула женской одежды для WB',
    };
    setTransactions((prev) => [newTx, ...prev]);

    wsClient.simulateMobileOrder(tripToUpdate.id, freeSlot.slotCode);
    showToast(`⚡ Заказ с мобильного приложения: ${workshopName} забронировал слот ${freeSlot.slotCode} (450 сом)`);
  };

  // Payout API: release escrow to driver
  const handleReleasePayout = (txId: string) => {
    setTransactions((prev) =>
      prev.map((t) =>
        t.id === txId ? { ...t, status: 'released_to_driver' } : t
      )
    );

    setTrips((prev) =>
      prev.map((t) => ({
        ...t,
        slots: t.slots.map((s) => ({ ...s, qrVerified: true })),
      }))
    );

    showToast(`Выплата по сделке ${txId} успешно разморожена водителю через MBank B2B`);
  };

  // Update single slot
  const handleUpdateSlot = (updatedSlot: CargoSlot) => {
    setTrips((prevTrips) =>
      prevTrips.map((trip) => {
        if (trip.id === currentTrip.id) {
          return {
            ...trip,
            slots: trip.slots.map((s) =>
              s.slotCode === updatedSlot.slotCode ? updatedSlot : s
            ),
          };
        }
        return trip;
      })
    );
  };

  // Swap / Relocate cargo between 2 slots
  const handleSwapSlots = (fromCode: SlotCode, toCode: SlotCode) => {
    setTrips((prevTrips) =>
      prevTrips.map((trip) => {
        if (trip.id === currentTrip.id) {
          const fromSlot = trip.slots.find((s) => s.slotCode === fromCode);
          const toSlot = trip.slots.find((s) => s.slotCode === toCode);
          if (!fromSlot || !toSlot) return trip;

          const updatedSlots = trip.slots.map((s) => {
            if (s.slotCode === fromCode) {
              return {
                ...s,
                status: toSlot.status,
                occupiedByWorkshop: toSlot.occupiedByWorkshop,
                unitsCount: toSlot.unitsCount,
                unitType: toSlot.unitType,
                phone: toSlot.phone,
                weightKg: toSlot.weightKg,
                escrowPin: toSlot.escrowPin,
                qrVerified: toSlot.qrVerified,
              };
            }
            if (s.slotCode === toCode) {
              return {
                ...s,
                status: fromSlot.status,
                occupiedByWorkshop: fromSlot.occupiedByWorkshop,
                unitsCount: fromSlot.unitsCount,
                unitType: fromSlot.unitType,
                phone: fromSlot.phone,
                weightKg: fromSlot.weightKg,
                escrowPin: fromSlot.escrowPin,
                qrVerified: fromSlot.qrVerified,
              };
            }
            return s;
          });

          return { ...trip, slots: updatedSlots };
        }
        return trip;
      })
    );

    showToast(`Груз перемещен из ячейки ${fromCode} в ${toCode}`);
  };

  // Fulfillment warehouse new trip created
  const handleFulfillmentOrderCreated = (title: string) => {
    showToast(`Сборный рейс "${title}" успешно сформирован`);
  };

  return (
    <AppLayout
      activeTab={activeTab}
      onSelectTab={setActiveTab}
      searchQuery={searchQuery}
      onSearchChange={setSearchQuery}
    >
      {/* Toast Notification (Subtle clean SaaS banner) */}
      {toastMessage && (
        <div className="fixed bottom-6 right-6 z-50 bg-white border border-slate-200 px-4 py-3 rounded-xl shadow-lg flex items-center gap-3 text-xs text-slate-800 animate-in fade-in slide-in-from-bottom-2 duration-200">
          <CheckCircle2 className="w-4 h-4 text-blue-600 shrink-0" />
          <span className="font-medium">{toastMessage}</span>
          <button
            onClick={() => setToastMessage(null)}
            className="text-slate-400 hover:text-slate-600 ml-2"
          >
            ✕
          </button>
        </div>
      )}

      {/* 1. РЕЙСЫ И КАРТА */}
      {activeTab === 'trips' && (
        <div className="space-y-6">
          {/* Top Row: KPI Cards + Interactive Demo Trigger */}
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
            <div>
              <h1 className="text-xl font-bold text-slate-900 tracking-tight">
                Диспетчерский пульт управления
              </h1>
              <p className="text-xs text-slate-500 mt-0.5">
                Мониторинг сборных рейсов Porter II, загрузки ячеек и маршрутов в Бишкеке
              </p>
            </div>

            {/* Presentation Live Demo Simulator Button */}
            <button
              onClick={handleSimulateMobileOrder}
              className="px-3.5 py-2 bg-blue-600 hover:bg-blue-700 text-white font-semibold text-xs rounded-xl shadow-xs transition-colors flex items-center gap-2 self-start sm:self-auto"
            >
              <Zap className="w-3.5 h-3.5 fill-current" />
              <span>Симулировать заказ с мобилки (Demo)</span>
            </button>
          </div>

          <KpiSummaryRow kpi={kpi} />

          <LiveDispatchCenter
            trips={trips}
            selectedTripId={currentTrip.id}
            onSelectTrip={setSelectedTripId}
            onTriggerRescueHotDrop={handleTriggerRescueHotDrop}
            onUpdateSlot={handleUpdateSlot}
            onSwapSlots={handleSwapSlots}
            onPreviewPhoto={(url) => setPreviewPhotoUrl(url)}
            onPreviewWbPass={(stop) => setWbPassStop(stop)}
          />
        </div>
      )}

      {/* 2. КУЗОВ И ПОГРУЗКА */}
      {activeTab === 'cargo-bay' && (
        <div className="space-y-6">
          <div className="bg-white rounded-2xl border border-slate-200 p-6 shadow-xs flex flex-col sm:flex-row sm:items-center justify-between gap-4">
            <div>
              <div className="flex items-center gap-2">
                <h2 className="text-lg font-bold text-slate-900 tracking-tight">
                  Схема кузова Hyundai Porter II (6 мест)
                </h2>
                <span className="font-mono text-xs font-semibold px-2 py-0.5 rounded bg-slate-100 text-slate-700">
                  {currentTrip.id} • {currentTrip.truckPlate}
                </span>
              </div>
              <p className="text-xs text-slate-500 mt-1">
                Водитель: {currentTrip.driverName} • Коридор: {currentTrip.corridorName}
              </p>
            </div>

            <div className="flex items-center gap-2">
              <select
                value={selectedTripId}
                onChange={(e) => setSelectedTripId(e.target.value)}
                className="bg-slate-50 border border-slate-200 text-xs rounded-xl px-3 py-2 font-mono font-medium outline-none text-slate-800"
              >
                {trips.map((t) => (
                  <option key={t.id} value={t.id}>
                    {t.id} ({t.driverName})
                  </option>
                ))}
              </select>
            </div>
          </div>

          <PorterXrayBay
            slots={currentTrip.slots}
            truckPlate={currentTrip.truckPlate}
            driverName={currentTrip.driverName}
            onUpdateSlot={handleUpdateSlot}
            onSwapSlots={handleSwapSlots}
            onPreviewPhoto={(url) => setPreviewPhotoUrl(url)}
          />
        </div>
      )}

      {/* 3. КАССА (MBank / ELQR) */}
      {activeTab === 'escrow' && (
        <div className="space-y-6">
          <EscrowFinancePanel
            transactions={transactions}
            onReleasePayout={handleReleasePayout}
            onPreviewPhoto={(url) => setPreviewPhotoUrl(url)}
          />
        </div>
      )}

      {/* 4. ЦЕХИ И ВОДИТЕЛИ */}
      {activeTab === 'partners' && (
        <PartnersView />
      )}

      {/* 5. СКЛАД И РАМПА WB */}
      {activeTab === 'warehouse' && (
        <FulfillmentWarehouseView
          arrivals={arrivals}
          onOrderCreated={handleFulfillmentOrderCreated}
        />
      )}

      {/* PHOTO PREVIEW MODAL */}
      {previewPhotoUrl && (
        <div
          onClick={() => setPreviewPhotoUrl(null)}
          className="fixed inset-0 z-50 bg-black/40 backdrop-blur-xs flex items-center justify-center p-4 cursor-pointer"
        >
          <div
            onClick={(e) => e.stopPropagation()}
            className="bg-white rounded-2xl overflow-hidden max-w-lg w-full shadow-xl border border-slate-200 animate-in fade-in zoom-in-95 duration-150"
          >
            <div className="p-4 bg-white border-b border-slate-100 flex items-center justify-between text-slate-900">
              <span className="text-xs font-bold">Фотоконтроль погрузки груза</span>
              <button
                onClick={() => setPreviewPhotoUrl(null)}
                className="w-7 h-7 rounded-lg text-slate-400 hover:text-slate-600 hover:bg-slate-100 flex items-center justify-center"
              >
                ✕
              </button>
            </div>
            <img
              src={previewPhotoUrl}
              alt="Фото мешков в кузове"
              className="w-full h-80 object-cover"
            />
            <div className="p-4 bg-slate-50 flex items-center justify-between text-xs text-slate-600">
              <span>Снято водителем через приложение JolCargo</span>
              <span className="font-medium text-emerald-600">Верифицировано</span>
            </div>
          </div>
        </div>
      )}

      {/* WB DIGITAL PASS MODAL */}
      <WbPassModal
        stop={wbPassStop}
        truckPlate={currentTrip.truckPlate}
        driverName={currentTrip.driverName}
        onClose={() => setWbPassStop(null)}
      />
    </AppLayout>
  );
}

export default App;
