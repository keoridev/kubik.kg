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

  const CargoBayState({
    required this.batchTrip,
    required this.unitType,
    required this.slots,
    required this.selectedSlotIds,
    this.wholePorterPriceSom = 1300,
  });

  int get selectedSlotsCount => selectedSlotIds.length;
  bool get hasSelection => selectedSlotIds.isNotEmpty;

  // Volume in cubic meters
  double get totalVolumeM3 => selectedSlotsCount * unitType.volumePerSlotM3;

  // Total capacity in chosen units (e.g. up to 4 bags, 8 bags, etc.)
  int get totalUnitsCount => selectedSlotsCount * unitType.unitsPerSlot;

  // Dynamic pricing calculation:
  // 1st slot: full base price
  // 2nd slot: base price - 50 som
  // 3rd slot: base price - 100 som
  int get totalCalculatedPriceSom {
    if (selectedSlotIds.isEmpty) return 0;

    int total = 0;
    for (int i = 0; i < selectedSlotIds.length; i++) {
      final slotId = selectedSlotIds[i];
      final slot = slots.firstWhere((s) => s.id == slotId);
      int discount = 0;
      if (i == 1) discount = 50;
      if (i >= 2) discount = 100;

      final price = (slot.basePriceSom - discount).clamp(200, 1000);
      total += price;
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
  }) {
    return CargoBayState(
      batchTrip: batchTrip ?? this.batchTrip,
      unitType: unitType ?? this.unitType,
      slots: slots ?? this.slots,
      selectedSlotIds: selectedSlotIds ?? this.selectedSlotIds,
      wholePorterPriceSom: wholePorterPriceSom ?? this.wholePorterPriceSom,
    );
  }

  @override
  List<Object?> get props => [
        batchTrip,
        unitType,
        slots,
        selectedSlotIds,
        wholePorterPriceSom,
      ];
}
