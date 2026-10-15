import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:kubik/core/theme/app_colors.dart';
import 'package:kubik/core/widgets/truck_cargo_photo_dialog.dart';
import 'package:kubik/features/auth/cubit/auth_cubit.dart';
import 'package:kubik/features/auth/cubit/auth_state.dart';

class WorkshopPickupItem {
  final int step;
  final String workshopName;
  final String district;
  final String address;
  final String phone;
  final String pickupAction; // e.g. "Забрать: 2 баула"
  final String placementAction; // e.g. "Поставить: ВГЛУБЬ КУЗОВА"
  final bool isDone;
  final bool isCurrent;
  final String? photoPath;
  final String? landmark;
  final bool hasWbPass;
  final bool isWbPassAttached;

  const WorkshopPickupItem({
    required this.step,
    required this.workshopName,
    required this.district,
    required this.address,
    required this.phone,
    required this.pickupAction,
    required this.placementAction,
    this.isDone = false,
    this.isCurrent = false,
    this.photoPath,
    this.landmark,
    this.hasWbPass = false,
    this.isWbPassAttached = false,
  });

  WorkshopPickupItem copyWith({
    bool? isDone,
    bool? isCurrent,
    String? photoPath,
    String? landmark,
    bool? hasWbPass,
    bool? isWbPassAttached,
  }) {
    return WorkshopPickupItem(
      step: step,
      workshopName: workshopName,
      district: district,
      address: address,
      phone: phone,
      pickupAction: pickupAction,
      placementAction: placementAction,
      isDone: isDone ?? this.isDone,
      isCurrent: isCurrent ?? this.isCurrent,
      photoPath: photoPath ?? this.photoPath,
      landmark: landmark ?? this.landmark,
      hasWbPass: hasWbPass ?? this.hasWbPass,
      isWbPassAttached: isWbPassAttached ?? this.isWbPassAttached,
    );
  }
}

class DriverModeScreen extends StatefulWidget {
  const DriverModeScreen({super.key});

  @override
  State<DriverModeScreen> createState() => _DriverModeScreenState();
}

class _DriverModeScreenState extends State<DriverModeScreen> {
  Timer? _timer;
  int _remainingSeconds = 600; // 10:00
  bool _isTimerRunning = false;
  final ImagePicker _picker = ImagePicker();

  late List<WorkshopPickupItem> _pickups;

  @override
  void initState() {
    super.initState();
    _pickups = [
      const WorkshopPickupItem(
        step: 1,
        workshopName: 'Цех "Айпери"',
        district: 'Восток-5',
        address: 'ул. Мамбетова 24',
        phone: '+996 700 889 123',
        pickupAction: 'Забрать: 2 баула',
        placementAction: 'Поставить: ВГЛУБЬ КУЗОВА',
        isDone: true,
        isCurrent: false,
      ),
      const WorkshopPickupItem(
        step: 2,
        workshopName: 'Цех "StyleKG"',
        district: 'Район ТЭЦ',
        address: 'ул. Шабдан Баатыра 10, ворота №2',
        phone: '+996 705 342 981',
        pickupAction: 'Забрать: 4 коробки',
        placementAction: 'Поставить: В ЦЕНТР',
        isDone: false,
        isCurrent: true,
        landmark: 'Синие ворота за АЗС, позвонить за 5 мин',
        hasWbPass: true,
        isWbPassAttached: false,
      ),
      const WorkshopPickupItem(
        step: 3,
        workshopName: 'Швейный цех "Бермет"',
        district: 'Аламедин-1',
        address: 'ул. Салиева 102',
        phone: '+996 550 441 228',
        pickupAction: 'Забрать: 1 баул',
        placementAction: 'Поставить: У ДВЕРЕЙ',
        isDone: false,
        isCurrent: false,
      ),
    ];
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleCountdownTimer() {
    if (_isTimerRunning) {
      _timer?.cancel();
      setState(() => _isTimerRunning = false);
    } else {
      setState(() => _isTimerRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingSeconds > 0) {
          setState(() => _remainingSeconds--);
        } else {
          timer.cancel();
          setState(() => _isTimerRunning = false);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Бесплатное ожидание 10 минут завершено.'),
                backgroundColor: AppColors.orangeDark,
              ),
            );
          }
        }
      });
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isTimerRunning = false;
      _remainingSeconds = 600;
    });
  }

  String _formatTimer(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _makePhoneCall(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri.parse('tel:$cleanPhone');
    try {
      final launched = await launchUrl(uri);
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Номер цеха: $phone')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Номер цеха: $phone')),
        );
      }
    }
  }

  Future<void> _openNavigation(String address) async {
    final query = Uri.encodeComponent('Бишкек $address');
    final uri = Uri.parse('https://2gis.kg/bishkek/search/$query');
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Адрес цеха: $address')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Адрес цеха: $address')),
        );
      }
    }
  }

  Future<void> _openCameraAndAccept(WorkshopPickupItem item) async {
    String? capturedPath;

    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (photo != null) {
        capturedPath = photo.path;
      }
    } catch (e) {
      debugPrint('Camera notice: $e');
    }

    if (!mounted) return;

    // Show quick confirmation sheet/dialog
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.emerald, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Приемка: ${item.workshopName}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (capturedPath != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.file(
                  File(capturedPath),
                  height: 140,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 12),
            ],
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.pickupAction,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.placementAction,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.electricBlueDark),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Груз сверен и погружен в кузов. Деньги будут зачислены на баланс.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Отмена', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() {
                _pickups = _pickups.map((p) {
                  if (p.step == item.step) {
                    return p.copyWith(isDone: true, isCurrent: false, photoPath: capturedPath);
                  }
                  if (p.step == item.step + 1) {
                    return p.copyWith(isCurrent: true);
                  }
                  return p;
                }).toList();
              });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Точка "${item.workshopName}" успешно загружена!'),
                  backgroundColor: AppColors.emeraldDark,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.electricBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              minimumSize: const Size(140, 46),
            ),
            child: const Text('Подтвердить', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Driver Profile & Earnings Card (Light Kaspi/Yandex style)
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, authState) {
              final user = authState.user;
              final driverName = user?.driver?.fullName ?? 'Азамат Касымов';
              final truckInfo = '${user?.driver?.truckModel ?? "Hyundai Porter II"} • ${user?.driver?.plateNumber ?? "01KG 774 AB"}';

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.electricBlueLight,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.local_shipping_rounded, color: AppColors.electricBlue, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                driverName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                truckInfo,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.emeraldLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'На линии',
                            style: TextStyle(
                              color: AppColors.emeraldDark,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(color: AppColors.border, height: 1),
                    const SizedBox(height: 12),

                    // Earnings Display
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Заработок за рейс:',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  '1 500 сом',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textPrimary,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.emeraldLight,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                '+25% к обычному тарифу',
                                style: TextStyle(
                                  color: AppColors.emeraldDark,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: const LinearProgressIndicator(
                        value: 5 / 6,
                        minHeight: 8,
                        backgroundColor: AppColors.background,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.electricBlue),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Занято 5 из 6 мест (83% объема кузова)',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              );
            },
          ),

          // 2. Compact Waiting Card ("Ожидание у ворот: 10:00 (бесплатно)" + button "Я подъехал к воротам")
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _isTimerRunning ? AppColors.electricBlue : AppColors.border,
                width: _isTimerRunning ? 1.8 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            size: 20,
                            color: _isTimerRunning ? AppColors.electricBlue : AppColors.orangeDark,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _isTimerRunning
                                  ? 'Ожидание: ${_formatTimer(_remainingSeconds)}'
                                  : 'Ожидание у ворот: 10:00 (бесплатно)',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: _isTimerRunning ? AppColors.electricBlueDark : AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _isTimerRunning ? 'Идет отсчет бесплатного ожидания' : 'Швейники выносят груз к воротам',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _toggleCountdownTimer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isTimerRunning ? AppColors.textPrimary : AppColors.electricBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    minimumSize: const Size(120, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: Text(
                    _isTimerRunning ? 'Пауза' : 'Я у ворот',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
                if (_isTimerRunning || _remainingSeconds != 600) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: _resetTimer,
                    icon: const Icon(Icons.refresh, size: 20, color: AppColors.textSecondary),
                    tooltip: 'Сбросить таймер',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 3. Section Title
          const Text(
            'Точки сбора груза',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 10),

          // 4. Workshop Pickup Cards
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _pickups.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = _pickups[index];
              return _buildWorkshopCard(context, item);
            },
          ),
        ],
      ),
    );
  }

  void _toggleWbPass(WorkshopPickupItem item) {
    final newAttached = !item.isWbPassAttached;
    setState(() {
      _pickups = _pickups.map((p) {
        if (p.step == item.step) {
          return p.copyWith(isWbPassAttached: newAttached);
        }
        return p;
      }).toList();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              newAttached ? Icons.check_circle_rounded : Icons.info_outline_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                newAttached
                    ? 'Пропуск склада WB (#WB-88491) прикреплен к рейсу'
                    : 'Пропуск склада WB откреплен',
              ),
            ),
          ],
        ),
        backgroundColor: newAttached ? AppColors.emeraldDark : AppColors.textPrimary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildWorkshopCard(BuildContext context, WorkshopPickupItem item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: item.isDone
              ? AppColors.emerald
              : item.isCurrent
                  ? AppColors.electricBlue
                  : AppColors.border,
          width: item.isCurrent || item.isDone ? 1.8 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: Point number, Workshop Name, Status
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: item.isDone
                    ? AppColors.emerald
                    : item.isCurrent
                        ? AppColors.electricBlue
                        : AppColors.border,
                child: Text(
                  '${item.step}',
                  style: TextStyle(
                    color: item.isDone || item.isCurrent ? Colors.white : AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.workshopName,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${item.district} • ${item.address}',
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: item.isDone
                      ? AppColors.emeraldLight
                      : item.isCurrent
                          ? AppColors.electricBlueLight
                          : AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (item.isDone) ...[
                      const Icon(Icons.check_circle_rounded, size: 12, color: AppColors.emeraldDark),
                      const SizedBox(width: 4),
                    ] else if (item.isCurrent) ...[
                      const Icon(Icons.radio_button_checked_rounded, size: 12, color: AppColors.electricBlueDark),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      item.isDone ? 'Загружено' : item.isCurrent ? 'Текущая точка' : 'Ожидает',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: item.isDone
                            ? AppColors.emeraldDark
                            : item.isCurrent
                                ? AppColors.electricBlueDark
                                : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Prominent & Clear Loading Instruction (Requested by user)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: item.isDone ? AppColors.emeraldLight.withValues(alpha: 0.3) : AppColors.electricBlueLight,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: item.isDone
                    ? AppColors.emerald.withValues(alpha: 0.3)
                    : AppColors.electricBlue.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.inventory_2_rounded,
                  size: 20,
                  color: item.isDone ? AppColors.emeraldDark : AppColors.electricBlue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '${item.pickupAction} • ',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        TextSpan(
                          text: item.placementAction,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: item.isDone ? AppColors.emeraldDark : AppColors.electricBlueDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Landmark (Ориентир для заезда во двор)
          if (item.landmark != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.explore_outlined, size: 16, color: Color(0xFFD97706)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ориентир: ${item.landmark}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF92400E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // WB Pass Button (Прикрепить пропуск склада WB)
          if (item.hasWbPass) ...[
            const SizedBox(height: 8),
            InkWell(
              onTap: () => _toggleWbPass(item),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: item.isWbPassAttached ? AppColors.emeraldLight : AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: item.isWbPassAttached ? AppColors.emerald : AppColors.border,
                    width: 1.2,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      item.isWbPassAttached ? Icons.verified_rounded : Icons.badge_outlined,
                      size: 18,
                      color: item.isWbPassAttached ? AppColors.emeraldDark : AppColors.electricBlue,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.isWbPassAttached
                            ? 'Пропуск склада WB прикреплен (#WB-88491)'
                            : 'Прикрепить пропуск склада WB',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: item.isWbPassAttached ? AppColors.emeraldDark : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Icon(
                      item.isWbPassAttached ? Icons.check_circle_rounded : Icons.attach_file_rounded,
                      size: 16,
                      color: item.isWbPassAttached ? AppColors.emeraldDark : AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Photo proof mini-card for completed pickups ("Цех Айпери" etc.)
          if (item.isDone) ...[
            const SizedBox(height: 8),
            InkWell(
              onTap: () => TruckCargoPhotoDialog.show(
                context,
                workshopName: item.workshopName,
                address: '${item.district} • ${item.address}',
                bagsInfo: item.pickupAction,
              ),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.emeraldLight.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.emerald.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.emerald,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.photo_camera_rounded, color: Colors.white, size: 18),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Фото в кузове (2 баула) • Проверено AI',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.emeraldDark,
                            ),
                          ),
                          Text(
                            'Нажмите, чтобы просмотреть фотоотчет заезда',
                            style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.emeraldDark),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),

          // 3 Working Action Buttons: Compact Square Phone (48x48), 2GIS, Camera / Accept
          Row(
            children: [
              // Compact Square Phone Button (48x48) with Icons.phone_in_talk
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.emeraldLight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.emerald, width: 1.5),
                ),
                child: IconButton(
                  onPressed: () => _makePhoneCall(item.phone),
                  icon: const Icon(Icons.phone_in_talk, color: AppColors.emeraldDark, size: 22),
                  tooltip: 'Позвонить в цех',
                  padding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(width: 8),

              // 2GIS Button (Expanded)
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  onPressed: () => _openNavigation(item.address),
                  icon: const Icon(Icons.near_me_rounded, size: 18, color: AppColors.electricBlue),
                  label: const Text('2GIS', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: AppColors.border, width: 1.2),
                    minimumSize: const Size.fromHeight(48),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Camera / Confirm Button (Expanded)
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed: item.isDone ? null : () => _openCameraAndAccept(item),
                  icon: const Icon(Icons.camera_alt_rounded, size: 18),
                  label: Text(
                    item.isDone ? 'Принято' : 'Камера и фото',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: item.isDone ? AppColors.border : AppColors.electricBlue,
                    foregroundColor: Colors.white,
                    disabledForegroundColor: AppColors.textSecondary,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

