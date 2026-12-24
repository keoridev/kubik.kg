import React, { useState } from 'react';
import { 
  Package, 
  Box, 
  Scroll, 
  ArrowRightLeft, 
  PlusCircle, 
  X,
  Camera,
  CheckCircle2,
  Image as ImageIcon
} from 'lucide-react';
import type { CargoSlot, SlotCode, UnitType } from '../../types/jolcargo';
import { PER_SLOT } from '../../services/demoMatch';
import { UNIT_SHORT } from '../../services/apiClient';

export interface PhoneOrder {
  workshopName: string;
  phone: string;
  unitsCount: number;
  unitType: UnitType;
}

interface PorterXrayBayProps {
  slots: CargoSlot[];
  truckPlate: string;
  driverName: string;
  onAddOrder: (slot: CargoSlot, order: PhoneOrder) => Promise<void>;
  /** Не передан — пересадка недоступна (сервер ее пока не поддерживает) */
  onSwapSlots?: (fromCode: SlotCode, toCode: SlotCode) => void;
  onPreviewPhoto?: (url: string) => void;
}

export const PorterXrayBay: React.FC<PorterXrayBayProps> = ({
  slots,
  truckPlate,
  driverName,
  onAddOrder,
  onSwapSlots,
  onPreviewPhoto,
}) => {
  const [selectedSlotCode, setSelectedSlotCode] = useState<SlotCode | null>('B1');
  const [isRelocating, setIsRelocating] = useState<boolean>(false);
  const [targetRelocateSlot, setTargetRelocateSlot] = useState<SlotCode>('C2');
  const [isAddingPhoneOrder, setIsAddingPhoneOrder] = useState<boolean>(false);
  const [phoneOrderWorkshop, setPhoneOrderWorkshop] = useState<string>('');
  const [phoneOrderPhone, setPhoneOrderPhone] = useState<string>('');
  const [phoneOrderBags, setPhoneOrderBags] = useState<number>(3);
  const [phoneOrderUnitType, setPhoneOrderUnitType] = useState<UnitType>('bags');

  const [isSaving, setIsSaving] = useState<boolean>(false);

  const slotMap = new Map<SlotCode, CargoSlot>();
  slots.forEach((s) => slotMap.set(s.slotCode, s));

  const activeSlot = selectedSlotCode ? slotMap.get(selectedSlotCode) : null;

  const handleExecuteRelocate = () => {
    if (onSwapSlots && selectedSlotCode && targetRelocateSlot && selectedSlotCode !== targetRelocateSlot) {
      onSwapSlots(selectedSlotCode, targetRelocateSlot);
      setSelectedSlotCode(targetRelocateSlot);
      setIsRelocating(false);
    }
  };

  const handleExecutePhoneOrder = async () => {
    if (!activeSlot || !phoneOrderWorkshop.trim()) return;
    setIsSaving(true);
    try {
      await onAddOrder(activeSlot, {
        workshopName: phoneOrderWorkshop.trim(),
        phone: phoneOrderPhone.trim(),
        unitsCount: Math.min(phoneOrderBags, PER_SLOT[phoneOrderUnitType]),
        unitType: phoneOrderUnitType,
      });
      setIsAddingPhoneOrder(false);
    } finally {
      setIsSaving(false);
    }
  };

  const renderUnitIcon = (type?: UnitType) => {
    switch (type) {
      case 'boxes':
        return <Box className="w-3.5 h-3.5 text-blue-600" />;
      case 'rolls':
        return <Scroll className="w-3.5 h-3.5 text-slate-600" />;
      case 'bags':
      default:
        return <Package className="w-3.5 h-3.5 text-slate-600" />;
    }
  };

  return (
    <div className="space-y-6">
      {/* Light Top-Down Porter Bay Container */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
        {/* Visual Schematic (7 cols) */}
        <div className="lg:col-span-7 bg-[#F8FAFC] rounded-2xl border border-slate-200 p-3.5 sm:p-5">
          {/* Cabin Header */}
          <div className="max-w-md mx-auto mb-3 bg-white rounded-xl p-3 border border-slate-200 text-center shadow-xs">
            <div className="text-xs font-bold text-slate-800">
              Кабина водителя Hyundai Porter II
            </div>
            <div className="text-[11px] text-slate-400 mt-0.5">
              Водитель: {driverName} ({truckPlate})
            </div>
          </div>

          {/* 6 Compartments Grid */}
          <div className="max-w-md mx-auto bg-white rounded-2xl border border-slate-200 p-3 sm:p-4 shadow-xs space-y-3">
            {/* Row A */}
            <div className="space-y-1">
              <div className="flex items-center justify-between text-[10px] font-semibold text-slate-400 uppercase tracking-wider px-1">
                <span>Ряд А (У кабины)</span>
                <span>450 сом</span>
              </div>
              <div className="grid grid-cols-2 gap-2.5">
                {['A1', 'A2'].map((code) => {
                  const slot = slotMap.get(code as SlotCode);
                  const isSelected = selectedSlotCode === code;
                  const isOccupied = slot?.status !== 'available';

                  return (
                    <div
                      key={code}
                      onClick={() => setSelectedSlotCode(code as SlotCode)}
                      className={`cursor-pointer rounded-xl p-3 border transition-all select-none ${
                        isSelected
                          ? 'border-blue-600 ring-2 ring-blue-500/10 bg-blue-50/50'
                          : isOccupied
                          ? 'border-slate-200 bg-slate-50 hover:bg-slate-100/80 text-slate-800'
                          : 'border-dashed border-slate-300 bg-white hover:border-slate-400 text-slate-400'
                      }`}
                    >
                      <div className="flex items-center justify-between mb-1">
                        <span className="font-mono text-xs font-bold text-slate-900">
                          {code}
                        </span>
                        <span className="text-[10px] text-slate-400">
                          {slot?.weightKg ? `${slot.weightKg} кг` : ''}
                        </span>
                      </div>

                      {slot?.status === 'available' ? (
                        <div className="py-1 text-center text-slate-400 text-xs">
                          Свободно
                        </div>
                      ) : (
                        <div>
                          <div className="text-xs font-semibold text-slate-900 truncate">
                            {slot?.occupiedByWorkshop}
                          </div>
                          <div className="text-[11px] text-slate-500 mt-0.5">
                            {slot?.unitsCount} {UNIT_SHORT[slot?.unitType ?? 'bags']}
                          </div>
                        </div>
                      )}
                    </div>
                  );
                })}
              </div>
            </div>

            {/* Row B */}
            <div className="space-y-1">
              <div className="flex items-center justify-between text-[10px] font-semibold text-slate-400 uppercase tracking-wider px-1">
                <span>Ряд B (Центр кузова)</span>
                <span>450 сом</span>
              </div>
              <div className="grid grid-cols-2 gap-2.5">
                {['B1', 'B2'].map((code) => {
                  const slot = slotMap.get(code as SlotCode);
                  const isSelected = selectedSlotCode === code;
                  const isOccupied = slot?.status !== 'available';

                  return (
                    <div
                      key={code}
                      onClick={() => setSelectedSlotCode(code as SlotCode)}
                      className={`cursor-pointer rounded-xl p-3 border transition-all select-none ${
                        isSelected
                          ? 'border-blue-600 ring-2 ring-blue-500/10 bg-blue-50/50'
                          : isOccupied
                          ? 'border-slate-200 bg-slate-50 hover:bg-slate-100/80 text-slate-800'
                          : 'border-dashed border-slate-300 bg-white hover:border-slate-400 text-slate-400'
                      }`}
                    >
                      <div className="flex items-center justify-between mb-1">
                        <span className="font-mono text-xs font-bold text-slate-900">
                          {code}
                        </span>
                        <span className="text-[10px] text-slate-400">
                          {slot?.weightKg ? `${slot.weightKg} кг` : ''}
                        </span>
                      </div>

                      {slot?.status === 'available' ? (
                        <div className="py-1 text-center text-slate-400 text-xs">
                          Свободно
                        </div>
                      ) : (
                        <div>
                          <div className="text-xs font-semibold text-slate-900 truncate">
                            {slot?.occupiedByWorkshop}
                          </div>
                          <div className="text-[11px] text-slate-500 mt-0.5">
                            {slot?.unitsCount} {UNIT_SHORT[slot?.unitType ?? 'bags']}
                          </div>
                        </div>
                      )}
                    </div>
                  );
                })}
              </div>
            </div>

            {/* Row C */}
            <div className="space-y-1">
              <div className="flex items-center justify-between text-[10px] font-semibold text-slate-400 uppercase tracking-wider px-1">
                <span>Ряд C (У дверей — LIFO)</span>
                <span>500 сом</span>
              </div>
              <div className="grid grid-cols-2 gap-2.5">
                {['C1', 'C2'].map((code) => {
                  const slot = slotMap.get(code as SlotCode);
                  const isSelected = selectedSlotCode === code;
                  const isOccupied = slot?.status !== 'available';

                  return (
                    <div
                      key={code}
                      onClick={() => setSelectedSlotCode(code as SlotCode)}
                      className={`cursor-pointer rounded-xl p-3 border transition-all select-none ${
                        isSelected
                          ? 'border-blue-600 ring-2 ring-blue-500/10 bg-blue-50/50'
                          : isOccupied
                          ? 'border-slate-200 bg-slate-50 hover:bg-slate-100/80 text-slate-800'
                          : 'border-dashed border-slate-300 bg-white hover:border-slate-400 text-slate-400'
                      }`}
                    >
                      <div className="flex items-center justify-between mb-1">
                        <span className="font-mono text-xs font-bold text-slate-900">
                          {code}
                        </span>
                        <span className="text-[10px] text-slate-400">
                          {slot?.weightKg ? `${slot.weightKg} кг` : ''}
                        </span>
                      </div>

                      {slot?.status === 'available' ? (
                        <div className="py-1 text-center text-slate-400 text-xs">
                          Свободно
                        </div>
                      ) : (
                        <div>
                          <div className="text-xs font-semibold text-slate-900 truncate">
                            {slot?.occupiedByWorkshop}
                          </div>
                          <div className="text-[11px] text-slate-500 mt-0.5">
                            {slot?.unitsCount} {UNIT_SHORT[slot?.unitType ?? 'bags']}
                          </div>
                        </div>
                      )}
                    </div>
                  );
                })}
              </div>
            </div>
          </div>

          {/* Rear Doors Footer */}
          <div className="max-w-md mx-auto mt-3 p-2.5 text-center text-xs text-slate-500 font-medium bg-white rounded-xl border border-slate-200">
            Задние распашные двери (быстрая выгрузка LIFO)
          </div>
        </div>

        {/* Slot Inspector & Actions (5 cols) */}
        <div className="lg:col-span-5 space-y-4">
          {activeSlot ? (
            <div className="bg-white rounded-2xl border border-slate-200 p-5 space-y-4 shadow-xs">
              <div className="flex items-center justify-between pb-3 border-b border-slate-100">
                <div className="flex items-center gap-2">
                  <span className="font-mono text-sm font-bold px-2 py-0.5 rounded-lg bg-slate-100 text-slate-900">
                    {activeSlot.slotCode}
                  </span>
                  <span className="font-bold text-sm text-slate-900">
                    {activeSlot.positionLabel}
                  </span>
                </div>
                <span className="text-xs font-semibold text-slate-600">
                  {activeSlot.basePriceSom} сом
                </span>
              </div>

              {activeSlot.status !== 'available' ? (
                <div className="space-y-3.5 text-xs">
                  <div className="flex items-center justify-between">
                    <span className="text-slate-400">Швейный цех:</span>
                    <span className="font-bold text-slate-900">{activeSlot.occupiedByWorkshop}</span>
                  </div>

                  <div className="flex items-center justify-between">
                    <span className="text-slate-400">Телефон:</span>
                    <span className="font-mono text-slate-700">{activeSlot.phone || 'не указан'}</span>
                  </div>

                  <div className="flex items-center justify-between">
                    <span className="text-slate-400">Груз:</span>
                    <span className="font-medium text-slate-800 flex items-center gap-1">
                      {renderUnitIcon(activeSlot.unitType)}
                      {activeSlot.unitsCount} {UNIT_SHORT[activeSlot.unitType ?? 'bags']}
                    </span>
                  </div>

                  <div className="flex items-center justify-between">
                    <span className="text-slate-400">Вес:</span>
                    <span className="font-mono text-slate-700">{activeSlot.weightKg ? `${activeSlot.weightKg} кг` : 'не взвешен'}</span>
                  </div>

                  <div className="flex items-center justify-between p-2.5 bg-slate-50 rounded-xl border border-slate-100">
                    <span className="text-slate-600 font-medium">ПИН сдачи:</span>
                    <span className="font-mono font-bold text-slate-900 tracking-wider">
                      {activeSlot.escrowPin || 'знает только цех'}
                    </span>
                  </div>

                  {/* Фотофиксация погрузки */}
                  {activeSlot.photoUrl ? (
                  <div className="p-3 bg-slate-50 rounded-xl border border-slate-200/90 space-y-2">
                    <div className="flex items-center justify-between">
                      <span className="text-[11px] font-bold text-slate-800 flex items-center gap-1.5">
                        <Camera className="w-3.5 h-3.5 text-blue-600" />
                        Фотофиксация погрузки
                      </span>
                      <span className="inline-flex items-center gap-1 text-[10px] font-semibold text-emerald-700 bg-emerald-50 border border-emerald-200 px-2 py-0.5 rounded-md">
                        <CheckCircle2 className="w-3 h-3 text-emerald-600" />
                        Фото получено
                      </span>
                    </div>

                    <div className="flex items-center gap-3 pt-0.5">
                      <img
                        src={activeSlot.photoUrl}
                        alt="Фото погрузки в кузов"
                        className="w-16 h-12 object-cover rounded-lg border border-slate-200 shadow-xs shrink-0"
                      />

                      <div className="flex-1 min-w-0">
                        <div className="text-[11px] text-slate-500 truncate">
                          Погрузка выполнена водителем
                        </div>
                        <button
                          type="button"
                          onClick={() => onPreviewPhoto?.(activeSlot.photoUrl!)}
                          className="mt-1 inline-flex items-center gap-1 text-[11px] font-semibold text-blue-600 hover:text-blue-700 transition-colors"
                        >
                          <ImageIcon className="w-3 h-3" />
                          <span>Открыть фотоотчет водителя</span>
                        </button>
                      </div>
                    </div>
                  </div>
                  ) : (
                    <p className="text-slate-500">Фото погрузки появится, когда водитель примет груз.</p>
                  )}

                  {/* Relocate Action */}
                  {onSwapSlots && (
                  <div className="pt-1 border-t border-slate-100">
                    {!isRelocating ? (
                      <button
                        onClick={() => setIsRelocating(true)}
                        className="w-full py-2 px-3 bg-slate-50 hover:bg-slate-100 text-slate-700 text-xs font-semibold rounded-xl border border-slate-200 flex items-center justify-center gap-2 transition-colors"
                      >
                        <ArrowRightLeft className="w-3.5 h-3.5 text-blue-600" />
                        <span>Пересадить груз в другой слот</span>
                      </button>
                    ) : (
                      <div className="p-3 bg-slate-50 rounded-xl space-y-2 border border-slate-200">
                        <div className="text-xs font-semibold text-slate-800">
                          Выберите целевой слот:
                        </div>
                        <div className="flex items-center gap-2">
                          <select
                            value={targetRelocateSlot}
                            onChange={(e) => setTargetRelocateSlot(e.target.value as SlotCode)}
                            className="flex-1 bg-white border border-slate-200 text-xs rounded-lg px-2.5 py-1.5 font-mono outline-none"
                          >
                            {(['A1', 'A2', 'B1', 'B2', 'C1', 'C2'] as SlotCode[])
                              .filter((c) => c !== activeSlot.slotCode)
                              .map((c) => (
                                <option key={c} value={c}>
                                  Слот {c} ({slotMap.get(c)?.status === 'available' ? 'Свободен' : 'Занят'})
                                </option>
                              ))}
                          </select>

                          <button
                            onClick={handleExecuteRelocate}
                            className="px-3 py-1.5 bg-blue-600 text-white font-semibold text-xs rounded-lg hover:bg-blue-700"
                          >
                            Готово
                          </button>
                          <button
                            onClick={() => setIsRelocating(false)}
                            className="p-1.5 bg-white text-slate-400 hover:text-slate-600 rounded-lg border border-slate-200"
                          >
                            <X className="w-3.5 h-3.5" />
                          </button>
                        </div>
                      </div>
                    )}
                  </div>
                  )}
                </div>
              ) : (
                /* Available slot */
                <div className="space-y-3">
                  <p className="text-xs text-slate-500">
                    Ячейка свободна для назначения заказа.
                  </p>

                  {!isAddingPhoneOrder ? (
                    <button
                      onClick={() => setIsAddingPhoneOrder(true)}
                      className="w-full py-2.5 px-3 bg-blue-600 hover:bg-blue-700 text-white text-xs font-semibold rounded-xl flex items-center justify-center gap-2 transition-colors shadow-xs"
                    >
                      <PlusCircle className="w-3.5 h-3.5" />
                      <span>+ Добавить заявку от цеха</span>
                    </button>
                  ) : (
                    <div className="p-3 bg-slate-50 rounded-xl border border-slate-200 space-y-2.5 text-xs">
                      <div>
                        <label className="text-[10px] text-slate-400 font-semibold uppercase">Цех:</label>
                        <input
                          type="text"
                          value={phoneOrderWorkshop}
                          onChange={(e) => setPhoneOrderWorkshop(e.target.value)}
                          className="w-full px-2 py-1 bg-white border border-slate-200 rounded-lg text-xs"
                        />
                      </div>

                      <div>
                        <label className="text-[10px] text-slate-400 font-semibold uppercase">Телефон:</label>
                        <input
                          type="text"
                          value={phoneOrderPhone}
                          onChange={(e) => setPhoneOrderPhone(e.target.value)}
                          className="w-full px-2 py-1 bg-white border border-slate-200 rounded-lg text-xs font-mono"
                        />
                      </div>

                      <div className="grid grid-cols-2 gap-2">
                        <div>
                          <label className="text-[10px] text-slate-400 font-semibold uppercase">Кол-во:</label>
                          <input
                            type="number"
                            min={1}
                            max={PER_SLOT[phoneOrderUnitType]}
                            value={phoneOrderBags}
                            onChange={(e) => setPhoneOrderBags(Number(e.target.value) || 1)}
                            className="w-full px-2 py-1 bg-white border border-slate-200 rounded-lg text-xs font-mono"
                          />
                        </div>
                        <div>
                          <label className="text-[10px] text-slate-400 font-semibold uppercase">Тип тары:</label>
                          <select
                            value={phoneOrderUnitType}
                            onChange={(e) => setPhoneOrderUnitType(e.target.value as UnitType)}
                            className="w-full px-2 py-1 bg-white border border-slate-200 rounded-lg text-xs"
                          >
                            <option value="bags">Баулы</option>
                            <option value="boxes">Коробки WB</option>
                            <option value="rolls">Рулоны</option>
                          </select>
                        </div>
                      </div>

                      <div className="flex items-center gap-2 pt-1">
                        <button
                          onClick={handleExecutePhoneOrder}
                          disabled={isSaving || !phoneOrderWorkshop.trim()}
                          className="flex-1 py-1.5 bg-blue-600 text-white font-semibold rounded-lg hover:bg-blue-700 shadow-xs disabled:opacity-50"
                        >
                          Сохранить
                        </button>
                        <button
                          onClick={() => setIsAddingPhoneOrder(false)}
                          className="px-2.5 py-1.5 bg-white border border-slate-200 text-slate-600 rounded-lg hover:bg-slate-50"
                        >
                          Отмена
                        </button>
                      </div>
                    </div>
                  )}
                </div>
              )}
            </div>
          ) : (
            <div className="p-6 text-center bg-white rounded-2xl border border-slate-200 text-slate-400 text-xs">
              Выберите ячейку на схеме
            </div>
          )}
        </div>
      </div>
    </div>
  );
};
