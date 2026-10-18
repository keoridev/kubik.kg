import React from 'react';
import { Factory, MapPin, Phone, Package } from 'lucide-react';

export const WorkshopsView: React.FC = () => {
  const workshops = [
    {
      id: 'ws-1',
      name: 'Цех Айпери',
      owner: 'Айпери Жумабекова',
      phone: '+996 550 123 456',
      district: 'Восток-5',
      address: 'ул. Мамбетова, 24/1',
      landmark: 'Синие ворота за АЗС Bishkek Petroleum',
      specialty: 'Женские платья и блузки для Wildberries',
      typicalVolume: '3-4 баула (150-200 ед./день)',
      monthlySavingsSom: '24 500 сом',
      rating: 4.95,
      wbSellerId: 'WB-KG-88192',
      status: 'active',
    },
    {
      id: 'ws-2',
      name: 'Цех StyleKG',
      owner: 'Азамат Ибраимов',
      phone: '+996 702 334 556',
      district: 'Район ТЭЦ',
      address: 'ул. Чолпон-Атинская, 18',
      landmark: 'Промзона, ворота №3',
      specialty: 'Худи и трикотажные костюмы оверсайз',
      typicalVolume: '6 коробок стандарта WB 60×40',
      monthlySavingsSom: '31 000 сом',
      rating: 4.9,
      wbSellerId: 'WB-KG-55410',
      status: 'active',
    },
    {
      id: 'ws-3',
      name: 'Швейный цех Бермет',
      owner: 'Бермет Кадырова',
      phone: '+996 770 998 877',
      district: 'Аламедин-1',
      address: 'ул. Ауэзова, 1/5',
      landmark: 'Напротив супермаркета Народный',
      specialty: 'Детская одежда и комбинезоны',
      typicalVolume: '4 баула WB',
      monthlySavingsSom: '18 000 сом',
      rating: 4.85,
      wbSellerId: 'WB-KG-32091',
      status: 'active',
    },
    {
      id: 'ws-4',
      name: 'Фабрика Ала-Тоо',
      owner: 'Эркин Токтосунов',
      phone: '+996 505 441 223',
      district: 'Аламедин-1',
      address: 'мкр. Аламедин-1, дом 44',
      landmark: 'ТЦ Чинар с торца',
      specialty: 'Крупнооптовый трикотаж на Дордой',
      typicalVolume: '10-12 баулов (несколько слотов)',
      monthlySavingsSom: '42 000 сом',
      rating: 4.92,
      wbSellerId: 'WB-KG-99214',
      status: 'active',
    },
    {
      id: 'ws-5',
      name: 'Мадина Текстиль Трейд',
      owner: 'Фархад Юсупов',
      phone: '+996 777 665 443',
      district: 'Восток-5',
      address: 'ул. Менделеева, 15',
      landmark: 'Восточный автовокзал',
      specialty: 'Поставки рулонов ткани (футер, кулирка)',
      typicalVolume: '8-15 рулонов на рейс',
      monthlySavingsSom: '38 500 сом',
      rating: 4.98,
      wbSellerId: 'MD-TEXTILE-01',
      status: 'active',
    },
  ];

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h2 className="text-xl font-extrabold text-slate-900 flex items-center gap-2">
            <Factory className="w-6 h-6 text-blue-600" />
            <span>Швейные цеха и селлеры Бишкека</span>
          </h2>
          <p className="text-sm text-slate-500 mt-1">
            Партнерская база цехов: бронирование ячеек кузова, точки сбора груза и WB идентификаторы
          </p>
        </div>

        <button className="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white font-bold text-xs rounded-xl shadow-xs transition-all self-start sm:self-auto shrink-0">
          + Добавить новый цех
        </button>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
        {workshops.map((w) => (
          <div
            key={w.id}
            className="bg-white rounded-2xl border border-slate-200/80 p-5 shadow-soft hover:shadow-soft-lg transition-all space-y-4"
          >
            <div className="flex items-start justify-between">
              <div>
                <span className="text-[11px] font-bold text-blue-700 bg-blue-50 border border-blue-200 px-2.5 py-0.5 rounded-full">
                  {w.district}
                </span>
                <h3 className="text-base font-extrabold text-slate-900 mt-1.5">{w.name}</h3>
                <div className="text-xs text-slate-500">{w.owner}</div>
              </div>

              <div className="text-right">
                <span className="text-xs font-black text-emerald-600 bg-emerald-50 px-2 py-0.5 rounded">
                  ★ {w.rating}
                </span>
                <div className="text-[10px] text-slate-400 mt-1 font-mono">{w.wbSellerId}</div>
              </div>
            </div>

            <div className="space-y-2 text-xs text-slate-600 pt-2 border-t border-slate-100">
              <div className="flex items-start gap-1.5">
                <MapPin className="w-4 h-4 text-slate-400 shrink-0 mt-0.5" />
                <div>
                  <span className="font-semibold text-slate-800">{w.address}</span>
                  <div className="text-[11px] text-slate-500">{w.landmark}</div>
                </div>
              </div>

              <div className="flex items-center gap-1.5">
                <Phone className="w-4 h-4 text-slate-400 shrink-0" />
                <span className="font-mono text-slate-700">{w.phone}</span>
              </div>

              <div className="flex items-start gap-1.5">
                <Package className="w-4 h-4 text-slate-400 shrink-0 mt-0.5" />
                <div>
                  <span className="font-medium text-slate-700">{w.specialty}</span>
                  <div className="text-[11px] text-slate-500">Объем: {w.typicalVolume}</div>
                </div>
              </div>
            </div>

            <div className="p-3 bg-emerald-50/70 rounded-xl border border-emerald-200/60 flex items-center justify-between text-xs">
              <span className="text-emerald-800 font-medium">Экономия в месяц:</span>
              <span className="font-black text-emerald-700">{w.monthlySavingsSom}</span>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
};
