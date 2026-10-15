import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kubik/app.dart';
import 'package:kubik/features/corridors/models/batch_trip.dart';
import 'package:kubik/features/cargo_bay/presentation/screens/tracking_qr_screen.dart';

void main() {
  testWidgets('JolCargoApp smoke test and role switch', (WidgetTester tester) async {
    await tester.pumpWidget(const JolCargoApp());
    await tester.pumpAndSettle();

    expect(find.text('JolCargo'), findsOneWidget);
    expect(find.text('Куда везем партию?'), findsOneWidget);

    // Tap on role badge in app bar to open quick settings sheet
    await tester.tap(find.text('Цех'));
    await tester.pumpAndSettle();

    // Switch to driver mode
    await tester.tap(find.text('Водитель'));
    await tester.pumpAndSettle();

    // Verify DriverModeScreen components
    expect(find.text('Заработок за рейс:'), findsOneWidget);
    expect(find.textContaining('1 500 сом'), findsOneWidget);
    expect(find.textContaining('10:00'), findsOneWidget);
    expect(find.text('2GIS'), findsWidgets);
    expect(find.byIcon(Icons.phone_in_talk), findsWidgets);
    expect(find.text('Камера и фото'), findsWidgets);
  });

  testWidgets('TrackingQrScreen renders Escrow protection, QR code, PIN and scan simulation', (WidgetTester tester) async {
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

    await tester.pumpWidget(
      const MaterialApp(
        home: TrackingQrScreen(
          batchTrip: trip,
          bookedSlots: ['B1', 'B2'],
          paidAmountSom: 850,
          savedSom: 450,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Цифровой талон погрузки'), findsOneWidget);
    expect(find.text('Escrow защита сделки'), findsOneWidget);
    expect(find.text('4829'), findsOneWidget); // 4-digit PIN code
    expect(find.text('Восток-5 (Цех "Айпери")'), findsOneWidget);
    expect(find.text('Район ТЭЦ (Ваш цех)'), findsOneWidget);

    // Tap simulate driver scan button
    await tester.tap(find.text('Симулировать сканирование водителем'));
    await tester.pumpAndSettle();

    expect(find.text('Груз на борту • Фото загружено в облако'), findsOneWidget);
  });
}
