import 'package:equatable/equatable.dart';
import '../models/pickup_location.dart';
import '../models/destination_hub.dart';
import '../models/porter_slot.dart';
import '../models/booking_order.dart';

enum BookingSubmissionStatus { initial, submitting, success, failure }

class BookingState extends Equatable {
  final PickupLocation pickupLocation;
  final DestinationHub destinationHub;
  final String specificAddress;
  final String cargoNotes;
  final String cargoType;
  final List<PorterSlot> porterSlots;
  final Set<int> selectedSlotNumbers;
  final PaymentMethod paymentMethod;
  final BookingSubmissionStatus submissionStatus;
  final BookingOrder? lastConfirmedOrder;
  final String? errorMessage;

  const BookingState({
    required this.pickupLocation,
    required this.destinationHub,
    required this.specificAddress,
    required this.cargoNotes,
    required this.cargoType,
    required this.porterSlots,
    required this.selectedSlotNumbers,
    required this.paymentMethod,
    this.submissionStatus = BookingSubmissionStatus.initial,
    this.lastConfirmedOrder,
    this.errorMessage,
  });

  int get slotCount => selectedSlotNumbers.length;
  int get totalPrice => slotCount * 450;
  int get fullPorterComparisonPrice => 1300;
  int get savingsAmount => (fullPorterComparisonPrice - totalPrice).clamp(0, 1300);
  int get savingsPercent => slotCount > 0 
      ? (((fullPorterComparisonPrice - totalPrice) / fullPorterComparisonPrice) * 100).round().clamp(0, 99)
      : 0;

  BookingState copyWith({
    PickupLocation? pickupLocation,
    DestinationHub? destinationHub,
    String? specificAddress,
    String? cargoNotes,
    String? cargoType,
    List<PorterSlot>? porterSlots,
    Set<int>? selectedSlotNumbers,
    PaymentMethod? paymentMethod,
    BookingSubmissionStatus? submissionStatus,
    BookingOrder? lastConfirmedOrder,
    String? errorMessage,
  }) {
    return BookingState(
      pickupLocation: pickupLocation ?? this.pickupLocation,
      destinationHub: destinationHub ?? this.destinationHub,
      specificAddress: specificAddress ?? this.specificAddress,
      cargoNotes: cargoNotes ?? this.cargoNotes,
      cargoType: cargoType ?? this.cargoType,
      porterSlots: porterSlots ?? this.porterSlots,
      selectedSlotNumbers: selectedSlotNumbers ?? this.selectedSlotNumbers,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      submissionStatus: submissionStatus ?? this.submissionStatus,
      lastConfirmedOrder: lastConfirmedOrder ?? this.lastConfirmedOrder,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        pickupLocation,
        destinationHub,
        specificAddress,
        cargoNotes,
        cargoType,
        porterSlots,
        selectedSlotNumbers,
        paymentMethod,
        submissionStatus,
        lastConfirmedOrder,
        errorMessage,
      ];
}
