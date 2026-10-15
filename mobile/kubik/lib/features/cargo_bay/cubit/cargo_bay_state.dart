import 'package:equatable/equatable.dart';
import 'package:kubik/features/cargo_bay/models/cargo_slot.dart';
import 'package:kubik/features/cargo_bay/models/cargo_unit_type.dart';
import 'package:kubik/features/corridors/models/batch_trip.dart';

class CargoBayState extends Equatable {
  final BatchTrip batchTrip;
  final CargoUnitType unitType;
  final List<CargoSlot> slots;
  final List<String> selectedSlotIds;
  final int wholePorterPriceSom;
  final int cargoCount;
  final bool driverAssistance;
  final int driverAssistancePriceSom;

  const CargoBayState({
    required this.batchTrip,
    required this.unitType,
    required this.slots,
    required this.selectedSlotIds,
    this.wholePorterPriceSom = 1300,
    this.cargoCount = 4,
    this.driverAssistance = false,
    this.driverAssistancePriceSom = 150,
  });

  int get selectedSlotsCount => selectedSlotIds.length;
  bool get hasSelection => selectedSlotIds.isNotEmpty;

  // Volume in cubic meters
  double get totalVolumeM3 => selectedSlotsCount * unitType.volumePerSlotM3;

  // Total capacity in chosen units (e.g. up to 4 bags, 8 bags, etc.)
  int get totalUnitsCount => selectedSlotsCount * unitType.unitsPerSlot;

  String get cargoCountLabel {
    final count = cargoCount;
    switch (unitType) {
      case CargoUnitType.bags:
        return '$count ${_pluralize(count, 'мешок', 'мешка', 'мешков')}';
      case CargoUnitType.boxes:
        return '$count ${_pluralize(count, 'коробка', 'коробки', 'коробок')}';
      case CargoUnitType.rolls:
        return '$count ${_pluralize(count, 'рулон', 'рулона', 'рулонов')}';
    }
  }

  static String _pluralize(int n, String one, String twoToFour, String many) {
    final mod10 = n % 10;
    final mod100 = n % 100;
    if (mod100 >= 11 && mod100 <= 19) return many;
    if (mod10 == 1) return one;
    if (mod10 >= 2 && mod10 <= 4) return twoToFour;
    return many;
  }

  String get slotsSummaryLabel {
    final count = selectedSlotsCount;
    if (count == 0) return 'Выберите количество или слоты';
    final word = count == 1 ? 'место' : (count < 5 ? 'места' : 'мест');
    return 'Ваш груз займет $count $word из 6 в кузове';
  }

  // Dynamic pricing calculation:
  // 1st slot: full base price (450)
  // 2nd slot: base price - 50 som (400)
  // 3rd slot: base price - 100 som (350)
  // Optional driver loading assistance (+150 som)
  int get totalCalculatedPriceSom {
    if (selectedSlotIds.isEmpty) return 0;

    int total = 0;
    for (int i = 0; i < selectedSlotIds.length; i++) {
      final slotId = selectedSlotIds[i];
      final slot = slots.firstWhere((s) => s.id == slotId, orElse: () => slots.first);
      int discount = 0;
      if (i == 1) discount = 50;
      if (i >= 2) discount = 100;

      final price = (slot.basePriceSom - discount).clamp(200, 1000);
      total += price;
    }
    if (driverAssistance) {
      total += driverAssistancePriceSom;
    }
    return total;
  }

  // Savings compared to booking entire porter (1300 som)
  int get savedSom {
    if (selectedSlotsCount == 0) return 0;
    final diff = wholePorterPriceSom - totalCalculatedPriceSom;
    return diff > 0 ? diff : 0;
  }

  int get savingsPercent {
    if (selectedSlotsCount == 0 || wholePorterPriceSom == 0) return 0;
    return ((savedSom / wholePorterPriceSom) * 100).round().clamp(0, 99);
  }

  CargoBayState copyWith({
    BatchTrip? batchTrip,
    CargoUnitType? unitType,
    List<CargoSlot>? slots,
    List<String>? selectedSlotIds,
    int? wholePorterPriceSom,
    int? cargoCount,
    bool? driverAssistance,
    int? driverAssistancePriceSom,
  }) {
    return CargoBayState(
      batchTrip: batchTrip ?? this.batchTrip,
      unitType: unitType ?? this.unitType,
      slots: slots ?? this.slots,
      selectedSlotIds: selectedSlotIds ?? this.selectedSlotIds,
      wholePorterPriceSom: wholePorterPriceSom ?? this.wholePorterPriceSom,
      cargoCount: cargoCount ?? this.cargoCount,
      driverAssistance: driverAssistance ?? this.driverAssistance,
      driverAssistancePriceSom: driverAssistancePriceSom ?? this.driverAssistancePriceSom,
    );
  }

  @override
  List<Object?> get props => [
        batchTrip,
        unitType,
        slots,
        selectedSlotIds,
        wholePorterPriceSom,
        cargoCount,
        driverAssistance,
        driverAssistancePriceSom,
      ];
}
