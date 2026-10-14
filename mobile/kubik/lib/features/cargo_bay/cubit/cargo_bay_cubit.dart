import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kubik/features/cargo_bay/models/cargo_slot.dart';
import 'package:kubik/features/cargo_bay/models/cargo_unit_type.dart';
import 'package:kubik/features/corridors/models/batch_trip.dart';
import 'package:kubik/features/cargo_bay/cubit/cargo_bay_state.dart';

class CargoBayCubit extends Cubit<CargoBayState> {
  CargoBayCubit([BatchTrip? initialTrip]) : super(_buildInitialState(initialTrip));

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

    final initialSlots = [
      // A1, A2 near front cabin: already occupied by "Цех Айпери • ТЭЦ"
      const CargoSlot(
        id: 'A1',
        status: CargoSlotStatus.occupied,
        position: CargoSlotPosition.frontCabin,
        basePriceSom: 450,
        occupiedBy: 'Цех Айпери • ТЭЦ',
      ),
      const CargoSlot(
        id: 'A2',
        status: CargoSlotStatus.occupied,
        position: CargoSlotPosition.frontCabin,
        basePriceSom: 450,
        occupiedBy: 'Цех Айпери • ТЭЦ',
      ),
      // B1, B2 in the center: base price 450 som
      const CargoSlot(
        id: 'B1',
        status: CargoSlotStatus.available,
        position: CargoSlotPosition.center,
        basePriceSom: 450,
      ),
      const CargoSlot(
        id: 'B2',
        status: CargoSlotStatus.available,
        position: CargoSlotPosition.center,
        basePriceSom: 450,
      ),
      // C1, C2 near rear doors: 500 som (LIFO fast unload)
      const CargoSlot(
        id: 'C1',
        status: CargoSlotStatus.available,
        position: CargoSlotPosition.rearDoors,
        basePriceSom: 500,
      ),
      const CargoSlot(
        id: 'C2',
        status: CargoSlotStatus.available,
        position: CargoSlotPosition.rearDoors,
        basePriceSom: 500,
      ),
    ];

    return CargoBayState(
      batchTrip: defaultTrip,
      unitType: CargoUnitType.bags,
      slots: initialSlots,
      selectedSlotIds: const ['B1'], // Default 1 slot preselected for easy preview
    );
  }

  void updateBatchTrip(BatchTrip trip) {
    emit(state.copyWith(batchTrip: trip));
  }

  void selectUnitType(CargoUnitType type) {
    emit(state.copyWith(unitType: type));
  }

  void toggleSlot(String slotId) {
    final slot = state.slots.firstWhere((s) => s.id == slotId);
    if (slot.isOccupied) return;

    final currentSelected = List<String>.from(state.selectedSlotIds);
    if (currentSelected.contains(slotId)) {
      currentSelected.remove(slotId);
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

    emit(state.copyWith(
      slots: updatedSlots,
      selectedSlotIds: currentSelected,
    ));
  }

  void resetSelection() {
    final updatedSlots = state.slots.map((s) {
      if (s.isOccupied) return s;
      return s.copyWith(status: CargoSlotStatus.available);
    }).toList();

    emit(state.copyWith(
      slots: updatedSlots,
      selectedSlotIds: const [],
    ));
  }
}
