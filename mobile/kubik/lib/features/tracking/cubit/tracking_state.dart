import 'package:equatable/equatable.dart';
import '../models/active_delivery.dart';

class TrackingState extends Equatable {
  final List<ActiveDelivery> activeDeliveries;
  final ActiveDelivery? selectedDelivery;

  const TrackingState({
    required this.activeDeliveries,
    this.selectedDelivery,
  });

  bool get hasActiveDeliveries => activeDeliveries.isNotEmpty;

  TrackingState copyWith({
    List<ActiveDelivery>? activeDeliveries,
    ActiveDelivery? selectedDelivery,
  }) {
    return TrackingState(
      activeDeliveries: activeDeliveries ?? this.activeDeliveries,
      selectedDelivery: selectedDelivery ?? this.selectedDelivery,
    );
  }

  @override
  List<Object?> get props => [activeDeliveries, selectedDelivery];
}
