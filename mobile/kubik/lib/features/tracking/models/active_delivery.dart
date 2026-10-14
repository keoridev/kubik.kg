import 'package:equatable/equatable.dart';

import '../../booking/models/booking_order.dart';

class RouteCheckpoint extends Equatable {
  final String title;
  final String subtitle;
  final String time;
  final bool isCompleted;
  final bool isCurrent;

  const RouteCheckpoint({
    required this.title,
    required this.subtitle,
    required this.time,
    this.isCompleted = false,
    this.isCurrent = false,
  });

  @override
  List<Object?> get props => [title, subtitle, time, isCompleted, isCurrent];
}

class ActiveDelivery extends Equatable {
  final BookingOrder order;
  final String currentStatusText;
  final int currentStepIndex;
  final List<RouteCheckpoint> routeCheckpoints;
  final String driverLocationDescription;
  final double progressPercent;

  const ActiveDelivery({
    required this.order,
    required this.currentStatusText,
    required this.currentStepIndex,
    required this.routeCheckpoints,
    required this.driverLocationDescription,
    required this.progressPercent,
  });

  ActiveDelivery copyWith({
    BookingOrder? order,
    String? currentStatusText,
    int? currentStepIndex,
    List<RouteCheckpoint>? routeCheckpoints,
    String? driverLocationDescription,
    double? progressPercent,
  }) {
    return ActiveDelivery(
      order: order ?? this.order,
      currentStatusText: currentStatusText ?? this.currentStatusText,
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
      routeCheckpoints: routeCheckpoints ?? this.routeCheckpoints,
      driverLocationDescription: driverLocationDescription ?? this.driverLocationDescription,
      progressPercent: progressPercent ?? this.progressPercent,
    );
  }

  @override
  List<Object?> get props => [
        order,
        currentStatusText,
        currentStepIndex,
        routeCheckpoints,
        driverLocationDescription,
        progressPercent,
      ];
}
