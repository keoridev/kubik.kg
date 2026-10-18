import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/delivery_truck_scene_painter.dart';

class TruckAnimationScreen extends StatefulWidget {
  const TruckAnimationScreen({super.key});

  @override
  State<TruckAnimationScreen> createState() => _TruckAnimationScreenState();
}

class _TruckAnimationScreenState extends State<TruckAnimationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isLooping = true;
  double _speed = 1.0;

  final List<String> _stages = [
    'Сбор партий: Восток-5 (Швейный цех)...',
    'Porter II в пути: пр. Чуй ➔ ТЭЦ...',
    'Escrow-защита & WB накладные...',
    'Доставлено на СЦ Wildberries ✓',
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (_isLooping) {
          _controller.forward(from: 0.0);
        }
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    HapticFeedback.selectionClick();
    if (_controller.isAnimating) {
      _controller.stop();
    } else {
      if (_controller.value >= 1.0) {
        _controller.forward(from: 0.0);
      } else {
        _controller.forward();
      }
    }
    setState(() {});
  }

  void _setSpeed(double newSpeed) {
    HapticFeedback.selectionClick();
    setState(() {
      _speed = newSpeed;
      final currentVal = _controller.value;
      final wasAnimating = _controller.isAnimating;
      _controller.duration = Duration(milliseconds: (2800 / _speed).round());
      if (wasAnimating) {
        _controller.forward(from: currentVal);
      }
    });
  }

  void _jumpToProgress(double target) {
    HapticFeedback.selectionClick();
    _controller.stop();
    _controller.value = target;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Анимация доставки Jolgo',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              'Porter II • Маршрут Бишкека',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _isLooping ? 'Зацикливание вкл.' : 'Зацикливание выкл.',
            icon: Icon(
              _isLooping ? Icons.repeat_rounded : Icons.repeat_one_rounded,
              color: _isLooping ? AppColors.electricBlue : AppColors.textSecondary,
            ),
            onPressed: () {
              HapticFeedback.selectionClick();
              setState(() => _isLooping = !_isLooping);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final progress = _controller.value;
              final stageIndex = (progress * _stages.length).floor().clamp(0, _stages.length - 1);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Hero Animated Delivery Scene Card (Full Detail)
                  Container(
                    width: double.infinity,
                    height: 220,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.border, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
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
                          progress: progress,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 2. Jolgo Branding Card with Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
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
                                'go',
                                style: TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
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
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Умная доставка сборных грузов по Кыргызстану',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Восток-5 ➔ Porter II ➔ СЦ Wildberries',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Divider(height: 1, color: AppColors.border),
                        const SizedBox(height: 14),

                        // Current Stage Live Ticker
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: stageIndex == _stages.length - 1
                                    ? AppColors.emeraldLight
                                    : AppColors.electricBlueLight,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                stageIndex == _stages.length - 1
                                    ? Icons.check_circle_rounded
                                    : Icons.local_shipping_rounded,
                                size: 16,
                                color: stageIndex == _stages.length - 1
                                    ? AppColors.emerald
                                    : AppColors.electricBlue,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _stages[stageIndex],
                                style: TextStyle(
                                  color: stageIndex == _stages.length - 1
                                      ? AppColors.emeraldDark
                                      : AppColors.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${(progress * 100).toInt()}%',
                              style: const TextStyle(
                                color: AppColors.electricBlue,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. Interactive Inspection & Controls Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Управление воспроизведением',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Покадровый осмотр',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Progress Scrubbing Slider
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: AppColors.electricBlue,
                            inactiveTrackColor: AppColors.border,
                            thumbColor: AppColors.electricBlue,
                            overlayColor: AppColors.electricBlue.withValues(alpha: 0.15),
                            trackHeight: 4,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                          ),
                          child: Slider(
                            value: progress,
                            onChanged: (val) {
                              _controller.stop();
                              _controller.value = val;
                              setState(() {});
                            },
                          ),
                        ),

                        // Main Controls Row
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              IconButton.filledTonal(
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  _controller.forward(from: 0.0);
                                  setState(() {});
                                },
                                style: IconButton.styleFrom(
                                  backgroundColor: AppColors.background,
                                  foregroundColor: AppColors.textPrimary,
                                ),
                                tooltip: 'Сначала',
                                icon: const Icon(Icons.replay_rounded, size: 20),
                              ),
                              const SizedBox(width: 12),
                              ElevatedButton.icon(
                                onPressed: _togglePlayPause,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.electricBlue,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  elevation: 0,
                                ),
                                icon: Icon(
                                  _controller.isAnimating
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 22,
                                ),
                                label: Text(
                                  _controller.isAnimating ? 'Пауза' : 'Смотреть',
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                                ),
                              ),
                              const SizedBox(width: 12),
                              IconButton.filledTonal(
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _isLooping = !_isLooping);
                                },
                                style: IconButton.styleFrom(
                                  backgroundColor: _isLooping ? AppColors.electricBlueLight : AppColors.background,
                                  foregroundColor: _isLooping ? AppColors.electricBlue : AppColors.textSecondary,
                                ),
                                tooltip: 'Зацикливание',
                                icon: Icon(_isLooping ? Icons.repeat_rounded : Icons.repeat_one_rounded, size: 20),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Divider(height: 1, color: AppColors.border),
                        const SizedBox(height: 14),

                        // Speed selector
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            children: [
                              const Text(
                                'Скорость: ',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              for (final s in [0.5, 1.0, 2.0]) ...[
                                Padding(
                                  padding: const EdgeInsets.only(left: 6),
                                  child: ChoiceChip(
                                    label: Text('${s}x', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                                    selected: _speed == s,
                                    onSelected: (_) => _setSpeed(s),
                                    selectedColor: AppColors.electricBlue,
                                    labelStyle: TextStyle(
                                      color: _speed == s ? Colors.white : AppColors.textPrimary,
                                    ),
                                    backgroundColor: AppColors.background,
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Waypoint Jump Chips
                        const Text(
                          'Быстрый переход к чекпоинту:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            ActionChip(
                              avatar: const CircleAvatar(radius: 4, backgroundColor: AppColors.emerald),
                              label: const Text('1. Восток-5 (Цех)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                              onPressed: () => _jumpToProgress(0.12),
                              backgroundColor: AppColors.background,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: const BorderSide(color: AppColors.border),
                              ),
                            ),
                            ActionChip(
                              avatar: const CircleAvatar(radius: 4, backgroundColor: AppColors.electricBlue),
                              label: const Text('2. пр. Чуй / ТЭЦ', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                              onPressed: () => _jumpToProgress(0.52),
                              backgroundColor: AppColors.background,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: const BorderSide(color: AppColors.border),
                              ),
                            ),
                            ActionChip(
                              avatar: const CircleAvatar(radius: 4, backgroundColor: AppColors.darkBlock),
                              label: const Text('3. СЦ Wildberries', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                              onPressed: () => _jumpToProgress(0.95),
                              backgroundColor: AppColors.background,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: const BorderSide(color: AppColors.border),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 4. Vehicle Specs Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.info_outline_rounded, size: 16, color: AppColors.electricBlue),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Параметры грузовика и дизайна',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildSpecRow(
                          icon: Icons.local_shipping_outlined,
                          title: 'Транспорт',
                          value: 'Hyundai Porter II (белая кабина, синяя будка Jolgo, 6 слотов)',
                        ),
                        const SizedBox(height: 8),
                        _buildSpecRow(
                          icon: Icons.route_outlined,
                          title: 'Маршрут',
                          value: 'Восток-5 ➔ пр. Чуй ➔ ТЭЦ ➔ СЦ Wildberries',
                        ),
                        const SizedBox(height: 8),
                        _buildSpecRow(
                          icon: Icons.palette_outlined,
                          title: 'Цвета проекта',
                          value: 'Electric Blue (#2563EB), Dark Slate (#0F172A), Emerald (#10B981)',
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSpecRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontFamily: 'Inter'),
              children: [
                TextSpan(text: '$title: ', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
