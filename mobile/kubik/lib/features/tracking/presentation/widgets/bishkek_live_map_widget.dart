import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class BishkekMapPoint {
  final String id;
  final String name;
  final double x; // normalized 0.0 - 1.0
  final double y; // normalized 0.0 - 1.0
  final bool isCompleted;
  final bool isCurrent;
  final bool isFinish;

  const BishkekMapPoint({
    required this.id,
    required this.name,
    required this.x,
    required this.y,
    this.isCompleted = false,
    this.isCurrent = false,
    this.isFinish = false,
  });
}

class BishkekLiveMapWidget extends StatefulWidget {
  final int currentStepIndex;
  final double progressPercent;
  final String truckPlate;
  final String currentDistrict;

  const BishkekLiveMapWidget({
    super.key,
    required this.currentStepIndex,
    required this.progressPercent,
    this.truckPlate = '01KG 774 AB',
    this.currentDistrict = 'В пути к хабу',
  });

  @override
  State<BishkekLiveMapWidget> createState() => _BishkekLiveMapWidgetState();
}

class _BishkekLiveMapWidgetState extends State<BishkekLiveMapWidget> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  static const List<Offset> _routeCoordinates = [
    Offset(0.68, 0.58), // 1. Восток-5 (ул. Мамбетова)
    Offset(0.82, 0.68), // 2. Район ТЭЦ (ул. Шабдан Баатыра)
    Offset(0.80, 0.38), // 3. Аламедин-1 (ул. Салиева)
    Offset(0.18, 0.34), // 4. СЦ WB Абаканская (ул. Абаканская, 121)
  ];

  static const List<String> _pointNames = [
    'Восток-5',
    'ТЭЦ',
    'Аламедин-1',
    'СЦ Wildberries',
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Offset _getTruckPosition(double animProgress) {
    if (_routeCoordinates.length < 2) return _routeCoordinates.first;

    // Segment count
    final segments = _routeCoordinates.length - 1;
    final clamped = animProgress.clamp(0.0, 1.0);
    final scaled = clamped * segments;
    final segIndex = scaled.floor().clamp(0, segments - 1);
    final segFraction = scaled - segIndex;

    final pStart = _routeCoordinates[segIndex];
    final pEnd = _routeCoordinates[segIndex + 1];

    return Offset(
      pStart.dx + (pEnd.dx - pStart.dx) * segFraction,
      pStart.dy + (pEnd.dy - pStart.dy) * segFraction,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Map currentStepIndex (0..3) to target progress:
    // step 0: at point 0 (0.05)
    // step 1: between point 0 and 1 (0.33)
    // step 2: between point 1 and 2 (0.66)
    // step 3: at point 3 (1.0)
    final targetProgress = ((widget.currentStepIndex + 0.15) / 3).clamp(0.05, 1.0);

    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // 1. Interactive Stylized CustomPainter Map
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) {
              return TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.05, end: targetProgress),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeInOutCubic,
                builder: (context, animValue, _) {
                  final truckOffset = _getTruckPosition(animValue);

                  return CustomPaint(
                    size: Size.infinite,
                    painter: _BishkekMapPainter(
                      points: _routeCoordinates,
                      pointNames: _pointNames,
                      truckPosition: truckOffset,
                      currentStep: widget.currentStepIndex,
                      pulseValue: _pulseController.value,
                    ),
                  );
                },
              );
            },
          ),

          // 2. Top-Left Overlay: "GPS Live • Бишкек"
          Positioned(
            top: 10,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, _) {
                      return Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.emerald,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.emerald.withValues(alpha: 0.6 * (1 - _pulseController.value)),
                              blurRadius: 6 * _pulseController.value,
                              spreadRadius: 3 * _pulseController.value,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'GPS Live • Бишкек',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Top-Right Overlay: Recenter / Speed info
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.speed_rounded, size: 14, color: AppColors.electricBlue),
                  SizedBox(width: 4),
                  Text(
                    '38 км/ч',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.electricBlueDark,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 4. Bottom-Left Overlay: Porter Plate & Active Segment
          Positioned(
            bottom: 10,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.electricBlueLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.local_shipping_rounded, color: AppColors.electricBlue, size: 16),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Porter II • ${widget.truckPlate}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        widget.currentDistrict,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 5. Bottom-Right: Map 2GIS compass / navigation badge
          Positioned(
            bottom: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.95),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.navigation_rounded,
                size: 16,
                color: AppColors.electricBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BishkekMapPainter extends CustomPainter {
  final List<Offset> points;
  final List<String> pointNames;
  final Offset truckPosition;
  final int currentStep;
  final double pulseValue;

  _BishkekMapPainter({
    required this.points,
    required this.pointNames,
    required this.truckPosition,
    required this.currentStep,
    required this.pulseValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Draw Map Background (Cream/Grey)
    final bgPaint = Paint()..color = const Color(0xFFF1F5F9);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    // 2. Green Zones (Parks in Bishkek: Karagachevaya, Victory, Botanical)
    final parkPaint = Paint()
      ..color = const Color(0xFFDCFCE7)
      ..style = PaintingStyle.fill;

    // North Park (Karagachevaya)
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.45, h * 0.05, w * 0.35, h * 0.16), const Radius.circular(12)),
      parkPaint,
    );
    // South Park
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.30, h * 0.78, w * 0.25, h * 0.18), const Radius.circular(12)),
      parkPaint,
    );

    // 3. Waterway (Canal BChK - Bolshoi Chuysky Canal in north)
    final waterPaint = Paint()
      ..color = const Color(0xFFBAE6FD)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final canalPath = Path();
    canalPath.moveTo(0, h * 0.18);
    canalPath.cubicTo(w * 0.3, h * 0.16, w * 0.7, h * 0.22, w, h * 0.19);
    canvas.drawPath(canalPath, waterPaint);

    // Alamedin river (flowing north-south on east side)
    final riverPath = Path();
    riverPath.moveTo(w * 0.88, 0);
    riverPath.cubicTo(w * 0.86, h * 0.4, w * 0.90, h * 0.7, w * 0.87, h);
    canvas.drawPath(riverPath, waterPaint..strokeWidth = 2.5);

    // 4. Bishkek Arterial Street Grid
    final roadBorderPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    final roadFillPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    // Pr. Jibek Jolu (Northern major arterial)
    _drawRoad(canvas, Offset(0, h * 0.32), Offset(w, h * 0.32), roadBorderPaint, roadFillPaint);

    // Pr. Chuy (Central avenue)
    _drawRoad(canvas, Offset(0, h * 0.52), Offset(w, h * 0.52), roadBorderPaint, roadFillPaint);

    // Ul. Ahunbaeva (Southern avenue)
    _drawRoad(canvas, Offset(0, h * 0.74), Offset(w, h * 0.74), roadBorderPaint, roadFillPaint);

    // Ul. Shabdan Baatyr (Eastern arterial)
    _drawRoad(canvas, Offset(w * 0.76, 0), Offset(w * 0.76, h), roadBorderPaint, roadFillPaint);

    // Ul. Yunusalieva / Sovetskaya (Central arterial)
    _drawRoad(canvas, Offset(w * 0.50, 0), Offset(w * 0.50, h), roadBorderPaint, roadFillPaint);

    // Ul. Fuchika / Deng Xiaoping / Abakanskaya (Western arterial towards Wildberries)
    _drawRoad(canvas, Offset(w * 0.22, 0), Offset(w * 0.22, h), roadBorderPaint, roadFillPaint);

    // Secondary connecting streets
    final secondaryRoadPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    canvas.drawLine(Offset(w * 0.22, h * 0.32), Offset(0, h * 0.34), secondaryRoadPaint); // Abakanskaya
    canvas.drawLine(Offset(w * 0.65, h * 0.52), Offset(w * 0.76, h * 0.58), secondaryRoadPaint); // Mambetova
    canvas.drawLine(Offset(w * 0.76, h * 0.38), Offset(w, h * 0.38), secondaryRoadPaint); // Salieva

    // 5. Street Labels (Subtle grey typography)
    _drawStreetLabel(canvas, 'пр. Жибек Жолу', Offset(w * 0.32, h * 0.29));
    _drawStreetLabel(canvas, 'проспект Чүй', Offset(w * 0.32, h * 0.49));
    _drawStreetLabel(canvas, 'ул. Шабдан Баатыра', Offset(w * 0.77, h * 0.82), isVertical: true);
    _drawStreetLabel(canvas, 'ул. Абаканская (СЦ WB)', Offset(w * 0.04, h * 0.26));

    // 6. Draw Delivery Route Polyline
    final pixelPoints = points.map((p) => Offset(p.dx * w, p.dy * h)).toList();

    // Outer glow for route
    final routeGlowPaint = Paint()
      ..color = AppColors.electricBlue.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final routePaint = Paint()
      ..color = AppColors.electricBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final routePath = Path();
    routePath.moveTo(pixelPoints.first.dx, pixelPoints.first.dy);
    for (int i = 1; i < pixelPoints.length; i++) {
      // Connect points with smooth curve
      final p0 = pixelPoints[i - 1];
      final p1 = pixelPoints[i];
      final midX = (p0.dx + p1.dx) / 2;
      final midY = (p0.dy + p1.dy) / 2;
      routePath.quadraticBezierTo(p0.dx, p0.dy, midX, midY);
      routePath.lineTo(p1.dx, p1.dy);
    }

    canvas.drawPath(routePath, routeGlowPaint);
    canvas.drawPath(routePath, routePaint);

    // 7. Route Waypoint Pins (🟢 Восток-5, 🟢 ТЭЦ, ⚪ Аламедин-1, 🏁 СЦ WB)
    for (int i = 0; i < pixelPoints.length; i++) {
      final p = pixelPoints[i];
      final isCompleted = i <= currentStep;
      final isCurrent = i == currentStep;
      final isFinish = i == pixelPoints.length - 1;

      // Pin shadow
      canvas.drawCircle(
        Offset(p.dx, p.dy + 2),
        7,
        Paint()..color = Colors.black.withValues(alpha: 0.15),
      );

      // Outer pin ring
      Color pinColor;
      if (isFinish) {
        pinColor = const Color(0xFF9333EA); // Purple for WB
      } else if (isCompleted) {
        pinColor = AppColors.emerald;
      } else {
        pinColor = const Color(0xFF94A3B8);
      }

      canvas.drawCircle(
        p,
        isCurrent ? 8.5 : 7.0,
        Paint()..color = Colors.white,
      );

      canvas.drawCircle(
        p,
        isCurrent ? 6.5 : 5.0,
        Paint()..color = pinColor,
      );

      // Pin number or finish flag
      if (isFinish) {
        // Draw tiny checkered center
        canvas.drawCircle(p, 2.5, Paint()..color = Colors.white);
      } else {
        canvas.drawCircle(p, 2.0, Paint()..color = Colors.white);
      }

      // Point label pill
      _drawPointBadge(
        canvas,
        pointNames[i],
        p,
        isCompleted: isCompleted,
        isCurrent: isCurrent,
        isFinish: isFinish,
      );
    }

    // 8. Draw Animated Porter Truck Marker
    final truckPixel = Offset(truckPosition.dx * w, truckPosition.dy * h);

    // Radar pulse ring
    final radarRadius = 16.0 + (pulseValue * 14.0);
    final radarPaint = Paint()
      ..color = AppColors.electricBlue.withValues(alpha: 0.35 * (1.0 - pulseValue))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(truckPixel, radarRadius, radarPaint);

    // Truck background circle
    final truckBgPaint = Paint()
      ..color = AppColors.electricBlue
      ..style = PaintingStyle.fill;

    final truckBorderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    // Shadow
    canvas.drawCircle(
      Offset(truckPixel.dx, truckPixel.dy + 2),
      13,
      Paint()..color = Colors.black.withValues(alpha: 0.25),
    );

    canvas.drawCircle(truckPixel, 12, truckBgPaint);
    canvas.drawCircle(truckPixel, 12, truckBorderPaint);

    // Little truck icon / cabin representation inside marker
    final cabinPaint = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: truckPixel, width: 12, height: 9),
        const Radius.circular(2),
      ),
      cabinPaint,
    );
    // Truck bed window
    canvas.drawRect(
      Rect.fromLTWH(truckPixel.dx - 4, truckPixel.dy - 3, 3, 6),
      Paint()..color = AppColors.electricBlue,
    );
  }

  void _drawRoad(Canvas canvas, Offset p1, Offset p2, Paint border, Paint fill) {
    canvas.drawLine(p1, p2, border);
    canvas.drawLine(p1, p2, fill);
  }

  void _drawStreetLabel(Canvas canvas, String text, Offset position, {bool isVertical = false}) {
    final textSpan = TextSpan(
      text: text,
      style: const TextStyle(
        color: Color(0xFF94A3B8),
        fontSize: 9,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    )..layout();

    if (isVertical) {
      canvas.save();
      canvas.translate(position.dx, position.dy);
      canvas.rotate(-math.pi / 2);
      textPainter.paint(canvas, Offset.zero);
      canvas.restore();
    } else {
      textPainter.paint(canvas, position);
    }
  }

  void _drawPointBadge(
    Canvas canvas,
    String text,
    Offset point, {
    required bool isCompleted,
    required bool isCurrent,
    required bool isFinish,
  }) {
    final labelSpan = TextSpan(
      text: text,
      style: TextStyle(
        color: isFinish
            ? const Color(0xFF7E22CE)
            : isCurrent
                ? AppColors.electricBlueDark
                : isCompleted
                    ? AppColors.emeraldDark
                    : AppColors.textPrimary,
        fontSize: 10,
        fontWeight: FontWeight.w800,
      ),
    );

    final textPainter = TextPainter(
      text: labelSpan,
      textDirection: TextDirection.ltr,
    )..layout();

    final badgeWidth = textPainter.width + 12;
    const badgeHeight = 18.0;

    // Place badge above or below point
    final badgeX = (point.dx - badgeWidth / 2).clamp(4.0, 360.0);
    final badgeY = point.dy > 120 ? point.dy - badgeHeight - 10 : point.dy + 10;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(badgeX, badgeY, badgeWidth, badgeHeight),
      const Radius.circular(6),
    );

    // Background pill
    canvas.drawRRect(
      rect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.95)
        ..style = PaintingStyle.fill,
    );

    canvas.drawRRect(
      rect,
      Paint()
        ..color = isFinish
            ? const Color(0xFFD8B4FE)
            : isCurrent
                ? AppColors.electricBlue
                : isCompleted
                    ? AppColors.emerald
                    : AppColors.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = isCurrent ? 1.5 : 1.0,
    );

    textPainter.paint(canvas, Offset(badgeX + 6, badgeY + 2));
  }

  @override
  bool shouldRepaint(covariant _BishkekMapPainter oldDelegate) {
    return oldDelegate.currentStep != currentStep ||
        oldDelegate.truckPosition != truckPosition ||
        oldDelegate.pulseValue != pulseValue;
  }
}
