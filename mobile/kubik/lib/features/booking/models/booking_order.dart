import 'package:equatable/equatable.dart';
import 'pickup_location.dart';
import 'destination_hub.dart';

enum PaymentMethod { mbank, elqr, cashOnPickup }

enum PaymentStatus { pending, paid }

enum DeliveryStatus {
  bookingConfirmed,
  gatheringCargo,
  onTheWayToHub,
  delivered,
}

extension DeliveryStatusX on DeliveryStatus {
  String get title {
    switch (this) {
      case DeliveryStatus.bookingConfirmed:
        return 'Слот забронирован';
      case DeliveryStatus.gatheringCargo:
        return 'Сбор груза по цехам';
      case DeliveryStatus.onTheWayToHub:
        return 'Porter в пути к хабу';
      case DeliveryStatus.delivered:
        return 'Груз сдан в хаб';
    }
  }

  String get stepDescription {
    switch (this) {
      case DeliveryStatus.bookingConfirmed:
        return 'Портер назначен. Водитель строит маршрут забора.';
      case DeliveryStatus.gatheringCargo:
        return 'Водитель забирает партии по адресам цехов.';
      case DeliveryStatus.onTheWayToHub:
        return 'Все слоты загружены. Прямой рейс к месту выгрузки.';
      case DeliveryStatus.delivered:
        return 'Товары успешно переданы на приемку.';
    }
  }
}

class BookingOrder extends Equatable {
  final String id;
  final PickupLocation pickup;
  final DestinationHub destination;
  final List<int> selectedSlotNumbers;
  final String cargoType;
  final String specificPickupAddress;
  final String cargoNotes;
  final int totalPrice;
  final int fullPorterComparisonPrice;
  final int savings;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final String driverName;
  final String driverPhone;
  final String porterPlate;
  final String porterModel;
  final DateTime createdAt;
  final DeliveryStatus status;
  final String estimatedArrival;

  const BookingOrder({
    required this.id,
    required this.pickup,
    required this.destination,
    required this.selectedSlotNumbers,
    required this.cargoType,
    required this.specificPickupAddress,
    required this.cargoNotes,
    required this.totalPrice,
    required this.fullPorterComparisonPrice,
    required this.savings,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.driverName,
    required this.driverPhone,
    required this.porterPlate,
    required this.porterModel,
    required this.createdAt,
    required this.status,
    required this.estimatedArrival,
  });

  int get slotCount => selectedSlotNumbers.length;

  BookingOrder copyWith({
    String? id,
    PickupLocation? pickup,
    DestinationHub? destination,
    List<int>? selectedSlotNumbers,
    String? cargoType,
    String? specificPickupAddress,
    String? cargoNotes,
    int? totalPrice,
    int? fullPorterComparisonPrice,
    int? savings,
    PaymentMethod? paymentMethod,
    PaymentStatus? paymentStatus,
    String? driverName,
    String? driverPhone,
    String? porterPlate,
    String? porterModel,
    DateTime? createdAt,
    DeliveryStatus? status,
    String? estimatedArrival,
  }) {
    return BookingOrder(
      id: id ?? this.id,
      pickup: pickup ?? this.pickup,
      destination: destination ?? this.destination,
      selectedSlotNumbers: selectedSlotNumbers ?? this.selectedSlotNumbers,
      cargoType: cargoType ?? this.cargoType,
      specificPickupAddress: specificPickupAddress ?? this.specificPickupAddress,
      cargoNotes: cargoNotes ?? this.cargoNotes,
      totalPrice: totalPrice ?? this.totalPrice,
      fullPorterComparisonPrice: fullPorterComparisonPrice ?? this.fullPorterComparisonPrice,
      savings: savings ?? this.savings,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      driverName: driverName ?? this.driverName,
      driverPhone: driverPhone ?? this.driverPhone,
      porterPlate: porterPlate ?? this.porterPlate,
      porterModel: porterModel ?? this.porterModel,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      estimatedArrival: estimatedArrival ?? this.estimatedArrival,
    );
  }

  @override
  List<Object?> get props => [
        id,
        pickup,
        destination,
        selectedSlotNumbers,
        cargoType,
        specificPickupAddress,
        cargoNotes,
        totalPrice,
        fullPorterComparisonPrice,
        savings,
        paymentMethod,
        paymentStatus,
        driverName,
        driverPhone,
        porterPlate,
        porterModel,
        createdAt,
        status,
        estimatedArrival,
      ];
}
