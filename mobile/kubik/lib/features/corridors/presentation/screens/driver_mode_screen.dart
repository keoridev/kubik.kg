import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kubik/core/theme/app_colors.dart';
import 'package:kubik/features/auth/cubit/auth_cubit.dart';
import 'package:kubik/features/auth/cubit/auth_state.dart';

class WorkshopPickupItem {
  final int step;
  final String workshopName;
  final String district;
  final String address;
  final String phone;
  final String slotsLabel; // e.g. "Слоты A1, A2 (вглубь к кабине)"
  final String cargoDesc;  // e.g. "2 баула WB (50 кг)"
  final bool isDone;
  final bool isCurrent;

  const WorkshopPickupItem({
    required this.step,
    required this.workshopName,
    required this.district,
    required this.address,
    required this.phone,
    required this.slotsLabel,
    required this.cargoDesc,
    this.isDone = false,
    this.isCurrent = false,
  });

  WorkshopPickupItem copyWith({bool? isDone, bool? isCurrent}) {
    return WorkshopPickupItem(
      step: step,
      workshopName: workshopName,
      district: district,
      address: address,
      phone: phone,
      slotsLabel: slotsLabel,
      cargoDesc: cargoDesc,
      isDone: isDone ?? this.isDone,
      isCurrent: isCurrent ?? this.isCurrent,
    );
  }
}

class DriverModeScreen extends StatefulWidget {
  const DriverModeScreen({super.key});

  @override
  State<DriverModeScreen> createState() => _DriverModeScreenState();
}

class _DriverModeScreenState extends State<DriverModeScreen> {
  // Timer state for 10:00 countdown
  Timer? _timer;
  int _remainingSeconds = 600; // 10 minutes = 600 seconds
  bool _isTimerRunning = false;

  late List<WorkshopPickupItem> _pickups;

  @override
  void initState() {
    super.initState();
    _pickups = [
      const WorkshopPickupItem(
        step: 1,
        workshopName: 'Цех "Айпери"',
        district: 'Восток-5',
        address: 'ул. Мамбетова 24, 2 этаж',
        phone: '+996 700 889 123',
        slotsLabel: 'Слоты A1, A2 (вглубь к кабине)',
        cargoDesc: '2 баула WB (50 кг)',
        isDone: true,
        isCurrent: false,
      ),
      const WorkshopPickupItem(
        step: 2,
        workshopName: 'Цех "StyleKG"',
        district: 'Район ТЭЦ',
        address: 'ул. Шабдан Баатыра 10, ворота №2',
        phone: '+996 705 342 981',
        slotsLabel: 'Слоты B1, B2 (центр кузова)',
        cargoDesc: '4 коробки 60×40×40 (45 кг)',
        isDone: false,
        isCurrent: true,
      ),
      const WorkshopPickupItem(
        step: 3,
        workshopName: 'Швейный цех "Бермет"',
        district: 'Аламедин-1',
        address: 'ул. Салиева 102 (вход со двора)',
        phone: '+996 550 441 228',
        slotsLabel: 'Слот C1 (у задней двери • LIFO)',
        cargoDesc: '1 баул (22 кг)',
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
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Бесплатное ожидание 10 минут истекло. Начинается платный простой 5 сом/мин.'),
              backgroundColor: AppColors.orangeDark,
            ),
          );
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

  void _onScanAndPhotoPressed(WorkshopPickupItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(Icons.qr_code_scanner, color: AppColors.emerald),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Приемка: ${item.workshopName}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  const Icon(Icons.camera_alt_outlined, size: 48, color: AppColors.emerald),
                  const SizedBox(height: 8),
                  Text(
                    'Слот: ${item.slotsLabel}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkBlock),
                  ),
                  Text(
                    item.cargoDesc,
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '1. Сверьте 4-значный ПИН цеха: 4829\n2. Сфотографируйте мешки в кузове\n3. Деньги перейдут на ваш баланс',
              style: TextStyle(fontSize: 12, height: 1.4, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Отмена', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() {
                _pickups = _pickups.map((p) {
                  if (p.step == item.step) {
                    return p.copyWith(isDone: true, isCurrent: false);
                  }
                  if (p.step == item.step + 1) {
                    return p.copyWith(isCurrent: true);
                  }
                  return p;
                }).toList();
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Груз цеха "${item.workshopName}" принят и подтвержден!'),
                  backgroundColor: AppColors.emeraldDark,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.emerald,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Подтвердить приемку', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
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
          // Карточка авторизованного водителя
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, authState) {
              final user = authState.user;
              final driverName = user?.driver?.fullName ?? 'Азамат Касымов';
              final truckInfo = '${user?.driver?.truckModel ?? "Hyundai Porter II"} • ${user?.driver?.plateNumber ?? "01KG 774 AB"}';

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.orange.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.local_shipping_rounded, color: AppColors.orange, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  driverName,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.darkBlock,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.orange.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'На линии',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.orangeDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            truckInfo,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => context.push('/welcome'),
                      icon: const Icon(Icons.sync_alt, size: 14, color: AppColors.orangeDark),
                      label: const Text(
                        'Сменить',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.orangeDark),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          // 1. Driver Benefit Card (Верхняя карточка выгоды водителя)
          Container(
            decoration: BoxDecoration(
              color: AppColors.darkBlock,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.borderDark, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.darkBlockLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.local_shipping, size: 14, color: AppColors.emerald),
                            SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'Porter • 01KG 774 AB',
                                style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '+25% к тарифу',
                        style: TextStyle(
                          color: AppColors.emeraldLight,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                const Text(
                  'Сборный рейс #204 • Заработок:',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      const Text(
                        '1 500',
                        style: TextStyle(
                          color: AppColors.emerald,
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'сом чистыми',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Occupancy progress bar
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.darkBlockLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: const Text(
                                'Занято 5 из 6 слотов',
                                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: const Text(
                                '83% объема кузова',
                                style: TextStyle(color: AppColors.emerald, fontSize: 12, fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: const LinearProgressIndicator(
                          value: 5 / 6,
                          backgroundColor: Colors.white12,
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.emerald),
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 2. Free Waiting Timer Card (Таймер бесплатного ожидания на точке: 10:00)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: _isTimerRunning ? AppColors.orange : AppColors.border,
                width: _isTimerRunning ? 1.5 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.orange.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.timer_outlined, size: 18, color: AppColors.orangeDark),
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Таймер погрузки у ворот',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '10 минут бесплатного ожидания',
                                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatTimer(_remainingSeconds),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: _remainingSeconds < 120 ? Colors.redAccent : AppColors.darkBlock,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Мотивирует швейников выносить баулы к воротам заранее. После истечения — платный простой 5 сом/мин.',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary.withValues(alpha: 0.9)),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _toggleCountdownTimer,
                        icon: Icon(_isTimerRunning ? Icons.pause : Icons.play_arrow, size: 18),
                        label: Text(
                          _isTimerRunning ? 'Пауза' : 'Я у ворот цеха (Старт 10:00)',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isTimerRunning ? AppColors.darkBlock : AppColors.emerald,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          minimumSize: const Size.fromHeight(44),
                        ),
                      ),
                    ),
                    if (_isTimerRunning || _remainingSeconds != 600) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: _resetTimer,
                        icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 3. LIFO Algorithm Routing & Workshops (Порядок погрузки LIFO)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.darkBlock,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.inventory_2, color: AppColors.orange, size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'АЛГОРИТМ LIFO: Кто грузится первым — ставит мешки вглубь к кабине (слоты A1/A2)',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 3 Workshop Cards
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _pickups.length,
            separatorBuilder: (context, index) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final item = _pickups[index];
              return _buildWorkshopCard(context, item);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWorkshopCard(BuildContext context, WorkshopPickupItem item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: item.isDone
              ? AppColors.emerald
              : item.isCurrent
                  ? AppColors.orange
                  : AppColors.border,
          width: item.isCurrent || item.isDone ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: item.isDone ? AppColors.emerald : AppColors.darkBlock,
                      child: Text(
                        '${item.step}',
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.workshopName,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${item.district} • ${item.address}',
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: item.isDone
                      ? AppColors.emerald.withValues(alpha: 0.12)
                      : item.isCurrent
                          ? AppColors.orange.withValues(alpha: 0.12)
                          : AppColors.background,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.isDone ? 'Загружено ✅' : item.isCurrent ? 'Текущая точка' : 'Ожидает',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: item.isDone
                        ? AppColors.emeraldDark
                        : item.isCurrent
                            ? AppColors.orangeDark
                            : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // LIFO Slot designation
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.grid_3x3, size: 14, color: AppColors.darkBlock),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${item.slotsLabel} • ${item.cargoDesc}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 3 Action Buttons: 2GIS, Call, Scan & Photo
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Маршрут к "${item.address}" открыт в 2GIS')),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: const Size.fromHeight(40),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.map_outlined, size: 13),
                        SizedBox(width: 3),
                        Text('2GIS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Вызов: ${item.phone} (${item.workshopName})')),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: const Size.fromHeight(40),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.phone, size: 13),
                        SizedBox(width: 3),
                        Text('Звонок', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: item.isDone ? null : () => _onScanAndPhotoPressed(item),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: item.isDone ? AppColors.darkBlockLight : AppColors.emerald,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: const Size.fromHeight(40),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.qr_code_scanner, size: 14, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          'QR и Фото',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                      ],
                    ),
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
