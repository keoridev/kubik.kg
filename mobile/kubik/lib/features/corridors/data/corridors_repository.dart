import 'package:flutter/foundation.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';
import '../models/batch_trip.dart';

class CorridorsRepository {
  final JolCargoApiClient apiClient;
  final DataSourceMode Function() getMode;
  final bool Function() getAutoFallback;

  CorridorsRepository({
    required this.apiClient,
    required this.getMode,
    required this.getAutoFallback,
  });

  static const List<BatchTrip> mockBatches = [
    BatchTrip(
      id: 'BATCH-402',
      originCorridor: 'Восток-5 ➔ ТЭЦ ➔ Аламедин-1',
      destinationHub: 'СЦ Wildberries (ул. Абаканская, 121)',
      departureTime: 'Через 18 мин (14:30)',
      driverName: 'Азамат К.',
      driverRating: 4.9,
      truckModel: 'Hyundai Porter • 01KG 774 AB',
      totalSlots: 6,
      occupiedSlots: 2,
      baseSlotPriceSom: 450,
    ),
    BatchTrip(
      id: 'BATCH-405',
      originCorridor: 'Ак-Орго ➔ Кызыл-Аскер ➔ Запад',
      destinationHub: 'Рынок Дордой',
      departureTime: 'Через 35 мин (14:50)',
      driverName: 'Кайрат О.',
      driverRating: 4.85,
      truckModel: 'Hyundai Porter II • 01KG 903 ABG',
      totalSlots: 6,
      occupiedSlots: 4,
      baseSlotPriceSom: 400,
    ),
    BatchTrip(
      id: 'BATCH-410',
      originCorridor: 'мкр. Тунгуч ➔ Восток-5',
      destinationHub: 'Рынок Мадина',
      departureTime: 'Через 45 мин (15:00)',
      driverName: 'Эрмек Т.',
      driverRating: 4.95,
      truckModel: 'Hyundai Porter • 08KG 345 BB',
      totalSlots: 6,
      occupiedSlots: 3,
      baseSlotPriceSom: 450,
    ),
    BatchTrip(
      id: 'BATCH-415',
      originCorridor: 'ТЭЦ ➔ Чүй ➔ Фучика',
      destinationHub: 'Фулфилмент-центры',
      departureTime: 'Через 55 мин (15:15)',
      driverName: 'Бакыт Н.',
      driverRating: 4.8,
      truckModel: 'Hyundai Porter • 01KG 512 AC',
      totalSlots: 6,
      occupiedSlots: 1,
      baseSlotPriceSom: 450,
    ),
  ];

  Future<List<BatchTrip>> getLiveBatches({String? hubId, String? district}) async {
    final mode = getMode();
    if (mode == DataSourceMode.mock) {
      return _filterMockBatches(hubId);
    }

    try {
      final rawList = await apiClient.getTrips(hubId: hubId, district: district);
      if (rawList.isEmpty) {
        // If backend returned empty list, provide mock or empty
        return _filterMockBatches(hubId);
      }

      return rawList.map((item) {
        final id = item['id']?.toString() ?? 'BATCH-402';
        final corridor = item['corridor_name']?.toString() ?? 'Коридор Бишкек';
        final hub = item['destination_hub']?.toString() ?? 'СЦ Wildberries';
        final depTime = item['departure_time']?.toString() ?? '14:30';
        final driver = item['driver_name']?.toString() ?? 'Водитель Портера';
        final plate = item['truck_plate']?.toString() ?? '01KG 774 AB';
        final total = (item['total_slots'] as num?)?.toInt() ?? 6;
        final occupied = (item['occupied_slots'] as num?)?.toInt() ?? 0;
        final price = (item['full_truck_price_som'] as num?)?.toInt() == 1300
            ? 450
            : (item['base_slot_price_som'] as num?)?.toInt() ?? 450;

        return BatchTrip(
          id: id,
          originCorridor: corridor,
          destinationHub: hub,
          departureTime: 'Выезд: $depTime',
          driverName: driver,
          driverRating: 4.9,
          truckModel: 'Hyundai Porter • $plate',
          totalSlots: total,
          occupiedSlots: occupied,
          baseSlotPriceSom: price,
        );
      }).toList();
    } catch (e) {
      debugPrint('Backend fetch trips failed: $e');
      if (getAutoFallback()) {
        return _filterMockBatches(hubId);
      }
      rethrow;
    }
  }

  List<BatchTrip> _filterMockBatches(String? hubId) {
    if (hubId == null || hubId.isEmpty || hubId == 'all') {
      return mockBatches;
    }
    final normalized = hubId.toLowerCase();
    final filtered = mockBatches.where((b) {
      final dest = b.destinationHub.toLowerCase();
      if (normalized.contains('wb') || normalized.contains('wildberries')) {
        return dest.contains('wildberries') || dest.contains('wb');
      }
      if (normalized.contains('dordoi') || normalized.contains('дордой')) {
        return dest.contains('дордой');
      }
      if (normalized.contains('madina') || normalized.contains('мадина')) {
        return dest.contains('мадина');
      }
      return true;
    }).toList();

    return filtered.isNotEmpty ? filtered : mockBatches;
  }
}
