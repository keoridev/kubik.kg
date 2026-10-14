import 'package:kubik/features/booking/models/pickup_location.dart';
import 'package:kubik/features/booking/models/destination_hub.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'JolCargo';
  static const String appSubtitle = 'CargoPool KG • Сборные рейсы Porter';
  static const String currency = 'сом';

  // Economy constants
  static const int singleSlotPriceKgs = 450;
  static const int fullPorterPriceKgs = 1300;
  static const int maxSlotsPerPorter = 6;

  // Real Bishkek Sewing Districts (Точки забора)
  static const List<PickupLocation> pickupLocations = [
    PickupLocation(
      id: 'vostok_5',
      name: 'Восток-5',
      addressHint: 'ул. Мамбетова / Кирпичный пер., район цехов',
      district: 'Свердловский район',
      estimatedPickupMinutes: 15,
      activeWorkshopsCount: 42,
    ),
    PickupLocation(
      id: 'tec_area',
      name: 'Район ТЭЦ',
      addressHint: 'ул. Шабдан Баатыра / ул. Чүй (промзона)',
      district: 'Свердловский район',
      estimatedPickupMinutes: 20,
      activeWorkshopsCount: 68,
    ),
    PickupLocation(
      id: 'tunguch',
      name: 'мкр. Тунгуч',
      addressHint: 'ул. Анкара (Горького) / ул. 7 Апреля',
      district: 'Октябрьский район',
      estimatedPickupMinutes: 25,
      activeWorkshopsCount: 35,
    ),
    PickupLocation(
      id: 'alamedin_1',
      name: 'Аламедин-1',
      addressHint: 'ул. Салиева / ул. Кольбаева, швейный кластер',
      district: 'Свердловский район',
      estimatedPickupMinutes: 20,
      activeWorkshopsCount: 51,
    ),
    PickupLocation(
      id: 'ak_orgo',
      name: 'ж/м Ак-Орго',
      addressHint: 'ул. Ашар / ул. Гагарина (жилмассив)',
      district: 'Ленинский район',
      estimatedPickupMinutes: 30,
      activeWorkshopsCount: 29,
    ),
    PickupLocation(
      id: 'kyzyl_asker',
      name: 'Кызыл-Аскер',
      addressHint: 'пр. Дэн Сяопина / ул. Месароша',
      district: 'Первомайский район',
      estimatedPickupMinutes: 25,
      activeWorkshopsCount: 38,
    ),
  ];

  // Destination Hubs (Хабы назначения)
  static const List<DestinationHub> destinationHubs = [
    DestinationHub(
      id: 'wb_abakan',
      name: 'СЦ Wildberries (ул. Абаканская, 121)',
      shortName: 'СЦ Wildberries',
      address: 'г. Бишкек, ул. Абаканская, 121 (Военно-Антоновка)',
      hubType: HubType.marketplace,
      operatingHours: 'Круглосуточно (24/7)',
      cutoffTime: 'Прием до 21:00',
    ),
    DestinationHub(
      id: 'dordoi',
      name: 'Рынок Дордой',
      shortName: 'Дордой (Север)',
      address: 'Объездная трасса, Северная стоянка, Проход "Европа / Кожа"',
      hubType: HubType.market,
      operatingHours: '06:00 – 16:00',
      cutoffTime: 'Рейсы каждые 2 часа',
    ),
    DestinationHub(
      id: 'madina',
      name: 'Рынок Мадина (ткани)',
      shortName: 'Мадина Ткани',
      address: 'ул. Менделеева / просп. Чуй',
      hubType: HubType.market,
      operatingHours: '08:00 – 17:00',
      cutoffTime: 'Погрузка фурнитуры и тканей',
    ),
    DestinationHub(
      id: 'cargo_alfa',
      name: 'Карго "Альфа"',
      shortName: 'Карго Альфа (РФ/РК)',
      address: 'ул. Матросова, 1А / ул. Горького',
      hubType: HubType.cargoHub,
      operatingHours: '09:00 – 19:00',
      cutoffTime: 'Отправка фур в 20:00',
    ),
  ];

  // Cargo Types
  static const List<String> cargoTypes = [
    'Баулы с одеждой (Wildberries/Ozon)',
    'Коробки стандарт WB (60×40×40)',
    'Рулоны / тюки ткани (с Мадины)',
    'Фурнитура и упаковка',
  ];
}
