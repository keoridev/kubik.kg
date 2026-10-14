import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../models/pickup_location.dart';
import '../models/destination_hub.dart';
import '../models/porter_slot.dart';
import '../models/booking_order.dart';
import 'booking_state.dart';

class BookingCubit extends Cubit<BookingState> {
  BookingCubit() : super(_initialState());

  static BookingState _initialState() {
    final initialSlots = [
      const PorterSlot(
        slotNumber: 1,
        status: SlotStatus.occupied,
        dimensions: '1.0 × 0.8 × 1.2 м',
        occupiedByLabel: 'Цех "Арууке" (2 баула WB)',
      ),
      const PorterSlot(
        slotNumber: 2,
        status: SlotStatus.selected,
        dimensions: '1.0 × 0.8 × 1.2 м',
      ),
      const PorterSlot(
        slotNumber: 3,
        status: SlotStatus.available,
        dimensions: '1.0 × 0.8 × 1.2 м',
      ),
      const PorterSlot(
        slotNumber: 4,
        status: SlotStatus.occupied,
        dimensions: '1.0 × 0.8 × 1.2 м',
        occupiedByLabel: 'Селлер "StyleKG" (коробки)',
      ),
      const PorterSlot(
        slotNumber: 5,
        status: SlotStatus.available,
        dimensions: '1.0 × 0.8 × 1.2 м',
      ),
      const PorterSlot(
        slotNumber: 6,
        status: SlotStatus.available,
        dimensions: '1.0 × 0.8 × 1.2 м',
      ),
    ];

    return BookingState(
      pickupLocation: AppConstants.pickupLocations.first,
      destinationHub: AppConstants.destinationHubs.first,
      specificAddress: 'ул. Мамбетова, 28/2 (цех 3 этаж, ворота во двор)',
      cargoNotes: '2 баула с женскими пижамами для WB. Маркированы ШК.',
      cargoType: AppConstants.cargoTypes.first,
      porterSlots: initialSlots,
      selectedSlotNumbers: const {2},
      paymentMethod: PaymentMethod.mbank,
    );
  }

  void selectPickupLocation(PickupLocation location) {
    emit(state.copyWith(
      pickupLocation: location,
      submissionStatus: BookingSubmissionStatus.initial,
    ));
  }

  void selectDestinationHub(DestinationHub hub) {
    emit(state.copyWith(
      destinationHub: hub,
      submissionStatus: BookingSubmissionStatus.initial,
    ));
  }

  void updateSpecificAddress(String address) {
    emit(state.copyWith(specificAddress: address));
  }

  void updateCargoNotes(String notes) {
    emit(state.copyWith(cargoNotes: notes));
  }

  void selectCargoType(String cargoType) {
    emit(state.copyWith(cargoType: cargoType));
  }

  void selectPaymentMethod(PaymentMethod method) {
    emit(state.copyWith(paymentMethod: method));
  }

  void toggleSlot(int slotNumber) {
    final slot = state.porterSlots.firstWhere((s) => s.slotNumber == slotNumber);
    if (slot.isOccupied) {
      return;
    }

    final currentSelected = Set<int>.from(state.selectedSlotNumbers);
    if (currentSelected.contains(slotNumber)) {
      if (currentSelected.length > 1) {
        currentSelected.remove(slotNumber);
      }
    } else {
      currentSelected.add(slotNumber);
    }

    final updatedSlots = state.porterSlots.map((s) {
      if (s.isOccupied) return s;
      if (currentSelected.contains(s.slotNumber)) {
        return s.copyWith(status: SlotStatus.selected);
      } else {
        return s.copyWith(status: SlotStatus.available);
      }
    }).toList();

    emit(state.copyWith(
      porterSlots: updatedSlots,
      selectedSlotNumbers: currentSelected,
      submissionStatus: BookingSubmissionStatus.initial,
    ));
  }

  Future<BookingOrder?> submitBooking() async {
    if (state.selectedSlotNumbers.isEmpty) {
      emit(state.copyWith(
        errorMessage: 'Пожалуйста, выберите хотя бы один слот в кузове Porter',
        submissionStatus: BookingSubmissionStatus.failure,
      ));
      return null;
    }

    emit(state.copyWith(submissionStatus: BookingSubmissionStatus.submitting));

    await Future<void>.delayed(const Duration(milliseconds: 900));

    final randomIdNumber = 1000 + Random().nextInt(8999);
    final order = BookingOrder(
      id: 'JC-$randomIdNumber',
      pickup: state.pickupLocation,
      destination: state.destinationHub,
      selectedSlotNumbers: state.selectedSlotNumbers.toList()..sort(),
      cargoType: state.cargoType,
      specificPickupAddress: state.specificAddress.trim().isEmpty
          ? state.pickupLocation.addressHint
          : state.specificAddress,
      cargoNotes: state.cargoNotes,
      totalPrice: state.totalPrice,
      fullPorterComparisonPrice: state.fullPorterComparisonPrice,
      savings: state.savingsAmount,
      paymentMethod: state.paymentMethod,
      paymentStatus: PaymentStatus.paid,
      driverName: 'Кайрат Осмонов',
      driverPhone: '+996 702 441 892',
      porterPlate: '01KG 742 ADM',
      porterModel: 'Hyundai Porter II (Тент, высокий борт)',
      createdAt: DateTime.now(),
      status: DeliveryStatus.bookingConfirmed,
      estimatedArrival: 'Через 20 мин',
    );

    // Update slots in the truck so newly booked slots show as occupied or confirmed
    final updatedSlots = state.porterSlots.map((s) {
      if (state.selectedSlotNumbers.contains(s.slotNumber)) {
        return s.copyWith(
          status: SlotStatus.occupied,
          occupiedByLabel: 'Ваш заказ #${order.id}',
        );
      }
      return s;
    }).toList();

    emit(state.copyWith(
      submissionStatus: BookingSubmissionStatus.success,
      lastConfirmedOrder: order,
      porterSlots: updatedSlots,
      selectedSlotNumbers: const {},
    ));

    return order;
  }

  void resetSubmissionStatus() {
    emit(state.copyWith(submissionStatus: BookingSubmissionStatus.initial));
  }
}
