import 'package:equatable/equatable.dart';

enum UserRole {
  workshop, // Швейный цех / Селлер маркетплейсов
  driver,   // Водитель грузового Hyundai Porter
}

class WorkshopProfile extends Equatable {
  final String workshopName;
  final String ownerName;
  final String phone;
  final String district;
  final String address;
  final String inn;
  final int totalSavedSom;
  final int completedOrders;

  const WorkshopProfile({
    required this.workshopName,
    required this.ownerName,
    required this.phone,
    required this.district,
    required this.address,
    this.inn = '20409199501234',
    this.totalSavedSom = 3850,
    this.completedOrders = 14,
  });

  @override
  List<Object?> get props => [
        workshopName,
        ownerName,
        phone,
        district,
        address,
        inn,
        totalSavedSom,
        completedOrders,
      ];
}

class DriverProfile extends Equatable {
  final String fullName;
  final String phone;
  final String truckModel;
  final String plateNumber;
  final int capacitySlots;
  final double rating;
  final int completedTrips;
  final int totalEarningsSom;
  final int activeBalanceSom;

  const DriverProfile({
    required this.fullName,
    required this.phone,
    required this.truckModel,
    required this.plateNumber,
    this.capacitySlots = 6,
    this.rating = 4.95,
    this.completedTrips = 64,
    this.totalEarningsSom = 96800,
    this.activeBalanceSom = 1530,
  });

  @override
  List<Object?> get props => [
        fullName,
        phone,
        truckModel,
        plateNumber,
        capacitySlots,
        rating,
        completedTrips,
        totalEarningsSom,
        activeBalanceSom,
      ];
}

class AuthUser extends Equatable {
  final String id;
  final UserRole role;
  final WorkshopProfile? workshop;
  final DriverProfile? driver;

  const AuthUser({
    required this.id,
    required this.role,
    this.workshop,
    this.driver,
  });

  bool get isWorkshop => role == UserRole.workshop;
  bool get isDriver => role == UserRole.driver;

  String get displayName => isWorkshop
      ? (workshop?.workshopName ?? 'Швейный цех')
      : (driver?.fullName ?? 'Водитель Портера');

  String get subtitleInfo => isWorkshop
      ? (workshop?.district ?? 'Бишкек')
      : '${driver?.truckModel ?? "Porter"} • ${driver?.plateNumber ?? "01KG"}';

  String get phone => isWorkshop
      ? (workshop?.phone ?? '')
      : (driver?.phone ?? '');

  // Готовые демо-профили для быстрого входа в 1 клик
  static const demoWorkshop = AuthUser(
    id: 'user-ws-001',
    role: UserRole.workshop,
    workshop: WorkshopProfile(
      workshopName: 'Швейный цех "Айпери"',
      ownerName: 'Айпери Жумабекова',
      phone: '+996 555 123 456',
      district: 'Район ТЭЦ',
      address: 'ул. Лермонтова, 1А (район ТЭЦ)',
      inn: '20409199501234',
      totalSavedSom: 3850,
      completedOrders: 14,
    ),
  );

  static const demoDriver = AuthUser(
    id: 'user-drv-001',
    role: UserRole.driver,
    driver: DriverProfile(
      fullName: 'Азамат Касымов',
      phone: '+996 700 987 654',
      truckModel: 'Hyundai Porter II',
      plateNumber: '01KG 774 AB',
      capacitySlots: 6,
      rating: 4.95,
      completedTrips: 64,
      totalEarningsSom: 96800,
      activeBalanceSom: 1530,
    ),
  );

  @override
  List<Object?> get props => [id, role, workshop, driver];
}
