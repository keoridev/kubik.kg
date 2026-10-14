import 'package:equatable/equatable.dart';

enum CargoSlotStatus {
  occupied,
  available,
  selected,
}

enum CargoSlotPosition {
  frontCabin, // A1, A2
  center,     // B1, B2
  rearDoors,  // C1, C2 (LIFO priority)
}

class CargoSlot extends Equatable {
  final String id; // A1, A2, B1, B2, C1, C2
  final CargoSlotStatus status;
  final CargoSlotPosition position;
  final int basePriceSom;
  final String? occupiedBy;
  final String dimensions;
  final int maxWeightKg;

  const CargoSlot({
    required this.id,
    required this.status,
    required this.position,
    required this.basePriceSom,
    this.occupiedBy,
    this.dimensions = '1.0 × 0.8 × 1.2 м',
    this.maxWeightKg = 250,
  });

  bool get isOccupied => status == CargoSlotStatus.occupied;
  bool get isAvailable => status == CargoSlotStatus.available;
  bool get isSelected => status == CargoSlotStatus.selected;
  bool get isLifoPriority => position == CargoSlotPosition.rearDoors;

  CargoSlot copyWith({
    String? id,
    CargoSlotStatus? status,
    CargoSlotPosition? position,
    int? basePriceSom,
    String? occupiedBy,
    String? dimensions,
    int? maxWeightKg,
  }) {
    return CargoSlot(
      id: id ?? this.id,
      status: status ?? this.status,
      position: position ?? this.position,
      basePriceSom: basePriceSom ?? this.basePriceSom,
      occupiedBy: occupiedBy ?? this.occupiedBy,
      dimensions: dimensions ?? this.dimensions,
      maxWeightKg: maxWeightKg ?? this.maxWeightKg,
    );
  }

  @override
  List<Object?> get props => [
        id,
        status,
        position,
        basePriceSom,
        occupiedBy,
        dimensions,
        maxWeightKg,
      ];
}
