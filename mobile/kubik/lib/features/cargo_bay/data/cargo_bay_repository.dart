import 'package:flutter/foundation.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';
import '../models/cargo_slot.dart';

class CargoBayRepository {
  final JolCargoApiClient apiClient;
  final DataSourceMode Function() getMode;
  final bool Function() getAutoFallback;

  CargoBayRepository({
    required this.apiClient,
    required this.getMode,
    required this.getAutoFallback,
  });

  static const List<CargoSlot> defaultMockSlots = [
    CargoSlot(
      id: 'A1',
      status: CargoSlotStatus.occupied,
      position: CargoSlotPosition.frontCabin,
      basePriceSom: 450,
      occupiedBy: 'Цех Айпери • ТЭЦ',
    ),
    CargoSlot(
      id: 'A2',
      status: CargoSlotStatus.occupied,
      position: CargoSlotPosition.frontCabin,
      basePriceSom: 450,
      occupiedBy: 'Цех Айпери • ТЭЦ',
    ),
    CargoSlot(
      id: 'B1',
      status: CargoSlotStatus.available,
      position: CargoSlotPosition.center,
      basePriceSom: 450,
    ),
    CargoSlot(
      id: 'B2',
      status: CargoSlotStatus.available,
      position: CargoSlotPosition.center,
      basePriceSom: 450,
    ),
    CargoSlot(
      id: 'C1',
      status: CargoSlotStatus.available,
      position: CargoSlotPosition.rearDoors,
      basePriceSom: 500,
    ),
    CargoSlot(
      id: 'C2',
      status: CargoSlotStatus.available,
      position: CargoSlotPosition.rearDoors,
      basePriceSom: 500,
    ),
  ];

  Future<List<CargoSlot>> getSlotsForTrip(String tripId) async {
    final mode = getMode();
    if (mode == DataSourceMode.mock) {
      return defaultMockSlots;
    }

    try {
      final data = await apiClient.getTripSlots(tripId);
      final rawSlots = data['slots'];
      if (rawSlots is List && rawSlots.isNotEmpty) {
        return rawSlots.map((raw) {
          final slotCode = raw['slot_code']?.toString() ?? 'A1';
          final statusStr = raw['status']?.toString().toLowerCase() ?? 'available';
          final basePrice = (raw['base_price_som'] as num?)?.toInt() ?? 450;
          final occupiedBy = raw['occupied_by_workshop']?.toString();

          CargoSlotPosition pos;
          if (slotCode.startsWith('A')) {
            pos = CargoSlotPosition.frontCabin;
          } else if (slotCode.startsWith('B')) {
            pos = CargoSlotPosition.center;
          } else {
            pos = CargoSlotPosition.rearDoors;
          }

          CargoSlotStatus status;
          if (statusStr == 'occupied' || statusStr == 'reserved') {
            status = CargoSlotStatus.occupied;
          } else {
            status = CargoSlotStatus.available;
          }

          return CargoSlot(
            id: slotCode,
            status: status,
            position: pos,
            basePriceSom: basePrice,
            occupiedBy: occupiedBy,
          );
        }).toList();
      }

      return defaultMockSlots;
    } catch (e) {
      debugPrint('Backend fetch slots failed: $e');
      if (getAutoFallback()) {
        return defaultMockSlots;
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> submitBooking({
    required String tripId,
    required List<String> slotCodes,
    required String unitType,
    required int unitsCount,
    required String workshopName,
    String? pickupAddress,
  }) async {
    final mode = getMode();
    if (mode == DataSourceMode.mock) {
      // Mock static order
      return {
        'booking_id': 'MOCK-BOOK-${DateTime.now().millisecondsSinceEpoch % 10000}',
        'trip_id': tripId,
        'workshop_name': workshopName,
        'selected_slot_codes': slotCodes,
        'total_price_som': slotCodes.length * 450 - (slotCodes.length > 1 ? 50 : 0),
        'saved_som': 450,
        'full_porter_comparison_som': 1300,
        'qr_code_hash': 'ELQR-MOCK-${DateTime.now().millisecondsSinceEpoch}',
        'pin_code': '4829',
        'payment_status': 'escrow_held',
        'order_status': 'booked',
        'is_mock': true,
      };
    }

    try {
      final res = await apiClient.createBooking(
        tripId: tripId,
        slotCodes: slotCodes,
        unitType: unitType,
        unitsCount: unitsCount,
        workshopName: workshopName,
        pickupAddress: pickupAddress,
      );
      return {...res, 'is_mock': false};
    } catch (e) {
      debugPrint('Backend create booking failed: $e');
      if (getAutoFallback()) {
        return {
          'booking_id': 'FALLBACK-${DateTime.now().millisecondsSinceEpoch % 10000}',
          'trip_id': tripId,
          'workshop_name': workshopName,
          'selected_slot_codes': slotCodes,
          'total_price_som': slotCodes.length * 450,
          'saved_som': 450,
          'qr_code_hash': 'ELQR-FALLBACK-${DateTime.now().millisecondsSinceEpoch}',
          'pin_code': '4829',
          'payment_status': 'escrow_held',
          'order_status': 'booked',
          'is_mock': true,
          'fallback_reason': e.toString(),
        };
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> driverCheckin({
    required String qrOrPin,
    String? photoUrl,
  }) async {
    final mode = getMode();
    if (mode == DataSourceMode.mock) {
      return {
        'status': 'success',
        'order_status': 'loaded_on_board',
        'qr_code_hash': qrOrPin,
        'is_mock': true,
      };
    }

    try {
      final res = await apiClient.driverCheckin(qrOrPin: qrOrPin, photoUrl: photoUrl);
      return {...res, 'is_mock': false};
    } catch (e) {
      debugPrint('Backend driver checkin failed: $e');
      if (getAutoFallback()) {
        return {
          'status': 'fallback_success',
          'order_status': 'loaded_on_board',
          'qr_code_hash': qrOrPin,
          'is_mock': true,
        };
      }
      rethrow;
    }
  }
}
