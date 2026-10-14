import 'package:equatable/equatable.dart';

enum HubType { marketplace, market, cargoHub }

class DestinationHub extends Equatable {
  final String id;
  final String name;
  final String shortName;
  final String address;
  final HubType hubType;
  final String operatingHours;
  final String cutoffTime;

  const DestinationHub({
    required this.id,
    required this.name,
    required this.shortName,
    required this.address,
    required this.hubType,
    required this.operatingHours,
    required this.cutoffTime,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        shortName,
        address,
        hubType,
        operatingHours,
        cutoffTime,
      ];
}
