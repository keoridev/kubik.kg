import 'package:equatable/equatable.dart';

class BatchTrip extends Equatable {
  final String id;
  final String originCorridor;
  final String destinationHub;
  final String departureTime;
  final String driverName;
  final double driverRating;
  final String truckModel;
  final int totalSlots;
  final int occupiedSlots;
  final int baseSlotPriceSom;

  const BatchTrip({
    required this.id,
    required this.originCorridor,
    required this.destinationHub,
    required this.departureTime,
    required this.driverName,
    required this.driverRating,
    required this.truckModel,
    this.totalSlots = 6,
    required this.occupiedSlots,
    this.baseSlotPriceSom = 450,
  });

  int get availableSlots => totalSlots - occupiedSlots;
  bool get isFull => availableSlots <= 0;
  double get occupancyRate => totalSlots > 0 ? occupiedSlots / totalSlots : 0.0;

  BatchTrip copyWith({
    String? id,
    String? originCorridor,
    String? destinationHub,
    String? departureTime,
    String? driverName,
    double? driverRating,
    String? truckModel,
    int? totalSlots,
    int? occupiedSlots,
    int? baseSlotPriceSom,
  }) {
    return BatchTrip(
      id: id ?? this.id,
      originCorridor: originCorridor ?? this.originCorridor,
      destinationHub: destinationHub ?? this.destinationHub,
      departureTime: departureTime ?? this.departureTime,
      driverName: driverName ?? this.driverName,
      driverRating: driverRating ?? this.driverRating,
      truckModel: truckModel ?? this.truckModel,
      totalSlots: totalSlots ?? this.totalSlots,
      occupiedSlots: occupiedSlots ?? this.occupiedSlots,
      baseSlotPriceSom: baseSlotPriceSom ?? this.baseSlotPriceSom,
    );
  }

  @override
  List<Object?> get props => [
        id,
        originCorridor,
        destinationHub,
        departureTime,
        driverName,
        driverRating,
        truckModel,
        totalSlots,
        occupiedSlots,
        baseSlotPriceSom,
      ];
}
