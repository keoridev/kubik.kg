import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Custom painter that renders a prominent, unmistakably recognizable
/// Hyundai Porter II delivery truck cruising dynamically along a Bishkek road
/// with real spinning wheels, illuminated headlights, animated road dashes,
/// and waypoint pins (Восток-5 ➔ ТЭЦ ➔ СЦ Wildberries).
class DeliveryTruckScenePainter extends CustomPainter {
  final double progress;

  DeliveryTruckScenePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Draw subtle Ala-Too mountain silhouette in distant backdrop
    _drawMountainBackdrop(canvas, w, h);

    // 2. Draw Top Bishkek Route Track & Checkpoint Pins
    _drawTopRouteBar(canvas, w, progress);

    // 3. Draw Road Strip (пр. Чуй) with scrolling dashes
    final roadTopY = h * 0.65;
    _drawRoad(canvas, w, h, roadTopY, progress);

    // 4. Draw Hero: The Hyundai Porter II Delivery Truck
    _drawPorterTruck(canvas, w, h, roadTopY, progress);
  }

  void _drawMountainBackdrop(Canvas canvas, double w, double h) {
    final mountainPath = Path()
      ..moveTo(0, h * 0.65)
      ..lineTo(w * 0.16, h * 0.44)
      ..lineTo(w * 0.28, h * 0.52)
      ..lineTo(w * 0.44, h * 0.38)
      ..lineTo(w * 0.62, h * 0.48)
      ..lineTo(w * 0.78, h * 0.40)
      ..lineTo(w * 0.92, h * 0.46)
      ..lineTo(w, h * 0.65)
      ..close();

    final mountainPaint = Paint()
      ..color = const Color(0xFFF1F5F9).withValues(alpha: 0.9)
      ..style = PaintingStyle.fill;
    canvas.drawPath(mountainPath, mountainPaint);

    final mountainBorder = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawPath(mountainPath, mountainBorder);
  }

  void _drawTopRouteBar(Canvas canvas, double w, double progress) {
    final startX = w * 0.12;
    final endX = w * 0.88;
    const barY = 26.0;

    // Inactive road line
    final inactivePaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(startX, barY), Offset(endX, barY), inactivePaint);

    // Active road line
    final currentActiveX = startX + (endX - startX) * progress.clamp(0.0, 1.0);
    final activePaint = Paint()
      ..color = AppColors.electricBlue
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(startX, barY), Offset(currentActiveX, barY), activePaint);

    // Pin 1: Start (Восток-5)
    _drawPin(
      canvas,
      Offset(startX, barY),
      color: AppColors.emerald,
      label: 'Восток-5',
      isChecked: progress >= 0.10,
    );

    // Pin 2: Midpoint (ТЭЦ)
    final midX = w * 0.50;
    _drawPin(
      canvas,
      Offset(midX, barY),
      color: progress >= 0.50 ? AppColors.electricBlue : AppColors.textMuted,
      label: 'ТЭЦ',
      isChecked: progress >= 0.55,
    );

    // Pin 3: Finish (СЦ WB)
    final isFinished = progress >= 0.90;
    if (isFinished) {
      final rippleRadius = 12.0 + (progress - 0.90) * 40.0;
      final rippleAlpha = (1.0 - (progress - 0.90) * 9.0).clamp(0.0, 0.4);
      final ripplePaint = Paint()
        ..color = AppColors.electricBlue.withValues(alpha: rippleAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawCircle(Offset(endX, barY), rippleRadius, ripplePaint);
    }

    _drawPin(
      canvas,
      Offset(endX, barY),
      color: isFinished ? AppColors.electricBlue : AppColors.darkBlock,
      label: 'СЦ WB',
      isChecked: isFinished,
      isDestination: true,
    );
  }

  void _drawPin(
    Canvas canvas,
    Offset position, {
    required Color color,
    required String label,
    bool isChecked = false,
    bool isDestination = false,
  }) {
    // Outer white halo
    canvas.drawCircle(position, isDestination ? 8.5 : 7.0, Paint()..color = Colors.white);

    // Main ring
    canvas.drawCircle(position, isDestination ? 6.5 : 5.0, Paint()..color = color);

    // Center white dot
    canvas.drawCircle(position, isDestination ? 2.5 : 1.8, Paint()..color = Colors.white);

    // Label above
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: isDestination ? AppColors.darkBlock : AppColors.textSecondary,
          fontSize: isDestination ? 8.5 : 8.0,
          fontWeight: FontWeight.w700,
          fontFamily: 'Inter',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(position.dx - textPainter.width / 2, position.dy + 9),
    );
  }

  void _drawRoad(Canvas canvas, double w, double h, double roadTopY, double progress) {
    // Asphalt dark surface
    final roadRect = Rect.fromLTWH(0, roadTopY, w, h - roadTopY);
    final asphaltPaint = Paint()..color = AppColors.darkBlock;
    canvas.drawRect(roadRect, asphaltPaint);

    // Top road curb
    final curbPaint = Paint()
      ..color = AppColors.borderDark
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(0, roadTopY), Offset(w, roadTopY), curbPaint);

    // Road dashed centerline
    final dashY = roadTopY + (h - roadTopY) * 0.58;
    const dashWidth = 14.0;
    const dashSpacing = 24.0;
    final scrollOffset = (progress * 480) % dashSpacing;

    final dashPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;

    for (double x = -dashSpacing + scrollOffset; x < w + dashSpacing; x += dashSpacing) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, dashY, dashWidth, 2.5),
          const Radius.circular(1.0),
        ),
        dashPaint,
      );
    }
  }

  void _drawPorterTruck(Canvas canvas, double w, double h, double roadTopY, double progress) {
    // The truck drives across the card from left to right as progress advances
    const truckLength = 138.0;
    final minX = w * 0.04;
    final maxX = w * 0.96 - truckLength;
    final truckX = minX + (maxX - minX) * progress.clamp(0.0, 1.0);

    // Wheels contact the asphalt right below road curb
    final tireContactY = roadTopY + 16.0;

    // Suspension micro-bounce while cruising
    final bob = math.sin(progress * 50) * 1.2;
    final truckY = (tireContactY - 58.0) + bob;

    // 1. Headlight Light Beam illuminating the asphalt ahead
    final headlightX = truckX + 138.0;
    final headlightY = truckY + 36.0;

    final lightBeam = Path()
      ..moveTo(headlightX, headlightY)
      ..lineTo(headlightX + 46, headlightY - 6)
      ..lineTo(headlightX + 50, tireContactY + 4)
      ..lineTo(headlightX, headlightY + 6)
      ..close();

    final lightPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          AppColors.electricBlue.withValues(alpha: 0.22),
          AppColors.electricBlue.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(headlightX, headlightY - 8, 52, 28));
    canvas.drawPath(lightBeam, lightPaint);

    // 2. Soft Shadow under chassis
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(truckX + 6, tireContactY - 2, 126, 6),
        const Radius.circular(3),
      ),
      shadowPaint,
    );

    // 3. Steel Chassis Frame & Undercarriage
    final chassisPaint = Paint()..color = AppColors.darkBlock;
    canvas.drawRect(Rect.fromLTWH(truckX + 8, truckY + 42, 122, 5), chassisPaint);

    // Tool/Battery compartment between wheels
    final toolBoxPaint = Paint()..color = AppColors.darkBlockLighter;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(truckX + 44, truckY + 43, 36, 8),
        const Radius.circular(1.5),
      ),
      toolBoxPaint,
    );

    // Rear mudguard flap
    canvas.drawRect(Rect.fromLTWH(truckX + 8, truckY + 42, 3, 10), chassisPaint);

    // 4. Dual Rotating Wheels (Porter classic rear dual & front single)
    final wheelRotationAngle = progress * 40 * math.pi;
    final rearWheelCenter = Offset(truckX + 26, tireContactY - 10);
    final frontWheelCenter = Offset(truckX + 112, tireContactY - 10);

    _drawWheel(canvas, rearWheelCenter, wheelRotationAngle);
    _drawWheel(canvas, frontWheelCenter, wheelRotationAngle);

    // 5. Cargo Container (Будка грузовика) in Electric Blue
    final cargoRect = Rect.fromLTWH(truckX + 2, truckY, 84, 44);
    final cargoRRect = RRect.fromRectAndCorners(
      cargoRect,
      topLeft: const Radius.circular(4),
      topRight: const Radius.circular(4),
    );

    final cargoPaint = Paint()..color = AppColors.electricBlue;
    canvas.drawRRect(cargoRRect, cargoPaint);

    // Top roof aluminum trim
    canvas.drawRect(
      Rect.fromLTWH(truckX + 2, truckY, 84, 2.5),
      Paint()..color = const Color(0xFF60A5FA),
    );

    // Bottom structural chassis rail
    canvas.drawRect(
      Rect.fromLTWH(truckX + 2, truckY + 41.5, 84, 2.5),
      Paint()..color = AppColors.electricBlueDark,
    );

    // Vertical corrugation ribs of cargo container
    final ribPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..strokeWidth = 1.2;
    for (final rx in [22.0, 42.0, 62.0, 78.0]) {
      canvas.drawLine(
        Offset(truckX + rx, truckY + 3),
        Offset(truckX + rx, truckY + 41),
        ribPaint,
      );
    }

    // White "Jolgo" Branded Typography on Cargo Box
    final logoPainter = TextPainter(
      text: const TextSpan(
        text: 'Jolgo',
        style: TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.2,
          fontFamily: 'Inter',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    logoPainter.paint(canvas, Offset(truckX + 32, truckY + 16));

    // Stamped 3D Cube Icon beside Jolgo
    _drawCubeIcon(canvas, Offset(truckX + 18, truckY + 22), 6.0);

    // Rear door vertical seam & heavy-duty hinges
    final seamPaint = Paint()
      ..color = AppColors.electricBlueDark
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(truckX + 4, truckY), Offset(truckX + 4, truckY + 44), seamPaint);

    final hingePaint = Paint()..color = AppColors.darkBlockLighter;
    canvas.drawRect(Rect.fromLTWH(truckX + 2, truckY + 8, 3, 5), hingePaint);
    canvas.drawRect(Rect.fromLTWH(truckX + 2, truckY + 31, 3, 5), hingePaint);

    // Rear top safety reflector
    canvas.drawRect(
      Rect.fromLTWH(truckX + 3, truckY + 2, 3, 3),
      Paint()..color = AppColors.elqrRed,
    );

    // 6. Aerodynamic White Roof Spoiler (Обтекатель над кабиной)
    final spoilerPath = Path()
      ..moveTo(truckX + 86, truckY + 6)
      ..lineTo(truckX + 86, truckY)
      ..lineTo(truckX + 104, truckY + 6)
      ..close();
    canvas.drawPath(spoilerPath, Paint()..color = Colors.white);
    canvas.drawPath(
      spoilerPath,
      Paint()
        ..color = AppColors.borderDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // 7. White Hyundai Porter II Driver's Cab
    final cabX = truckX + 86.0;
    final cabPath = Path()
      ..moveTo(cabX, truckY + 6)
      ..lineTo(cabX + 22, truckY + 6)
      ..lineTo(cabX + 24, truckY + 7)
      ..lineTo(cabX + 44, truckY + 26)
      ..lineTo(cabX + 48, truckY + 34)
      ..lineTo(cabX + 48, truckY + 44)
      ..lineTo(cabX, truckY + 44)
      ..close();

    canvas.drawPath(cabPath, Paint()..color = Colors.white);
    canvas.drawPath(
      cabPath,
      Paint()
        ..color = AppColors.darkBlockLighter
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Windshield & Side Window (Light blue glass)
    final windowPath = Path()
      ..moveTo(cabX + 6, truckY + 10)
      ..lineTo(cabX + 22, truckY + 10)
      ..lineTo(cabX + 38, truckY + 24)
      ..lineTo(cabX + 6, truckY + 24)
      ..close();

    canvas.drawPath(windowPath, Paint()..color = AppColors.electricBlueLight);
    canvas.drawPath(
      windowPath,
      Paint()
        ..color = AppColors.darkBlockLighter
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Window diagonal glass glare
    canvas.drawLine(
      Offset(cabX + 14, truckY + 12),
      Offset(cabX + 26, truckY + 22),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.75)
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );

    // Driver silhouette headrest
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cabX + 10, truckY + 13, 6, 8),
        const Radius.circular(3),
      ),
      Paint()..color = AppColors.textMuted,
    );

    // Door handle
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cabX + 10, truckY + 28, 7, 2.5),
        const Radius.circular(1),
      ),
      Paint()..color = AppColors.darkBlockLighter,
    );

    // Side mirror
    canvas.drawLine(
      Offset(cabX + 34, truckY + 18),
      Offset(cabX + 38, truckY + 17),
      Paint()
        ..color = AppColors.darkBlockLighter
        ..strokeWidth = 1.2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cabX + 37, truckY + 14, 4, 9),
        const Radius.circular(1.5),
      ),
      Paint()..color = AppColors.darkBlock,
    );

    // Front Bumper
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cabX + 36, truckY + 38, 14, 8),
        const Radius.circular(2.5),
      ),
      Paint()..color = AppColors.darkBlockLight,
    );

    // License plate "01KG"
    canvas.drawRect(
      Rect.fromLTWH(cabX + 41, truckY + 41, 7, 3.5),
      Paint()..color = Colors.white,
    );
    canvas.drawRect(
      Rect.fromLTWH(cabX + 41, truckY + 41, 7, 3.5),
      Paint()
        ..color = AppColors.darkBlock
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5,
    );

    // Headlight & Amber Turn Signal
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cabX + 42, truckY + 27, 6, 8),
        const Radius.circular(2),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cabX + 42, truckY + 27, 6, 8),
        const Radius.circular(2),
      ),
      Paint()
        ..color = AppColors.darkBlockLighter
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    // Amber indicator
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cabX + 45.5, truckY + 29, 2.5, 4),
        const Radius.circular(1),
      ),
      Paint()..color = AppColors.orange,
    );
  }

  void _drawWheel(Canvas canvas, Offset center, double rotationAngle) {
    // Tire
    canvas.drawCircle(center, 12.0, Paint()..color = AppColors.darkBlock);

    // Outer silver rim
    canvas.drawCircle(center, 7.5, Paint()..color = const Color(0xFFE2E8F0));

    // Inner rim dark contour
    canvas.drawCircle(center, 5.5, Paint()..color = AppColors.darkBlockLighter);

    // Center hub
    canvas.drawCircle(center, 2.5, Paint()..color = AppColors.darkBlock);

    // Rotating spokes
    final spokePaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1.0;
    for (int i = 0; i < 4; i++) {
      final angle = rotationAngle + i * (math.pi / 2);
      final p1 = Offset(center.dx + math.cos(angle) * 2.5, center.dy + math.sin(angle) * 2.5);
      final p2 = Offset(center.dx + math.cos(angle) * 6.5, center.dy + math.sin(angle) * 6.5);
      canvas.drawLine(p1, p2, spokePaint);
    }
  }

  void _drawCubeIcon(Canvas canvas, Offset center, double radius) {
    final cubePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.round;

    final cx = center.dx;
    final cy = center.dy;
    final r = radius;

    // Top face
    final top = Path()
      ..moveTo(cx, cy - r)
      ..lineTo(cx + r * 0.86, cy - r * 0.5)
      ..lineTo(cx, cy)
      ..lineTo(cx - r * 0.86, cy - r * 0.5)
      ..close();
    canvas.drawPath(top, cubePaint);

    // Left and right vertical edges
    canvas.drawLine(Offset(cx - r * 0.86, cy - r * 0.5), Offset(cx - r * 0.86, cy + r * 0.5), cubePaint);
    canvas.drawLine(Offset(cx + r * 0.86, cy - r * 0.5), Offset(cx + r * 0.86, cy + r * 0.5), cubePaint);
    canvas.drawLine(Offset(cx, cy), Offset(cx, cy + r), cubePaint);

    // Bottom edges
    canvas.drawLine(Offset(cx - r * 0.86, cy + r * 0.5), Offset(cx, cy + r), cubePaint);
    canvas.drawLine(Offset(cx + r * 0.86, cy + r * 0.5), Offset(cx, cy + r), cubePaint);
  }

  @override
  bool shouldRepaint(covariant DeliveryTruckScenePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
