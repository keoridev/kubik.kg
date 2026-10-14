import 'package:equatable/equatable.dart';

class PickupLocation extends Equatable {
  final String id;
  final String name;
  final String addressHint;
  final String district;
  final int estimatedPickupMinutes;
  final int activeWorkshopsCount;

  const PickupLocation({
    required this.id,
    required this.name,
    required this.addressHint,
    required this.district,
    required this.estimatedPickupMinutes,
    required this.activeWorkshopsCount,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        addressHint,
        district,
        estimatedPickupMinutes,
        activeWorkshopsCount,
      ];
}
