import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kubik/features/cargo_bay/models/cargo_slot.dart';
import 'package:kubik/features/cargo_bay/models/cargo_unit_type.dart';
import 'package:kubik/features/corridors/models/batch_trip.dart';
import 'package:kubik/features/cargo_bay/cubit/cargo_bay_state.dart';
import '../data/cargo_bay_repository.dart';

class CargoBayCubit extends Cubit<CargoBayState> {
  final CargoBayRepository? repository;

  CargoBayCubit([BatchTrip? initialTrip, this.repository]) : super(_buildInitialState(initialTrip)) {
    if (repository != null) {
      loadSlots();
    }
  }

  static CargoBayState _buildInitialState([BatchTrip? trip]) {
    final defaultTrip = trip ??
        const BatchTrip(
          id: 'BATCH-402',
          originCorridor: 'Восток-5 ➔ ТЭЦ ➔ Аламедин-1',
          destinationHub: 'СЦ Wildberries (ул. Абаканская, 121)',
          departureTime: '14:30',
          driverName: 'Азамат К.',
          driverRating: 4.9,
          truckModel: 'Hyundai Porter • 01KG 774 AB',
          totalSlots: 6,
          occupiedSlots: 2,
          baseSlotPriceSom: 450,
        );

    final initialSlots = List<CargoSlot>.from(CargoBayRepository.defaultMockSlots);

    return CargoBayState(
      batchTrip: defaultTrip,
      unitType: CargoUnitType.bags,
      slots: initialSlots,
      selectedSlotIds: const ['B1'], // Default 1 slot preselected for easy preview
    );
  }

  Future<void> loadSlots() async {
    if (repository == null) return;
    try {
      final fetchedSlots = await repository!.getSlotsForTrip(state.batchTrip.id);
      // Retain selection if valid
      final validSelected = state.selectedSlotIds.where((id) {
        final slot = fetchedSlots.firstWhere((s) => s.id == id, orElse: () => fetchedSlots.first);
        return !slot.isOccupied;
      }).toList();

      final updatedSlots = fetchedSlots.map((s) {
        if (validSelected.contains(s.id)) {
          return s.copyWith(status: CargoSlotStatus.selected);
        }
        return s;
      }).toList();

      emit(state.copyWith(
        slots: updatedSlots,
        selectedSlotIds: validSelected,
      ));
    } catch (_) {
      // Fallback already handled inside repository
    }
  }

  void updateBatchTrip(BatchTrip trip) {
    emit(state.copyWith(batchTrip: trip));
    loadSlots();
  }

  void selectUnitType(CargoUnitType type) {
    final count = state.selectedSlotsCount > 0
        ? (state.selectedSlotsCount * type.unitsPerSlot)
        : type.unitsPerSlot;
    emit(state.copyWith(
      unitType: type,
      cargoCount: count,
    ));
    _syncSlotsForCargoCount(count, type: type);
  }

  void incrementCargo() {
    final maxUnits = 6 * state.unitType.unitsPerSlot;
    if (state.cargoCount >= maxUnits) return;
    setCargoCount(state.cargoCount + 1);
  }

  void decrementCargo() {
    if (state.cargoCount <= 1) return;
    setCargoCount(state.cargoCount - 1);
  }

  void setCargoCount(int count) {
    final clamped = count.clamp(1, 6 * state.unitType.unitsPerSlot);
    _syncSlotsForCargoCount(clamped);
  }

  void _syncSlotsForCargoCount(int count, {CargoUnitType? type}) {
    final currentUnitType = type ?? state.unitType;
    final slotsNeeded = (count / currentUnitType.unitsPerSlot).ceil().clamp(1, 6);

    // Pick slots that are not occupied
    final availableSlots = state.slots.where((s) => !s.isOccupied).map((s) => s.id).toList();
    final newSelected = availableSlots.take(slotsNeeded).toList();

    final updatedSlots = state.slots.map((s) {
      if (s.isOccupied) return s;
      if (newSelected.contains(s.id)) {
        return s.copyWith(status: CargoSlotStatus.selected);
      } else {
        return s.copyWith(status: CargoSlotStatus.available);
      }
    }).toList();

    emit(state.copyWith(
      cargoCount: count,
      slots: updatedSlots,
      selectedSlotIds: newSelected,
    ));
  }

  void toggleSlot(String slotId) {
    final slot = state.slots.firstWhere((s) => s.id == slotId);
    if (slot.isOccupied) return;

    final currentSelected = List<String>.from(state.selectedSlotIds);
    if (currentSelected.contains(slotId)) {
      if (currentSelected.length > 1) {
        currentSelected.remove(slotId);
      }
    } else {
      currentSelected.add(slotId);
    }

    final updatedSlots = state.slots.map((s) {
      if (s.isOccupied) return s;
      if (currentSelected.contains(s.id)) {
        return s.copyWith(status: CargoSlotStatus.selected);
      } else {
        return s.copyWith(status: CargoSlotStatus.available);
      }
    }).toList();

    // Sync cargo count to match selected slots
    final newCount = (currentSelected.length * state.unitType.unitsPerSlot).clamp(1, 24);

    emit(state.copyWith(
      slots: updatedSlots,
      selectedSlotIds: currentSelected,
      cargoCount: newCount,
    ));
  }

  void toggleDriverAssistance(bool enabled) {
    emit(state.copyWith(driverAssistance: enabled));
  }

  void resetSelection() {
    final updatedSlots = state.slots.map((s) {
      if (s.isOccupied) return s;
      return s.copyWith(status: CargoSlotStatus.available);
    }).toList();

    emit(state.copyWith(
      slots: updatedSlots,
      selectedSlotIds: const [],
      cargoCount: 0,
    ));
  }
}
