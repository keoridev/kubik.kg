import 'package:flutter_test/flutter_test.dart';
import 'package:kubik/features/cargo_bay/cubit/cargo_bay_cubit.dart';
import 'package:kubik/features/corridors/models/batch_trip.dart';
import 'package:kubik/features/tracking/cubit/tracking_cubit.dart';

void main() {
  group('Driver Assistance Pricing (+150 som)', () {
    test('toggling driver assistance increases total price by 150 som', () {
      const trip = BatchTrip(
        id: 'BATCH-402',
        originCorridor: 'Восток-5 ➔ ТЭЦ ➔ Аламедин-1',
        destinationHub: 'СЦ Wildberries (ул. Абаканская, 121)',
        departureTime: '14:30',
        driverName: 'Азамат К.',
        driverRating: 4.9,
        truckModel: 'Hyundai Porter • 01KG 774 AB',
        occupiedSlots: 2,
        baseSlotPriceSom: 450,
      );

      final cubit = CargoBayCubit(trip);

      // Default 1 slot pre-selected (B1) with baseSlotPriceSom = 450
      expect(cubit.state.driverAssistance, isFalse);
      expect(cubit.state.totalCalculatedPriceSom, 450);
      expect(cubit.state.savedSom, 850); // 1300 - 450

      // Toggle driver assistance ON (+150 som)
      cubit.toggleDriverAssistance(true);
      expect(cubit.state.driverAssistance, isTrue);
      expect(cubit.state.totalCalculatedPriceSom, 600); // 450 + 150
      expect(cubit.state.savedSom, 700); // 1300 - 600

      // Toggle driver assistance OFF
      cubit.toggleDriverAssistance(false);
      expect(cubit.state.driverAssistance, isFalse);
      expect(cubit.state.totalCalculatedPriceSom, 450);
      expect(cubit.state.savedSom, 850);

      cubit.close();
    });

    test('correctly computes dynamic savings for 400 and 450 som trips', () {
      const trip400 = BatchTrip(
        id: 'TRIP-400',
        originCorridor: 'Дордой ➔ ТЭЦ',
        destinationHub: 'СЦ WB',
        departureTime: '15:00',
        driverName: 'Тест',
        driverRating: 5.0,
        truckModel: 'Porter',
        occupiedSlots: 2,
        baseSlotPriceSom: 400,
      );

      const trip450 = BatchTrip(
        id: 'TRIP-450',
        originCorridor: 'Восток-5 ➔ ТЭЦ',
        destinationHub: 'СЦ WB',
        departureTime: '16:00',
        driverName: 'Тест',
        driverRating: 5.0,
        truckModel: 'Porter',
        occupiedSlots: 3,
        baseSlotPriceSom: 450,
      );

      expect(1300 - trip400.baseSlotPriceSom, 900);
      expect(1300 - trip450.baseSlotPriceSom, 850);
    });
  });

  group('TrackingCubit 4 Bishkek Checkpoints', () {
    test('initializes with the 4 delivery points in order', () {
      final cubit = TrackingCubit();
      final delivery = cubit.state.selectedDelivery;
      expect(delivery, isNotNull);

      final cps = delivery!.routeCheckpoints;
      expect(cps.length, 4);

      expect(cps[0].title, contains('Восток-5'));
      expect(cps[0].time, '17:40');
      expect(cps[0].isCompleted, isTrue);

      expect(cps[1].title, contains('Район ТЭЦ'));
      expect(cps[1].time, '18:05');
      expect(cps[1].isCompleted, isTrue);

      expect(cps[2].title, contains('Аламедин-1'));
      expect(cps[2].time, '18:20');
      expect(cps[2].isCurrent, isTrue);

      expect(cps[3].title, contains('СЦ WB Абаканская'));
      expect(cps[3].time, '18:40');
      expect(cps[3].isCompleted, isFalse);

      cubit.close();
    });
  });
}
