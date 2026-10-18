import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/delivery_truck_scene_painter.dart';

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

  // Staggered Animations
  late Animation<double> _mapFade;
  late Animation<double> _mapScale;
  late Animation<double> _truckProgress;

  late Animation<double> _titleFade;
  late Animation<Offset> _titleSlide;
  late Animation<double> _badgeScale;

  late Animation<double> _subtitleFade;
  late Animation<Offset> _subtitleSlide;

  late Animation<double> _bottomFade;
  late Animation<double> _progressAnimation;

  int _stageIndex = 0;
  final List<String> _stages = [
    'Сбор партий: Восток-5 (Цех)...',
    'Porter II в пути: пр. Чуй ➔ ТЭЦ...',
    'Escrow-защита & WB накладные...',
    'Доставлено на СЦ Wildberries ✓',
  ];

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    _mainController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    // 1. Delivery card surfaces smoothly
    _mapFade = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.00, 0.35, curve: Curves.easeIn),
    );

    _mapScale = Tween<double>(begin: 0.90, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.05, 0.45, curve: Curves.easeOutBack),
      ),
    );

    // 2. Porter truck cruises smoothly along the route
    _truckProgress = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.10, 0.92, curve: Curves.easeInOutCubic),
    );

    // 3. Jolgo typography cascade
    _titleFade = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.25, 0.55, curve: Curves.easeIn),
    );

    _titleSlide = Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.25, 0.60, curve: Curves.easeOutCubic),
      ),
    );

    _badgeScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.38, 0.68, curve: Curves.easeOutBack),
      ),
    );

    _subtitleFade = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.38, 0.68, curve: Curves.easeIn),
    );

    _subtitleSlide = Tween<Offset>(begin: const Offset(0, 0.30), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.38, 0.70, curve: Curves.easeOutCubic),
      ),
    );

    // 4. Bottom status and progress
    _bottomFade = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.18, 0.48, curve: Curves.easeIn),
    );

    _progressAnimation = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.10, 0.94, curve: Curves.easeInOutCubic),
    );

    _mainController.addListener(() {
      final progress = _mainController.value;
      final newStage = (progress * _stages.length).floor().clamp(0, _stages.length - 1);
      if (newStage != _stageIndex) {
        HapticFeedback.selectionClick();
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
    HapticFeedback.lightImpact();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
    if (!mounted) return;
    try {
      context.go('/');
    } catch (_) {
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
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
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // 1. Top Bar with Minimalist Skip Button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextButton(
                  onPressed: _proceedToHome,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: AppColors.border),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Пропустить',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_ios_rounded, size: 10, color: AppColors.textSecondary),
                    ],
                  ),
                ),
              ),
            ),

            // 2. Centerpiece: Animated Delivery Scene with Cruising Porter Truck + Jolgo Brand
            Center(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: AnimatedBuilder(
                    animation: _mainController,
                    builder: (context, _) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Vector Delivery Truck & Route Scene Card
                          FadeTransition(
                            opacity: _mapFade,
                            child: ScaleTransition(
                              scale: _mapScale,
                              child: Container(
                                width: double.infinity,
                                height: 200,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: AppColors.border, width: 1.2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(24),
                                  child: CustomPaint(
                                    size: Size.infinite,
                                    painter: DeliveryTruckScenePainter(
                                      progress: _truckProgress.value,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Typography: Jolgo Title + Badge
                          FadeTransition(
                            opacity: _titleFade,
                            child: SlideTransition(
                              position: _titleSlide,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    const Text(
                                      'Jol',
                                      style: TextStyle(
                                        fontSize: 36,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.electricBlue,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    const Text(
                                      'go',
                                      style: TextStyle(
                                        fontSize: 36,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.textPrimary,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    const SizedBox(width: 10),

                                    // Clean Logistics Badge
                                    ScaleTransition(
                                      scale: _badgeScale,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                                        decoration: BoxDecoration(
                                          color: AppColors.electricBlueLight,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: AppColors.electricBlue.withValues(alpha: 0.3)),
                                        ),
                                        child: const Text(
                                          'CARGO • KUBIK',
                                          style: TextStyle(
                                            color: AppColors.electricBlue,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.8,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Subtitle: Jolgo • Delivery by Route
                          FadeTransition(
                            opacity: _subtitleFade,
                            child: SlideTransition(
                              position: _subtitleSlide,
                              child: const Column(
                                children: [
                                  Text(
                                    'Умная доставка сборных грузов по Кыргызстану',
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Восток-5 ➔ Porter II ➔ СЦ Wildberries',
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),

            // 3. Bottom Precision Progress Line with Animated Stage Ticker
            Positioned(
              left: 24,
              right: 24,
              bottom: 32,
              child: AnimatedBuilder(
                animation: _mainController,
                builder: (context, _) {
                  return FadeTransition(
                    opacity: _bottomFade,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Animated Stage Ticker
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          transitionBuilder: (Widget child, Animation<double> animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0.0, 0.45),
                                  end: Offset.zero,
                                ).animate(CurvedAnimation(
                                  parent: animation,
                                  curve: Curves.easeOutCubic,
                                )),
                                child: child,
                              ),
                            );
                          },
                          child: SizedBox(
                            key: ValueKey<int>(_stageIndex),
                            width: double.infinity,
                            child: Text(
                              _stageIndex == _stages.length - 1
                                  ? '✓  ${_stages[_stageIndex]}'
                                  : '●  ${_stages[_stageIndex]}',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: _stageIndex == _stages.length - 1
                                    ? AppColors.electricBlue
                                    : AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Precision 4px Progress Track with Leading Edge Dot
                        Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: _progressAnimation.value.clamp(0.04, 1.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.electricBlue,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: Container(
                                    width: 5,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.85),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Dual status: Hubs & Percentage
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Flexible(
                              child: Text(
                                'Бишкек • WB / Дордой',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${(_progressAnimation.value * 100).toInt()}%',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
