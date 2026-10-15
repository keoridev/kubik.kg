import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/jolcargo_logo.dart';

class SplashScreen extends StatefulWidget {
  final Duration duration;

  const SplashScreen({
    super.key,
    this.duration = const Duration(milliseconds: 2400),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _mainController;
  late Animation<double> _pulseAnimation;

  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _textFadeAnimation;
  late Animation<double> _progressAnimation;

  int _stageIndex = 0;
  final List<String> _stages = [
    'Инициализация коридоров Бишкека...',
    'Синхронизация слотов в кузовах Porter...',
    'Подключение GPS Live и Escrow-защиты...',
    'Маршруты готовы к отправке!',
  ];

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFF080C14),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    _mainController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _pulseAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0.0, end: 1.0), weight: 25),
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 0.2), weight: 25),
      TweenSequenceItem(tween: Tween<double>(begin: 0.2, end: 1.0), weight: 25),
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 0.5), weight: 25),
    ]).animate(CurvedAnimation(parent: _mainController, curve: Curves.easeInOut));

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.3, end: 1.1)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 60,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.1, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 40,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.65),
      ),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.0, 0.35, curve: Curves.easeIn),
    );

    _textFadeAnimation = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.35, 0.75, curve: Curves.easeOut),
    );

    _progressAnimation = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.2, 0.95, curve: Curves.easeInOutCubic),
    );

    _mainController.addListener(() {
      final progress = _mainController.value;
      final newStage = (progress * _stages.length).floor().clamp(0, _stages.length - 1);
      if (newStage != _stageIndex) {
        setState(() => _stageIndex = newStage);
      }
    });

    _mainController.forward().then((_) {
      if (mounted) {
        _proceedToHome();
      }
    });
  }

  void _proceedToHome() {
    HapticFeedback.mediumImpact();
    // Reset status bar to dark icons for main app
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
    if (mounted) {
      context.go('/');
    }
  }

  @override
  void dispose() {
    _mainController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080C14),
      body: Stack(
        children: [
          // 1. Ambient Background Glows & Particles
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _mainController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _SplashBackgroundPainter(
                    pulse: _pulseAnimation.value,
                  ),
                );
              },
            ),
          ),

          // 2. Skip Button in top right
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextButton(
                  onPressed: _proceedToHome,
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Пропустить',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 10),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 3. Central Brand Entrance (Hero)
          Center(
            child: AnimatedBuilder(
              animation: _mainController,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Pulsing Halo behind the 3D logo
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            // Outer Expanding Glow Ring
                            Transform.scale(
                              scale: 1.0 + (_pulseAnimation.value * 0.15),
                              child: Container(
                                width: 140,
                                height: 140,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      AppColors.electricBlue.withValues(alpha: 0.4),
                                      AppColors.emerald.withValues(alpha: 0.15),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            // Official JolCargo Kubik Generated Logo
                            const Hero(
                              tag: 'jolcargo_logo_hero',
                              child: JolCargoLogo(
                                size: 110,
                                isDark: true,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Title: JolCargo
                        FadeTransition(
                          opacity: _textFadeAnimation,
                          child: Column(
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'Jol',
                                    style: TextStyle(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.electricBlue,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const Text(
                                    'Cargo',
                                    style: TextStyle(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [AppColors.electricBlue, AppColors.emerald],
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'KUBIK',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Умная швейная логистика Бишкека',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Сборные рейсы • Дордой • Wildberries • Мадина',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.45),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // 4. Bottom Kinetic Progress Bar & Status Text
          Positioned(
            left: 28,
            right: 28,
            bottom: 40,
            child: AnimatedBuilder(
              animation: _mainController,
              builder: (context, _) {
                return FadeTransition(
                  opacity: _textFadeAnimation,
                  child: Column(
                    children: [
                      // Stage label
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: Text(
                          _stages[_stageIndex],
                          key: ValueKey<int>(_stageIndex),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Progress Bar
                      Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: _progressAnimation.value.clamp(0.05, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.electricBlue,
                                    AppColors.emerald,
                                    Colors.white,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(3),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.electricBlue.withValues(alpha: 0.8),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Version & Bishkek badge
                      Text(
                        'v1.0.0 • Бишкек 2026',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.3),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashBackgroundPainter extends CustomPainter {
  final double pulse;

  _SplashBackgroundPainter({required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.42);

    // Deep radial ambient glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.electricBlue.withValues(alpha: 0.18 + (pulse * 0.06)),
          const Color(0xFF080C14).withValues(alpha: 0.0),
        ],
        stops: const [0.0, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.7));

    canvas.drawCircle(center, size.width * 0.7, glowPaint);

    // Dynamic grid lines with subtle opacity
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.03 + (pulse * 0.015))
      ..strokeWidth = 1.0;

    const step = 44.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    // Glowing micro dots at intersections
    final dotPaint = Paint()..color = AppColors.electricBlue.withValues(alpha: 0.2 + (pulse * 0.2));
    final random = math.Random(42);
    for (int i = 0; i < 24; i++) {
      final x = (random.nextDouble() * size.width);
      final y = (random.nextDouble() * size.height);
      final radius = 1.2 + (random.nextDouble() * 1.5);
      canvas.drawCircle(Offset(x, y), radius, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SplashBackgroundPainter oldDelegate) =>
      oldDelegate.pulse != pulse;
}
