import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class JolCargoLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final bool isDark;
  final bool animate;

  const JolCargoLogo({
    super.key,
    this.size = 48,
    this.showText = false,
    this.isDark = false,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    final logoWidget = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.22),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.15) : AppColors.border,
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
            blurRadius: size * 0.18,
            offset: Offset(0, size * 0.05),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/images/jolcargo_logo.png',
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildVectorFallback(),
      ),
    );

    if (!showText) {
      return logoWidget;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        logoWidget,
        SizedBox(width: size * 0.25),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Jol',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppColors.electricBlue,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  'Cargo',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white12 : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: isDark ? Colors.white24 : AppColors.border,
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    'KUBIK.KG',
                    style: TextStyle(
                      color: isDark ? Colors.white70 : AppColors.textSecondary,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'Бишкек',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white60 : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVectorFallback() {
    return Container(
      color: const Color(0xFF0F172A),
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.7, size * 0.7),
          painter: _CleanCubePainter(),
        ),
      ),
    );
  }
}

class _CleanCubePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // Clean isometric cube top face
    final topPath = Path()
      ..moveTo(cx, cy - h * 0.42)
      ..lineTo(cx + w * 0.42, cy - h * 0.18)
      ..lineTo(cx, cy + h * 0.06)
      ..lineTo(cx - w * 0.42, cy - h * 0.18)
      ..close();
    canvas.drawPath(topPath, Paint()..color = const Color(0xFF38BDF8));

    // Left face
    final leftPath = Path()
      ..moveTo(cx - w * 0.42, cy - h * 0.18)
      ..lineTo(cx, cy + h * 0.06)
      ..lineTo(cx, cy + h * 0.45)
      ..lineTo(cx - w * 0.42, cy + h * 0.22)
      ..close();
    canvas.drawPath(leftPath, Paint()..color = const Color(0xFF1E3A8A));

    // Right face
    final rightPath = Path()
      ..moveTo(cx, cy + h * 0.06)
      ..lineTo(cx + w * 0.42, cy - h * 0.18)
      ..lineTo(cx + w * 0.42, cy + h * 0.22)
      ..lineTo(cx, cy + h * 0.45)
      ..close();
    canvas.drawPath(rightPath, Paint()..color = const Color(0xFF0D9488));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
