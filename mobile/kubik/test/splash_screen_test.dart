import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kubik/features/splash/presentation/screens/splash_screen.dart';
import 'package:kubik/features/splash/presentation/screens/truck_animation_screen.dart';
import 'package:kubik/features/splash/presentation/widgets/delivery_truck_scene_painter.dart';

void main() {
  testWidgets('SplashScreen renders delivery truck scene and Jolgo branding cleanly', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: SplashScreen(
          duration: Duration(milliseconds: 1000),
        ),
      ),
    );

    // Initial frame renders
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Пропустить'), findsOneWidget);

    // Pump halfway through the animation
    await tester.pump(const Duration(milliseconds: 500));

    // Verify brand typography
    expect(find.text('Jol'), findsOneWidget);
    expect(find.text('go'), findsOneWidget);
    expect(find.text('CARGO • KUBIK'), findsOneWidget);

    // Verify delivery subtitle
    expect(find.text('Умная доставка сборных грузов по Кыргызстану'), findsOneWidget);
    expect(find.text('Восток-5 ➔ Porter II ➔ СЦ Wildberries'), findsOneWidget);

    // Verify CustomPaint with DeliveryTruckScenePainter
    expect(find.byWidgetPredicate((w) => w is CustomPaint && w.painter is DeliveryTruckScenePainter), findsOneWidget);

    // Let animation complete
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);
  });

  testWidgets('SplashScreen renders on ultra-compact 320x568 screen without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: SplashScreen(
          duration: Duration(milliseconds: 800),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    expect(find.text('Jol'), findsOneWidget);
    expect(find.text('go'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
  });

  testWidgets('TruckAnimationScreen renders full screen with controls and responsive slider', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: TruckAnimationScreen(),
      ),
    );

    // Initial frame
    expect(find.byType(TruckAnimationScreen), findsOneWidget);
    expect(find.text('Анимация доставки Jolgo'), findsOneWidget);
    expect(find.text('Jol'), findsOneWidget);
    expect(find.text('go'), findsOneWidget);

    // Verify presence of controls
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('0.5x'), findsOneWidget);
    expect(find.text('1.0x'), findsOneWidget);
    expect(find.text('2.0x'), findsOneWidget);

    // Verify waypoint chips
    expect(find.text('1. Восток-5 (Цех)'), findsOneWidget);
    expect(find.text('2. пр. Чуй / ТЭЦ'), findsOneWidget);
    expect(find.text('3. СЦ Wildberries'), findsOneWidget);

    // Scroll down to make controls and chips visible before tapping
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -350));
    await tester.pump();

    // Tap waypoint chip to jump
    await tester.tap(find.text('2. пр. Чуй / ТЭЦ'));
    await tester.pump();
    expect(tester.takeException(), isNull);

    // Tap speed chip
    await tester.tap(find.text('0.5x'));
    await tester.pump();
    expect(tester.takeException(), isNull);

    // Let animation advance
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);
  });

  testWidgets('TruckAnimationScreen responsive on ultra-compact 320x568 without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: TruckAnimationScreen(),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(TruckAnimationScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
  });
}

