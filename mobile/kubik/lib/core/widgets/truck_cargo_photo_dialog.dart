import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class TruckCargoPhotoDialog extends StatelessWidget {
  final String workshopName;
  final String address;
  final String bagsInfo;

  const TruckCargoPhotoDialog({
    super.key,
    this.workshopName = 'Цех «Айпери»',
    this.address = 'г. Бишкек, ул. Мамбетова 24 (Восток-5)',
    this.bagsInfo = '2 баула (текстиль / платья)',
  });

  static Future<void> show(
    BuildContext context, {
    String workshopName = 'Цех «Айпери»',
    String address = 'г. Бишкек, ул. Мамбетова 24 (Восток-5)',
    String bagsInfo = '2 баула (текстиль / платья)',
  }) {
    return showDialog(
      context: context,
      builder: (_) => TruckCargoPhotoDialog(
        workshopName: workshopName,
        address: address,
        bagsInfo: bagsInfo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.verified_rounded, color: AppColors.emeraldDark, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Фотофиксация погрузки',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        workshopName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Photo Preview Canvas
            Container(
              height: 170,
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _TruckBedPhotoPainter(),
                    ),
                  ),

                  // Geotag & Timestamp Overlay
                  Positioned(
                    top: 10,
                    left: 10,
                    right: 10,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.location_on_rounded, size: 12, color: AppColors.emerald),
                              SizedBox(width: 4),
                              Text(
                                'GPS: Мамбетова 24 • Восток-5',
                                style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            '17:40',
                            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // AI verified tag
                  Positioned(
                    bottom: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.emerald,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.auto_awesome, size: 12, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            'AI Проверка: Успешно',
                            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // AI Check Badges
            _buildCheckRow(Icons.check_circle_rounded, '2 баула закреплены стяжными ремнями'),
            const SizedBox(height: 6),
            _buildCheckRow(Icons.check_circle_rounded, 'Размещено: Вглубь кузова (Слот №1)'),
            const SizedBox(height: 6),
            _buildCheckRow(Icons.check_circle_rounded, 'Маркировка штрихкодов WB читаема'),
            const SizedBox(height: 16),

            // Close Button
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.electricBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                minimumSize: const Size.fromHeight(46),
                elevation: 0,
              ),
              child: const Text('Понятно', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppColors.emeraldDark, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _TruckBedPhotoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Porter truck bed interior (grey metal ribbed floor and wood sideboards)
    final bedPaint = Paint()..color = const Color(0xFF1E293B);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bedPaint);

    // Bed ribs
    final ribPaint = Paint()
      ..color = const Color(0xFF334155)
      ..strokeWidth = 2.0;
    for (double x = 20; x < w; x += 30) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), ribPaint);
    }

    // Two big strapped fabric bales (one dark blue, one grey-blue)
    void drawStrappedBale(double cx, double cy, double bw, double bh, Color color, String label) {
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: bw, height: bh),
        const Radius.circular(12),
      );
      canvas.drawRRect(rect, Paint()..color = color);

      // AI Bounding Box in neon emerald
      canvas.drawRRect(
        rect,
        Paint()
          ..color = AppColors.emerald
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );

      // Orange cargo tie-down strap
      canvas.drawLine(
        Offset(cx - bw / 2, cy),
        Offset(cx + bw / 2, cy),
        Paint()
          ..color = const Color(0xFFF97316)
          ..strokeWidth = 4.0,
      );

      // Tag
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(cx - tp.width / 2, cy - bh / 2 + 6));
    }

    drawStrappedBale(w * 0.35, h * 0.58, 110, 80, const Color(0xFF1D4ED8), 'Баул #1 (12 кг)');
    drawStrappedBale(w * 0.72, h * 0.58, 110, 80, const Color(0xFF2563EB), 'Баул #2 (15 кг)');
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
