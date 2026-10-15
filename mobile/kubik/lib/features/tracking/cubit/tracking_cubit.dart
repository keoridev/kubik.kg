import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../booking/models/booking_order.dart';
import '../models/active_delivery.dart';
import 'tracking_state.dart';

class TrackingCubit extends Cubit<TrackingState> {
  TrackingCubit() : super(_initialState());

  static TrackingState _initialState() {
    final defaultOrder = BookingOrder(
      id: 'JC-7419',
      pickup: AppConstants.pickupLocations[0], // Восток-5
      destination: AppConstants.destinationHubs[0], // СЦ Wildberries
      selectedSlotNumbers: const [2],
      cargoType: 'Баулы с одеждой (Wildberries/Ozon)',
      specificPickupAddress: 'ул. Мамбетова 24, 2 этаж (Цех Бермет)',
      cargoNotes: '1 баул (22 кг). Стикеры WB наклеены',
      totalPrice: 450,
      fullPorterComparisonPrice: 1300,
      savings: 850,
      paymentMethod: PaymentMethod.mbank,
      paymentStatus: PaymentStatus.paid,
      driverName: 'Кайрат Осмонов',
      driverPhone: '+996 702 441 892',
      porterPlate: '01KG 742 ADM',
      porterModel: 'Hyundai Porter II',
      createdAt: DateTime.now().subtract(const Duration(minutes: 35)),
      status: DeliveryStatus.onTheWayToHub,
      estimatedArrival: '18:40 (через ~25 мин)',
    );

    final checkpoints = [
      const RouteCheckpoint(
        title: 'Точка 1: Восток-5 (ул. Мамбетова 24)',
        subtitle: 'Цех "Айпери" • Загружено 2 баула',
        time: '17:40',
        isCompleted: true,
      ),
      const RouteCheckpoint(
        title: 'Точка 2: Район ТЭЦ (ул. Шабдан Баатыра 10)',
        subtitle: 'Цех "StyleKG" • Загружено 4 коробки',
        time: '18:05',
        isCompleted: true,
      ),
      const RouteCheckpoint(
        title: 'Точка 3: Аламедин-1 (ул. Салиева 102)',
        subtitle: 'Швейный цех "Бермет" • Погрузка 1 баула',
        time: '18:20',
        isCompleted: false,
        isCurrent: true,
      ),
      const RouteCheckpoint(
        title: 'Финиш: СЦ WB Абаканская (ул. Абаканская 121)',
        subtitle: 'СЦ Wildberries • Ворота №4 (Сдача в хаб)',
        time: '18:40',
        isCompleted: false,
      ),
    ];

    final initialActive = ActiveDelivery(
      order: defaultOrder,
      currentStatusText: 'Сборный Porter в пути к хабу Wildberries',
      currentStepIndex: 2,
      routeCheckpoints: checkpoints,
      driverLocationDescription: 'пр. Жибек Жолу / ул. Фучика (на запад)',
      progressPercent: 0.70,
    );

    return TrackingState(
      activeDeliveries: [initialActive],
      selectedDelivery: initialActive,
    );
  }

  void addOrderFromBooking(BookingOrder order) {
    final checkpoints = [
      const RouteCheckpoint(
        title: 'Бронь подтверждена',
        subtitle: 'Оплата получена. Назначен Porter II (01KG 742 ADM)',
        time: 'Сейчас',
        isCompleted: true,
        isCurrent: true,
      ),
      RouteCheckpoint(
        title: 'Подача машины: ${order.pickup.name}',
        subtitle: order.specificPickupAddress,
        time: order.estimatedArrival,
        isCompleted: false,
      ),
      RouteCheckpoint(
        title: 'Пулинг и сбор грузов по району',
        subtitle: 'Объединение с заказами других цехов',
        time: '+20 мин',
        isCompleted: false,
      ),
      RouteCheckpoint(
        title: 'Доставка в хаб: ${order.destination.shortName}',
        subtitle: order.destination.address,
        time: '+50 мин',
        isCompleted: false,
      ),
    ];

    final newDelivery = ActiveDelivery(
      order: order,
      currentStatusText: 'Водитель строит маршрут забора в ${order.pickup.name}',
      currentStepIndex: 0,
      routeCheckpoints: checkpoints,
      driverLocationDescription: 'Направляется в ${order.pickup.name}',
      progressPercent: 0.20,
    );

    final updated = [newDelivery, ...state.activeDeliveries];
    emit(state.copyWith(
      activeDeliveries: updated,
      selectedDelivery: newDelivery,
    ));
  }

  void selectDelivery(ActiveDelivery delivery) {
    emit(state.copyWith(selectedDelivery: delivery));
  }

  void advanceStep(String orderId) {
    final updatedList = state.activeDeliveries.map((delivery) {
      if (delivery.order.id != orderId) return delivery;

      final nextIndex = (delivery.currentStepIndex + 1) % delivery.routeCheckpoints.length;
      final updatedCheckpoints = delivery.routeCheckpoints.asMap().entries.map((entry) {
        final idx = entry.key;
        final cp = entry.value;
        return RouteCheckpoint(
          title: cp.title,
          subtitle: cp.subtitle,
          time: cp.time,
          isCompleted: idx <= nextIndex,
          isCurrent: idx == nextIndex,
        );
      }).toList();

      final locations = [
        'ул. Мамбетова 24 (Восток-5)',
        'ул. Шабдан Баатыра 10 (ТЭЦ)',
        'ул. Салиева 102 (Аламедин-1)',
        'ул. Абаканская 121 (Хаб Wildberries)',
      ];
      final statuses = [
        'Сбор партии в цехе "Айпери" (Восток-5)',
        'Догрузка партии в цехе "StyleKG" (ТЭЦ)',
        'Погрузка партии в цехе "Бермет" (Аламедин-1)',
        'Porter прибыл в СЦ Wildberries (Ворота №4)',
      ];

      final newProgress = (nextIndex + 1) / delivery.routeCheckpoints.length;
      return delivery.copyWith(
        currentStepIndex: nextIndex,
        routeCheckpoints: updatedCheckpoints,
        progressPercent: newProgress,
        driverLocationDescription: locations[nextIndex % locations.length],
        currentStatusText: statuses[nextIndex % statuses.length],
      );
    }).toList();

    emit(state.copyWith(
      activeDeliveries: updatedList,
      selectedDelivery: updatedList.firstWhere((d) => d.order.id == orderId),
    ));
  }
}
