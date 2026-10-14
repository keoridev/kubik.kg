import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../booking/models/booking_order.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit() : super(_initialState());

  static HistoryState _initialState() {
    final past = [
      BookingOrder(
        id: 'JC-6320',
        pickup: AppConstants.pickupLocations[0], // Восток-5
        destination: AppConstants.destinationHubs[0], // СЦ Wildberries
        selectedSlotNumbers: const [3, 4],
        cargoType: 'Баулы с одеждой (Wildberries/Ozon)',
        specificPickupAddress: 'ул. Мамбетова 24, Швейный цех Бермет',
        cargoNotes: '2 баула, платья лето, WB QR коды',
        totalPrice: 900,
        fullPorterComparisonPrice: 1300,
        savings: 400,
        paymentMethod: PaymentMethod.mbank,
        paymentStatus: PaymentStatus.paid,
        driverName: 'Эрмек Токтогулов',
        driverPhone: '+996 555 123 456',
        porterPlate: '01KG 903 ABG',
        porterModel: 'Hyundai Porter II',
        createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 4)),
        status: DeliveryStatus.delivered,
        estimatedArrival: 'Доставлено',
      ),
      BookingOrder(
        id: 'JC-5104',
        pickup: AppConstants.pickupLocations[2], // Тунгуч
        destination: AppConstants.destinationHubs[1], // Рынок Дордой
        selectedSlotNumbers: const [1],
        cargoType: 'Коробки стандарт WB (60×40×40)',
        specificPickupAddress: 'ул. Анкара 42 (цех во дворе)',
        cargoNotes: '1 слот (4 коробки с худи)',
        totalPrice: 450,
        fullPorterComparisonPrice: 1300,
        savings: 850,
        paymentMethod: PaymentMethod.elqr,
        paymentStatus: PaymentStatus.paid,
        driverName: 'Азамат Исаев',
        driverPhone: '+996 700 992 110',
        porterPlate: '08KG 345 BB',
        porterModel: 'Hyundai Porter II',
        createdAt: DateTime.now().subtract(const Duration(days: 5, hours: 2)),
        status: DeliveryStatus.delivered,
        estimatedArrival: 'Доставлено',
      ),
      BookingOrder(
        id: 'JC-4890',
        pickup: AppConstants.pickupLocations[1], // ТЭЦ
        destination: AppConstants.destinationHubs[2], // Рынок Мадина
        selectedSlotNumbers: const [2],
        cargoType: 'Рулоны / тюки ткани (с Мадины)',
        specificPickupAddress: 'ул. Шабдан Баатыра 10/1',
        cargoNotes: 'Ткани футер 3-нитка',
        totalPrice: 450,
        fullPorterComparisonPrice: 1300,
        savings: 850,
        paymentMethod: PaymentMethod.mbank,
        paymentStatus: PaymentStatus.paid,
        driverName: 'Кайрат Осмонов',
        driverPhone: '+996 702 441 892',
        porterPlate: '01KG 742 ADM',
        porterModel: 'Hyundai Porter II',
        createdAt: DateTime.now().subtract(const Duration(days: 8, hours: 6)),
        status: DeliveryStatus.delivered,
        estimatedArrival: 'Доставлено',
      ),
    ];

    return HistoryState(pastOrders: past);
  }

  void addDeliveredOrder(BookingOrder order) {
    emit(state.copyWith(pastOrders: [order, ...state.pastOrders]));
  }
}
