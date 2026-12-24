import React, { useState } from 'react';
import { AlertTriangle, Clock, Minus, Plus, Route, Search, X } from 'lucide-react';
import type { BookingTicket, MatchOffer, MatchQuery, MatchResult, PickupZone, SlotCode, UnitType } from '../../types/jolcargo';
import { HUBS, PER_SLOT } from '../../services/demoMatch';

interface JolMatchPanelProps {
  zones: PickupZone[];
  onMatch: (query: MatchQuery) => Promise<MatchResult>;
  onBook: (offer: MatchOffer, query: MatchQuery, workshop: { name: string; phone: string }) => Promise<BookingTicket>;
  occupiedSlots: (tripId: string) => SlotCode[];
}

const ROWS: SlotCode[][] = [['A1', 'B1', 'C1'], ['A2', 'B2', 'C2']];

const plural = (n: number, [one, few, many]: [string, string, string]) => {
  const d = n % 10;
  const h = n % 100;
  if (d === 1 && h !== 11) return one;
  if (d >= 2 && d <= 4 && (h < 12 || h > 14)) return few;
  return many;
};

const UNIT_FORMS: Record<UnitType, [string, string, string]> = {
  bags: ['мешок', 'мешка', 'мешков'],
  boxes: ['коробку', 'коробки', 'коробок'],
  rolls: ['рулон', 'рулона', 'рулонов'],
};

const errorText = (e: unknown) => (e instanceof Error ? e.message : 'Не получилось. Попробуйте еще раз.');

/** Porter сверху: кабина слева, двери справа. Подсвечены места, которые достанутся цеху */
const TruckBed: React.FC<{ mine: SlotCode[]; busy: SlotCode[] }> = ({ mine, busy }) => (
  <div className="flex items-stretch gap-1" role="img" aria-label={`Ваши места: ${mine.join(', ')}`}>
    <div className="w-7 rounded-l-xl rounded-r-sm bg-brand-600 flex items-center justify-start pl-1.5">
      <span className="w-1.5 h-9 rounded-sm bg-brand-200" />
    </div>
    <div className="grid grid-rows-2 gap-1 flex-1 border-2 border-brand-600 rounded-r-md p-1">
      {ROWS.map((row) => (
        <div key={row[0]} className="grid grid-cols-3 gap-1">
          {row.map((code) => (
            <span
              key={code}
              className={`h-8 rounded text-xs font-bold flex items-center justify-center tabular-nums ${
                mine.includes(code)
                  ? 'bg-amber-400 text-slate-900'
                  : busy.includes(code)
                    ? 'bg-slate-300 text-slate-500'
                    : 'bg-slate-100 text-slate-400'
              }`}
            >
              {code}
            </span>
          ))}
        </div>
      ))}
    </div>
  </div>
);

const fieldClass =
  'bg-white text-slate-900 font-semibold rounded-lg px-3 h-11 text-base outline-none focus-visible:ring-4 focus-visible:ring-amber-400 max-w-full';

export const JolMatchPanel: React.FC<JolMatchPanelProps> = ({ zones, onMatch, onBook, occupiedSlots }) => {
  const [unitsCount, setUnitsCount] = useState(4);
  const [unitType, setUnitType] = useState<UnitType>('bags');
  const [zoneId, setZoneId] = useState('tec_area');
  const [hubId, setHubId] = useState('wb_abakanskaya');
  const [workshop, setWorkshop] = useState('');
  const [phone, setPhone] = useState('');

  // Запрос хранится вместе с ответом: бронируем ровно то, что искали
  const [found, setFound] = useState<{ query: MatchQuery; result: MatchResult } | null>(null);
  const [ticket, setTicket] = useState<BookingTicket | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const maxUnits = PER_SLOT[unitType] * 6;
  const reset = () => {
    setFound(null);
    setTicket(null);
    setError(null);
  };
  const change = <T,>(set: (v: T) => void) => (value: T) => {
    set(value);
    reset();
  };
  const changeCount = (n: number) => change(setUnitsCount)(Math.min(maxUnits, Math.max(1, Math.round(n) || 1)));

  const run = async (action: () => Promise<void>) => {
    setBusy(true);
    setError(null);
    try {
      await action();
    } catch (e) {
      setError(errorText(e));
    } finally {
      setBusy(false);
    }
  };

  const search = (e: React.FormEvent) => {
    e.preventDefault();
    const zone = zones.find((z) => z.id === zoneId) ?? zones[0];
    const query: MatchQuery = { hubId, zone, unitType, unitsCount };
    void run(async () => {
      setTicket(null);
      setFound({ query, result: await onMatch(query) });
    });
  };

  const book = (offer: MatchOffer) => {
    if (!found) return;
    if (!workshop.trim()) {
      setError('Укажите название цеха, чтобы забронировать место.');
      return;
    }
    void run(async () => {
      setTicket(await onBook(offer, found.query, { name: workshop.trim(), phone: phone.trim() }));
      setFound(null);
    });
  };

  const offers = found?.result.offers ?? [];

  return (
    <section aria-labelledby="jolmatch-title" className="rounded-3xl bg-brand-700 text-white p-5 sm:p-8">
      <h2 id="jolmatch-title" className="text-2xl sm:text-3xl font-extrabold tracking-tight text-balance">
        Найдём попутный Porter под ваш груз
      </h2>

      {/* Заявка читается как фраза, которую цех говорит диспетчеру по телефону */}
      <form onSubmit={search} className="mt-5 flex flex-wrap items-center gap-x-3 gap-y-3 text-lg font-medium">
        <span>Везу</span>
        <span className="flex items-center bg-white rounded-lg h-11 text-slate-900 focus-within:ring-4 focus-within:ring-amber-400">
          <button type="button" aria-label="Меньше" onClick={() => changeCount(unitsCount - 1)} className="px-3 h-full">
            <Minus className="w-4 h-4" />
          </button>
          <input
            aria-label="Количество"
            inputMode="numeric"
            value={unitsCount}
            onChange={(e) => changeCount(Number(e.target.value))}
            className="w-9 text-center font-bold bg-transparent outline-none tabular-nums"
          />
          <button type="button" aria-label="Больше" onClick={() => changeCount(unitsCount + 1)} className="px-3 h-full">
            <Plus className="w-4 h-4" />
          </button>
        </span>
        <select
          aria-label="Упаковка"
          className={fieldClass}
          value={unitType}
          onChange={(e) => {
            const next = e.target.value as UnitType;
            change(setUnitType)(next);
            setUnitsCount((n) => Math.min(n, PER_SLOT[next] * 6));
          }}
        >
          {(Object.keys(UNIT_FORMS) as UnitType[]).map((u) => (
            <option key={u} value={u}>{plural(unitsCount, UNIT_FORMS[u])}</option>
          ))}
        </select>
        <span>из</span>
        <select aria-label="Откуда" className={fieldClass} value={zoneId} onChange={(e) => change(setZoneId)(e.target.value)}>
          {zones.map((z) => <option key={z.id} value={z.id}>{z.name}</option>)}
        </select>
        <span>в</span>
        <select aria-label="Куда" className={fieldClass} value={hubId} onChange={(e) => change(setHubId)(e.target.value)}>
          {HUBS.map((h) => <option key={h.id} value={h.id}>{h.label}</option>)}
        </select>
        <button
          type="submit"
          disabled={busy}
          className="h-11 px-5 rounded-lg bg-amber-400 hover:bg-amber-300 disabled:opacity-60 text-slate-900 font-bold text-base flex items-center gap-2 transition-colors focus-visible:ring-4 focus-visible:ring-white outline-none"
        >
          <Search className="w-4 h-4" />
          {busy && !found ? 'Ищем…' : 'Найти место'}
        </button>
      </form>

      <div aria-live="polite">
        {error && (
          <p className="mt-4 bg-white text-red-700 rounded-lg px-4 py-3 text-sm font-semibold flex items-center gap-2">
            <AlertTriangle className="w-4 h-4 shrink-0" />
            {error}
          </p>
        )}

        {ticket && (
          <div className="mt-5 bg-white text-slate-900 rounded-2xl p-5 flex flex-wrap items-center gap-x-8 gap-y-3">
            <div>
              <div className="text-sm text-slate-600">ПИН для водителя</div>
              <div className="text-4xl font-extrabold tracking-widest tabular-nums">{ticket.pin}</div>
            </div>
            <p className="text-sm text-slate-600 flex-1 min-w-[220px]">
              Места {ticket.slotCodes.join(', ')} забронированы, {ticket.totalPriceSom.toLocaleString('ru-RU')} сом
              заморожены. Передайте ПИН цеху: водитель получит деньги только после того, как примет груз.
            </p>
            <button onClick={reset} aria-label="Закрыть" className="p-2 rounded-lg text-slate-500 hover:bg-slate-100">
              <X className="w-5 h-5" />
            </button>
          </div>
        )}

        {found && offers.length === 0 && (
          <p className="mt-5 bg-brand-800 rounded-2xl p-5 text-base max-w-prose">
            Сейчас нет попутного рейса, где свободно {found.result.slotsNeeded}{' '}
            {plural(found.result.slotsNeeded, ['место', 'места', 'мест'])} по дороге. Попробуйте другой хаб или разделите груз.
          </p>
        )}

        {found && offers.length > 0 && (
          <>
            <div className="mt-6 flex flex-wrap items-center gap-3">
              <input
                aria-label="Название цеха"
                placeholder="Название цеха"
                value={workshop}
                onChange={(e) => { setWorkshop(e.target.value); setError(null); }}
                className={`${fieldClass} w-full sm:w-64 placeholder:font-normal placeholder:text-slate-500`}
              />
              <input
                aria-label="Телефон"
                type="tel"
                placeholder="+996 телефон"
                value={phone}
                maxLength={32}
                onChange={(e) => setPhone(e.target.value)}
                className={`${fieldClass} w-full sm:w-52 placeholder:font-normal placeholder:text-slate-500`}
              />
            </div>

            <ol className="mt-4 grid gap-4 md:grid-cols-2 xl:grid-cols-3">
              {offers.slice(0, 3).map((o, i) => (
                <li key={o.tripId} className="bg-white text-slate-900 rounded-2xl p-5 flex flex-col gap-4">
                  <div className="flex items-start justify-between gap-3">
                    <div>
                      <div className="text-3xl font-extrabold tracking-tight tabular-nums">
                        {o.totalPriceSom.toLocaleString('ru-RU')} <span className="text-lg">сом</span>
                      </div>
                      {o.savedSom > 0 && (
                        <div className="text-sm text-emerald-700 font-semibold">
                          Экономия {o.savedSom.toLocaleString('ru-RU')} сом против целого Porter
                        </div>
                      )}
                    </div>
                    {i === 0 && offers.length > 1 && (
                      <span className="bg-amber-400 text-slate-900 text-sm font-bold rounded-md px-2 py-1 shrink-0">Лучший</span>
                    )}
                  </div>

                  <TruckBed mine={o.slotCodes} busy={occupiedSlots(o.tripId)} />

                  <ul className="text-sm text-slate-700 space-y-1.5">
                    <li className="flex items-center gap-2">
                      <Clock className="w-4 h-4 text-brand-600 shrink-0" />
                      Заберёт около {o.pickupTime}
                    </li>
                    <li className="flex items-center gap-2">
                      <Route className="w-4 h-4 text-brand-600 shrink-0" />
                      {o.detourKm < 0.1 ? 'Без крюка, прямо по пути' : `Крюк ${o.detourKm.toLocaleString('ru-RU')} км`}, водителю +
                      {o.driverExtraSom.toLocaleString('ru-RU')} сом
                    </li>
                    {!o.loadOrderOk && (
                      <li className="flex items-center gap-2 text-amber-800">
                        <AlertTriangle className="w-4 h-4 shrink-0" />
                        При погрузке придётся сдвинуть чужой груз
                      </li>
                    )}
                    {o.wholeTruckCheaper && (
                      <li className="flex items-center gap-2 text-amber-800">
                        <AlertTriangle className="w-4 h-4 shrink-0" />
                        Такой объём дешевле везти отдельным Porter
                      </li>
                    )}
                  </ul>

                  <div className="mt-auto">
                    <div className="text-sm text-slate-600 mb-2">{o.driverName}, {o.truckPlate}</div>
                    <button
                      onClick={() => book(o)}
                      disabled={busy}
                      className="w-full h-11 rounded-lg bg-brand-600 hover:bg-brand-700 disabled:opacity-60 text-white font-bold transition-colors outline-none focus-visible:ring-4 focus-visible:ring-amber-400"
                    >
                      Забронировать {o.slotCodes.join(', ')}
                    </button>
                  </div>
                </li>
              ))}
            </ol>
          </>
        )}
      </div>
    </section>
  );
};
