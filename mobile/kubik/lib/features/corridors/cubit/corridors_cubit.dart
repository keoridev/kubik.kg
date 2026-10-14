import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/batch_trip.dart';
import 'corridors_state.dart';

class CorridorsCubit extends Cubit<CorridorsState> {
  CorridorsCubit() : super(_initialState());

  static CorridorsState _initialState() {
    final batches = [
      const BatchTrip(
        id: 'BATCH-402',
        originCorridor: 'Восток-5 ➔ ТЭЦ ➔ Аламедин-1',
        destinationHub: 'СЦ Wildberries (ул. Абаканская, 121)',
        departureTime: 'Через 18 мин (14:30)',
        driverName: 'Азамат К.',
        driverRating: 4.9,
        truckModel: 'Hyundai Porter • 01KG 774 AB',
        totalSlots: 6,
        occupiedSlots: 2,
        baseSlotPriceSom: 450,
      ),
      const BatchTrip(
        id: 'BATCH-405',
        originCorridor: 'Ак-Орго ➔ Кызыл-Аскер ➔ Запад',
        destinationHub: 'Рынок Дордой',
        departureTime: 'Через 35 мин (14:50)',
        driverName: 'Кайрат О.',
        driverRating: 4.85,
        truckModel: 'Hyundai Porter II • 01KG 903 ABG',
        totalSlots: 6,
        occupiedSlots: 4,
        baseSlotPriceSom: 400,
      ),
      const BatchTrip(
        id: 'BATCH-410',
        originCorridor: 'мкр. Тунгуч ➔ Восток-5',
        destinationHub: 'Рынок Мадина',
        departureTime: 'Через 45 мин (15:00)',
        driverName: 'Эрмек Т.',
        driverRating: 4.95,
        truckModel: 'Hyundai Porter • 08KG 345 BB',
        totalSlots: 6,
        occupiedSlots: 3,
        baseSlotPriceSom: 450,
      ),
      const BatchTrip(
        id: 'BATCH-415',
        originCorridor: 'ТЭЦ ➔ Чүй ➔ Фучика',
        destinationHub: 'Фулфилмент-центры',
        departureTime: 'Через 55 мин (15:15)',
        driverName: 'Бакыт Н.',
        driverRating: 4.8,
        truckModel: 'Hyundai Porter • 01KG 512 AC',
        totalSlots: 6,
        occupiedSlots: 1,
        baseSlotPriceSom: 450,
      ),
    ];

    return CorridorsState(
      currentRole: UserRole.sellerWorkshop,
      selectedPickupDistrict: 'Мой цех: район ТЭЦ',
      selectedHubId: 'wb',
      liveBatches: batches,
    );
  }

  void switchRole(UserRole role) {
    emit(state.copyWith(currentRole: role));
  }

  void selectDistrict(String district) {
    emit(state.copyWith(selectedPickupDistrict: district));
  }

  void selectHub(String hubId) {
    emit(state.copyWith(selectedHubId: hubId));
  }
}
