import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class AiCargoScannerSheet extends StatefulWidget {
  final ValueChanged<int> onApplyCount;

  const AiCargoScannerSheet({
    super.key,
    required this.onApplyCount,
  });

  static Future<void> show(BuildContext context, {required ValueChanged<int> onApplyCount}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AiCargoScannerSheet(onApplyCount: onApplyCount),
    );
  }

  @override
  State<AiCargoScannerSheet> createState() => _AiCargoScannerSheetState();
}

class _AiCargoScannerSheetState extends State<AiCargoScannerSheet> with SingleTickerProviderStateMixin {
  late AnimationController _scanController;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.electricBlueLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.auto_awesome, color: AppColors.electricBlue, size: 22),
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI-оценка объема груза',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Компьютерное зрение JolCargo Vision',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Scanning Viewfinder Area (Height: 180)
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                // Stylized Simulated Workshop Warehouse with bales
                Positioned.fill(
                  child: CustomPaint(
                    painter: _SimulatedBalesPainter(),
                  ),
                ),

                // Animated Neon Scanning Laser Line
                AnimatedBuilder(
                  animation: _scanController,
                  builder: (context, _) {
                    return Positioned(
                      top: 170 * _scanController.value,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.electricBlue.withValues(alpha: 0.8),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                          gradient: const LinearGradient(
                            colors: [
                              Colors.transparent,
                              AppColors.electricBlue,
                              Colors.white,
                              AppColors.electricBlue,
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),

                // AI Detection Bounding Boxes & Tags
                _buildDetectionBox(left: 30, top: 35, width: 65, height: 50, label: 'Баул #1 (ткань)'),
                _buildDetectionBox(left: 105, top: 25, width: 70, height: 55, label: 'Баул #2'),
                _buildDetectionBox(left: 185, top: 40, width: 65, height: 50, label: 'Баул #3'),
                _buildDetectionBox(left: 20, top: 95, width: 75, height: 60, label: 'Баул #4'),
                _buildDetectionBox(left: 105, top: 90, width: 80, height: 65, label: 'Баул #5'),
                _buildDetectionBox(left: 195, top: 100, width: 70, height: 55, label: 'Баул #6'),
                _buildDetectionBox(left: 270, top: 60, width: 65, height: 60, label: 'Баул #7'),

                // Confidence floating pill top right
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.emerald.withValues(alpha: 0.5)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle, size: 12, color: AppColors.emerald),
                        SizedBox(width: 4),
                        Text(
                          'Точность: 98.4%',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Analysis Results Card (Requested by user)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.electricBlueLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.electricBlue.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.analytics_rounded, size: 20, color: AppColors.electricBlueDark),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Распознано: 7 баулов (~2.4 м³)',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Рекомендовано: 2 места в кузове Porter (Слот 1 + Слот 2)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.electricBlueDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'В 1 слот помещается 4 баула. 7 мешков займут ровно 2 слота. Оставшиеся 4 слота заполнят другие швейники.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Economy preview pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.emeraldLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.savings_rounded, size: 18, color: AppColors.emeraldDark),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Тариф за 2 места: 850 сом (вместо 1 300 сом за весь кузов • Выгода 450 с)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.emeraldDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Action Button: "Применить (2 места • 850 сом)"
          ElevatedButton.icon(
            onPressed: () {
              widget.onApplyCount(7);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('AI установил 7 мешков: выделено 2 слота в кузове (850 сом)'),
                  backgroundColor: AppColors.emeraldDark,
                  duration: Duration(seconds: 3),
                ),
              );
            },
            icon: const Icon(Icons.check_rounded, size: 20),
            label: const Text(
              'Применить (2 места • 850 сом)',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.electricBlue,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetectionBox({
    required double left,
    required double top,
    required double width,
    required double height,
    required String label,
  }) {
    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.emerald, width: 1.5),
          color: AppColors.emerald.withValues(alpha: 0.12),
        ),
        padding: const EdgeInsets.all(2),
        alignment: Alignment.topLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
          decoration: BoxDecoration(
            color: AppColors.emerald,
            borderRadius: BorderRadius.circular(3),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 8,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _SimulatedBalesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Dark warehouse floor and wall
    final wallPaint = Paint()..color = const Color(0xFF1E293B);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h * 0.6), wallPaint);

    final floorPaint = Paint()..color = const Color(0xFF0F172A);
    canvas.drawRect(Rect.fromLTWH(0, h * 0.6, w, h * 0.4), floorPaint);

    // Floor perspective lines
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(0, h * 0.6), Offset(w, h * 0.6), linePaint);
    canvas.drawLine(Offset(w * 0.3, h * 0.6), Offset(w * 0.1, h), linePaint);
    canvas.drawLine(Offset(w * 0.7, h * 0.6), Offset(w * 0.9, h), linePaint);

    // Bales representation (rounded sacks with fabric texture)
    void drawBale(double cx, double cy, double bw, double bh, Color color) {
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: bw, height: bh),
        const Radius.circular(10),
      );
      // Sack body
      canvas.drawRRect(rect, Paint()..color = color);

      // Strap line across bag
      canvas.drawLine(
        Offset(cx - bw / 2 + 6, cy),
        Offset(cx + bw / 2 - 6, cy),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.3)
          ..strokeWidth = 2.0,
      );

      // Barcode tag
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - 10, cy - 8, 20, 10),
          const Radius.circular(2),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.85),
      );
    }

    // Stacked sacks in sewing workshop
    drawBale(w * 0.20, h * 0.35, 60, 45, const Color(0xFF334155));
    drawBale(w * 0.45, h * 0.30, 65, 50, const Color(0xFF475569));
    drawBale(w * 0.70, h * 0.36, 60, 45, const Color(0xFF334155));

    // Front row sacks
    drawBale(w * 0.18, h * 0.70, 70, 55, const Color(0xFF2563EB).withValues(alpha: 0.7));
    drawBale(w * 0.45, h * 0.68, 75, 60, const Color(0xFF3B82F6).withValues(alpha: 0.7));
    drawBale(w * 0.72, h * 0.72, 68, 52, const Color(0xFF2563EB).withValues(alpha: 0.7));
    drawBale(w * 0.90, h * 0.52, 62, 50, const Color(0xFF475569));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
