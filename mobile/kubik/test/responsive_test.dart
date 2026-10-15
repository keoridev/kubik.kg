import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kubik/app.dart';
import 'package:kubik/features/corridors/models/batch_trip.dart';
import 'package:kubik/features/cargo_bay/presentation/screens/cargo_bay_screen.dart';
import 'package:kubik/features/cargo_bay/presentation/screens/tracking_qr_screen.dart';

void main() {
  const trip = BatchTrip(
    id: 'BATCH-402',
    originCorridor: 'Восток-5 ➔ ТЭЦ ➔ Аламедин-1',
    destinationHub: 'СЦ Wildberries (ул. Абаканская, 121)',
    departureTime: '14:30',
    driverName: 'Азамат К.',
    driverRating: 4.9,
    truckModel: 'Hyundai Porter • 01KG 774 AB',
    occupiedSlots: 2,
  );

  testWidgets('Responsive test on small 360x640 screen', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const JolCargoApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Switch to driver mode via quick profile sheet
    await tester.tap(find.text('Цех'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Водитель'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Switch back to workshop mode
    await tester.tap(find.text('Водитель'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Швейный цех'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Test CargoBayScreen
    await tester.pumpWidget(
      const MaterialApp(
        home: CargoBayScreen(batchTrip: trip),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Test TrackingQrScreen
    await tester.pumpWidget(
      const MaterialApp(
        home: TrackingQrScreen(
          batchTrip: trip,
          bookedSlots: ['A1', 'A2'],
          paidAmountSom: 900,
          savedSom: 400,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Responsive test on 320x568 screen (iPhone SE 1st gen)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const JolCargoApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Switch to driver mode
    await tester.tap(find.text('Цех'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Водитель'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Switch back to workshop mode
    await tester.tap(find.text('Водитель'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Швейный цех'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Test CargoBayScreen
    await tester.pumpWidget(
      const MaterialApp(
        home: CargoBayScreen(batchTrip: trip),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Test TrackingQrScreen
    await tester.pumpWidget(
      const MaterialApp(
        home: TrackingQrScreen(
          batchTrip: trip,
          bookedSlots: ['A1'],
          paidAmountSom: 450,
          savedSom: 850,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
