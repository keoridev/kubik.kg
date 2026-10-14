import 'package:equatable/equatable.dart';

enum SlotStatus { available, occupied, selected }

class PorterSlot extends Equatable {
  final int slotNumber;
  final SlotStatus status;
  final String dimensions;
  final int maxWeightKg;
  final String? occupiedByLabel;

  const PorterSlot({
    required this.slotNumber,
    required this.status,
    this.dimensions = '1.0 × 0.8 × 1.2 м',
    this.maxWeightKg = 250,
    this.occupiedByLabel,
  });

  bool get isAvailable => status == SlotStatus.available;
  bool get isOccupied => status == SlotStatus.occupied;
  bool get isSelected => status == SlotStatus.selected;

  PorterSlot copyWith({
    int? slotNumber,
    SlotStatus? status,
    String? dimensions,
    int? maxWeightKg,
    String? occupiedByLabel,
  }) {
    return PorterSlot(
      slotNumber: slotNumber ?? this.slotNumber,
      status: status ?? this.status,
      dimensions: dimensions ?? this.dimensions,
      maxWeightKg: maxWeightKg ?? this.maxWeightKg,
      occupiedByLabel: occupiedByLabel ?? this.occupiedByLabel,
    );
  }

  @override
  List<Object?> get props => [
        slotNumber,
        status,
        dimensions,
        maxWeightKg,
        occupiedByLabel,
      ];
}
