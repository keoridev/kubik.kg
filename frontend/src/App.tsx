import { useCallback, useEffect, useState } from 'react';
import { AppLayout } from './components/layout/AppLayout';
import type { SidebarTab } from './components/layout/Sidebar';
import { JolMatchPanel } from './components/dashboard/JolMatchPanel';
import { KpiSummaryRow } from './components/dashboard/KpiSummaryRow';
import { LiveDispatchCenter } from './components/dashboard/LiveDispatchCenter';
import { PorterXrayBay } from './components/dashboard/PorterXrayBay';
import type { PhoneOrder } from './components/dashboard/PorterXrayBay';
import { EscrowFinancePanel } from './components/dashboard/EscrowFinancePanel';
import { PartnersView } from './components/views/PartnersView';
import { FulfillmentWarehouseView } from './components/views/FulfillmentWarehouseView';
import { WbPassModal } from './components/dashboard/WbPassModal';
import {
  mockBatchTrips,
  mockEscrowTransactions,
  mockDispatcherKpi,
  mockWarehouseArrivals,
} from './data/mockBishkekData';
import type {
  BatchTrip,
  BookingTicket,
  CargoSlot,
  DispatcherKpiData,
  EscrowTransaction,
  MatchOffer,
  MatchQuery,
  PickupZone,
  SlotCode,
  WarehouseArrivalPorter,
  WaypointStop,
} from './types/jolcargo';
import { apiClient, tripLabel } from './services/apiClient';
import { subscribeToTrips } from './services/wsClient';
import { DEMO_ZONES, PER_SLOT, demoMatch, priceFor, randomPin } from './services/demoMatch';
import { Zap, CheckCircle2 } from 'lucide-react';

/** Показатели по открытым рейсам: считаем из данных сервера, а не рисуем примеры */
function kpiFromTrips(trips: BatchTrip[]): DispatcherKpiData {
  const occupied = trips.map((t) => t.slots.filter((s) => s.status !== 'available').length);
  const avgSlots = trips.length ? occupied.reduce((a, b) => a + b, 0) / trips.length : 0;
  const sum = (pick: (t: BatchTrip) => number) => trips.reduce((total, t) => total + pick(t), 0);
  return {
    todayGmvSom: sum((t) => t.totalCollectedSom),
    netFeeSom: sum((t) => t.platformFeeSom),
    takeRatePercent: 15,
    avgOccupancyPercent: Math.round((avgSlots / 6) * 100),
    avgSlotsOccupied: Math.round(avgSlots * 10) / 10,
    workshopsSavedTodaySom: sum((t) => Math.max(0, t.waypoints.length * t.fullTruckPriceSom - t.totalCollectedSom)),
  };
}

const matchesSearch = (trip: BatchTrip, query: string) =>
  [tripLabel(trip.id), trip.corridorName, trip.destinationHub, trip.driverName, trip.truckPlate, ...trip.slots.map((s) => s.occupiedByWorkshop ?? '')]
    .join(' ')
    .toLowerCase()
    .includes(query.trim().toLowerCase());

export function App() {
  const [activeTab, setActiveTab] = useState<SidebarTab>('trips');
  const [searchQuery, setSearchQuery] = useState<string>('');

  // Data states
  const [isLive, setIsLive] = useState<boolean>(false);
  const [trips, setTrips] = useState<BatchTrip[]>(mockBatchTrips);
  const [transactions, setTransactions] = useState<EscrowTransaction[]>(mockEscrowTransactions);
  const [demoKpi, setKpi] = useState<DispatcherKpiData>(mockDispatcherKpi);
  const [zones, setZones] = useState<PickupZone[]>(DEMO_ZONES);
  const [arrivals] = useState<WarehouseArrivalPorter[]>(mockWarehouseArrivals);
  const [selectedTripId, setSelectedTripId] = useState<string>('BATCH-402');

  // Modals state
  const [previewPhotoUrl, setPreviewPhotoUrl] = useState<string | null>(null);
  const [wbPassStop, setWbPassStop] = useState<WaypointStop | null>(null);
  const [toastMessage, setToastMessage] = useState<string | null>(null);

  const showToast = useCallback((msg: string) => {
    setToastMessage(msg);
    setTimeout(() => {
      setToastMessage((current) => (current === msg ? null : current));
    }, 4000);
  }, []);

  const refresh = useCallback(async () => {
    const snapshot = await apiClient.getSnapshot();
    setTrips(snapshot.trips);
    setTransactions(snapshot.transactions);
  }, []);

  const visibleTrips = trips.filter((t) => matchesSearch(t, searchQuery));
  const currentTrip: BatchTrip | undefined = trips.find((t) => t.id === selectedTripId) ?? trips[0];
  const kpi = isLive ? kpiFromTrips(trips) : demoKpi;

  // Сервер доступен — живой режим с событиями, нет — демо на примерах
  useEffect(() => {
    let cancelled = false;
    let unsubscribe = () => {};

    const connect = async () => {
      if (!(await apiClient.checkHealth()) || cancelled) return;
      try {
        await refresh();
        const liveZones = await apiClient.getPickupZones();
        if (cancelled) return;
        setZones(liveZones);
        setIsLive(true);
        unsubscribe = subscribeToTrips((message) => {
          refresh().catch(() => showToast('Не удалось обновить рейсы. Показаны прежние данные.'));
          if (message) showToast(message);
        });
      } catch (e) {
        console.error('Живой режим не запустился', e);
        if (!cancelled) {
          setTrips(mockBatchTrips);
          setTransactions(mockEscrowTransactions);
        }
      }
    };
    void connect();

    return () => {
      cancelled = true;
      unsubscribe();
    };
  }, [refresh, showToast]);

  /** Демо-бронь: меняет только состояние страницы */
  const bookDemo = (
    tripId: string,
    codes: SlotCode[],
    order: PhoneOrder,
  ): BookingTicket => {
    const pin = randomPin();
    const trip = trips.find((t) => t.id === tripId)!;
    const price = priceFor(trip.slots.filter((s) => codes.includes(s.slotCode)));
    const payout = Math.round(price * 0.85);

    setTrips((prev) =>
      prev.map((t) => {
        if (t.id !== tripId) return t;
        let left = order.unitsCount;
        return {
          ...t,
          totalCollectedSom: t.totalCollectedSom + price,
          driverPayoutSom: t.driverPayoutSom + payout,
          platformFeeSom: t.platformFeeSom + price - payout,
          slots: t.slots.map((s): CargoSlot => {
            if (!codes.includes(s.slotCode)) return s;
            const units = Math.min(left, PER_SLOT[order.unitType]);
            left -= units;
            return {
              ...s,
              status: 'occupied',
              occupiedByWorkshop: order.workshopName,
              phone: order.phone,
              unitsCount: units,
              unitType: order.unitType,
              escrowPin: pin,
              qrVerified: false,
            };
          }),
        };
      }),
    );
    setKpi((prev) => ({
      ...prev,
      todayGmvSom: prev.todayGmvSom + price,
      netFeeSom: prev.netFeeSom + price - payout,
      workshopsSavedTodaySom: prev.workshopsSavedTodaySom + Math.max(0, trip.fullTruckPriceSom - price),
    }));
    setTransactions((prev) => [
      {
        id: `TX-${pin}`,
        tripId,
        workshopName: order.workshopName,
        amountSom: price,
        paymentMethod: 'MBank B2B',
        status: 'escrow_held',
        qrPinCode: pin,
        createdAt: 'Только что',
        cargoSummary: `Ячейки ${codes.join(', ')}`,
      },
      ...prev,
    ]);
    return { pin, totalPriceSom: price, slotCodes: codes };
  };

  const handleMatch = async (query: MatchQuery) => (isLive ? apiClient.match(query) : demoMatch(trips, query));

  const handleBookOffer = async (offer: MatchOffer, query: MatchQuery, workshop: { name: string; phone: string }) => {
    const ticket = isLive
      ? await apiClient.book({ ...query, tripId: offer.tripId, slotCodes: offer.slotCodes, workshopName: workshop.name, phone: workshop.phone })
      : bookDemo(offer.tripId, offer.slotCodes, { workshopName: workshop.name, phone: workshop.phone, unitsCount: query.unitsCount, unitType: query.unitType });
    setSelectedTripId(offer.tripId);
    return ticket;
  };

  /** Заявка, принятая диспетчером по телефону прямо в ячейку */
  const handleAddOrder = async (slot: CargoSlot, order: PhoneOrder) => {
    if (!currentTrip) return;
    try {
      const ticket = isLive
        ? await apiClient.book({ ...order, tripId: currentTrip.id, slotCodes: [slot.slotCode] })
        : bookDemo(currentTrip.id, [slot.slotCode], order);
      showToast(`${order.workshopName}: место ${slot.slotCode} забронировано, ПИН ${ticket.pin}`);
    } catch (e) {
      showToast(e instanceof Error ? e.message : 'Не удалось забронировать место');
    }
  };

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

  // Демо: заказ, пришедший из мобильного приложения
  const handleSimulateMobileOrder = () => {
    const trip = currentTrip;
    const free = trip?.slots.find((s) => s.status === 'available');
    if (!trip || !free) {
      showToast(`В рейсе ${trip?.id ?? ''} нет свободных мест`);
      return;
    }
    const workshopName = 'Швейный цех Салкын';
    bookDemo(trip.id, [free.slotCode], { workshopName, phone: '+996 555 881 990', unitsCount: 4, unitType: 'bags' });
    showToast(`Заказ из приложения: ${workshopName} занял место ${free.slotCode}`);
  };

  // Payout API: release escrow to driver
  const handleReleasePayout = (txId: string) => {
    if (isLive) {
      showToast('Выплата пройдёт сама, когда водитель завершит рейс с принятым грузом');
      return;
    }
    setTransactions((prev) =>
      prev.map((t) =>
        t.id === txId ? { ...t, status: 'released_to_driver' } : t
      )
    );

    showToast(`Выплата по сделке ${txId} успешно разморожена водителю через MBank B2B`);
  };

  // Swap / Relocate cargo between 2 slots
  const handleSwapSlots = (fromCode: SlotCode, toCode: SlotCode) => {
    setTrips((prevTrips) =>
      prevTrips.map((trip) => {
        if (trip.id === currentTrip?.id) {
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
      isLive={isLive}
      searchQuery={searchQuery}
      onSearchChange={setSearchQuery}
    >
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
            {!isLive && (
            <button
              onClick={handleSimulateMobileOrder}
              className="px-3.5 py-2 bg-white border border-slate-300 hover:border-slate-400 text-slate-800 font-semibold text-xs rounded-xl transition-colors flex items-center gap-2 self-start sm:self-auto"
            >
              <Zap className="w-3.5 h-3.5 fill-current" />
              <span>Показать заказ из приложения</span>
            </button>
            )}
          </div>

          <JolMatchPanel
            zones={zones}
            onMatch={handleMatch}
            onBook={handleBookOffer}
            occupiedSlots={(id) =>
              trips.find((t) => t.id === id)?.slots.filter((s) => s.status !== 'available').map((s) => s.slotCode) ?? []
            }
          />

          <KpiSummaryRow kpi={kpi} />

          {currentTrip ? (
            <LiveDispatchCenter
              trips={visibleTrips}
              activeTrip={currentTrip}
              onSelectTrip={setSelectedTripId}
              onTriggerRescueHotDrop={isLive ? undefined : handleTriggerRescueHotDrop}
              onAddOrder={handleAddOrder}
              onSwapSlots={isLive ? undefined : handleSwapSlots}
              onPreviewPhoto={(url) => setPreviewPhotoUrl(url)}
              onPreviewWbPass={(stop) => setWbPassStop(stop)}
            />
          ) : (
            <p className="p-8 rounded-2xl border border-dashed border-slate-300 text-slate-600">
              Открытых рейсов сейчас нет. Новые появятся здесь автоматически.
            </p>
          )}
        </div>
      )}

      {/* 2. КУЗОВ И ПОГРУЗКА */}
      {activeTab === 'cargo-bay' && currentTrip && (
        <div className="space-y-6">
          <div className="bg-white rounded-2xl border border-slate-200 p-6 shadow-xs flex flex-col sm:flex-row sm:items-center justify-between gap-4">
            <div>
              <div className="flex items-center gap-2">
                <h2 className="text-lg font-bold text-slate-900 tracking-tight">
                  Схема кузова Hyundai Porter II (6 мест)
                </h2>
                <span className="font-mono text-xs font-semibold px-2 py-0.5 rounded bg-slate-100 text-slate-700">
                  {tripLabel(currentTrip.id)} • {currentTrip.truckPlate}
                </span>
              </div>
              <p className="text-xs text-slate-500 mt-1">
                Водитель: {currentTrip.driverName} • Коридор: {currentTrip.corridorName}
              </p>
            </div>

            <div className="flex items-center gap-2">
              <select
                value={currentTrip.id}
                onChange={(e) => setSelectedTripId(e.target.value)}
                className="bg-slate-50 border border-slate-200 text-xs rounded-xl px-3 py-2 font-mono font-medium outline-none text-slate-800"
              >
                {trips.map((t) => (
                  <option key={t.id} value={t.id}>
                    {tripLabel(t.id)} ({t.driverName})
                  </option>
                ))}
              </select>
            </div>
          </div>

          <PorterXrayBay
            key={currentTrip.id}
            slots={currentTrip.slots}
            truckPlate={currentTrip.truckPlate}
            driverName={currentTrip.driverName}
            onAddOrder={handleAddOrder}
            onSwapSlots={isLive ? undefined : handleSwapSlots}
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

      {isLive && (activeTab === 'partners' || activeTab === 'warehouse') && (
        <p className="rounded-xl bg-amber-100 text-amber-900 text-sm font-medium px-4 py-3">
          Этот раздел пока показывает примеры и не связан с сервером.
        </p>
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
        truckPlate={currentTrip?.truckPlate ?? ''}
        driverName={currentTrip?.driverName ?? ''}
        onClose={() => setWbPassStop(null)}
      />
      {/* Toast Notification (Subtle clean SaaS banner) */}
      {toastMessage && (
        <div role="status" className="!mt-0 fixed bottom-6 right-6 z-50 bg-white border border-slate-200 px-4 py-3 rounded-xl shadow-lg flex items-center gap-3 text-xs text-slate-800 animate-in fade-in slide-in-from-bottom-2 duration-200">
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
    </AppLayout>
  );
}

export default App;
