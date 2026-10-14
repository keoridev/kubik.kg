import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:kubik/core/theme/app_colors.dart';
import 'package:kubik/features/corridors/models/batch_trip.dart';

class TrackingQrScreen extends StatefulWidget {
  final BatchTrip batchTrip;
  final List<String> bookedSlots;
  final int paidAmountSom;
  final int savedSom;

  const TrackingQrScreen({
    super.key,
    required this.batchTrip,
    required this.bookedSlots,
    required this.paidAmountSom,
    required this.savedSom,
  });

  @override
  State<TrackingQrScreen> createState() => _TrackingQrScreenState();
}

class _TrackingQrScreenState extends State<TrackingQrScreen> {
  bool _isScannedByDriver = false;
  static const String _pickupPin = '4829';

  void _simulateDriverScan() {
    setState(() {
      _isScannedByDriver = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Водитель отсканировал QR. Фото мешков загружено в облако!'),
        backgroundColor: AppColors.emeraldDark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final qrPayload = jsonEncode({
      'tripId': widget.batchTrip.id,
      'slots': widget.bookedSlots,
      'bagsCount': widget.bookedSlots.length * 4,
      'pin': _pickupPin,
      'escrowStatus': 'held_in_escrow_mbank',
      'hub': widget.batchTrip.destinationHub,
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Цифровой талон погрузки'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined),
            onPressed: () => context.go('/'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Escrow Protection Card with QR
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: _isScannedByDriver ? AppColors.emerald : AppColors.border,
                  width: _isScannedByDriver ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.emerald.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.security, size: 16, color: AppColors.emerald),
                            ),
                            const SizedBox(width: 8),
                            const Flexible(
                              child: Text(
                                'Escrow защита сделки',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _isScannedByDriver
                              ? AppColors.emerald.withValues(alpha: 0.15)
                              : AppColors.orange.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _isScannedByDriver ? 'Погружено ✅' : 'Ожидает подачи',
                          style: TextStyle(
                            color: _isScannedByDriver ? AppColors.emeraldDark : AppColors.orangeDark,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Real QR Code with qr_flutter
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: QrImageView(
                      data: qrPayload,
                      version: QrVersions.auto,
                      size: 160,
                      backgroundColor: Colors.white,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: AppColors.darkBlock,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: AppColors.darkBlock,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 4-digit PIN Code
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.darkBlock,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'ПИН СДАЧИ: ',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            _pickupPin,
                            style: const TextStyle(
                              color: AppColors.emerald,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Status-Badge
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _isScannedByDriver
                          ? AppColors.emerald.withValues(alpha: 0.1)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _isScannedByDriver ? Icons.verified : Icons.info_outline,
                          color: _isScannedByDriver ? AppColors.emeraldDark : AppColors.textSecondary,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _isScannedByDriver
                                ? 'Груз на борту • Фото мешков загружено в облако • Средства на Escrow удержаны'
                                : 'Средства заморожены в безопасности. Покажите QR водителю при погрузке мешков',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _isScannedByDriver ? AppColors.emeraldDark : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Demo Simulation Button
            ElevatedButton(
              onPressed: _isScannedByDriver ? null : _simulateDriverScan,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isScannedByDriver ? AppColors.darkBlockLight : AppColors.orange,
                minimumSize: const Size.fromHeight(52),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isScannedByDriver ? Icons.check_circle : Icons.qr_code_scanner,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isScannedByDriver
                          ? 'Груз на борту • Фото загружено в облако'
                          : 'Симулировать сканирование водителем',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // 2. Route Timeline across Bishkek
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Маршрут сборного рейса',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.emerald.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            widget.batchTrip.truckModel,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.emeraldDark),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Step 1: Vostok-5
                  _buildTimelineItem(
                    time: '14:15',
                    title: 'Восток-5 (Цех "Айпери")',
                    subtitle: 'Загружено 2 слота (Фотоотчет прикреплен ✅)',
                    isCompleted: true,
                    isCurrent: false,
                    isLast: false,
                  ),

                  // Step 2: TEC Area (Current User's workshop)
                  _buildTimelineItem(
                    time: '14:30',
                    title: 'Район ТЭЦ (Ваш цех)',
                    subtitle: _isScannedByDriver
                        ? 'Мешки приняты водителем • Погружено ✅'
                        : 'Машина подъезжает (через 6 мин) 🚚',
                    isCompleted: _isScannedByDriver,
                    isCurrent: !_isScannedByDriver,
                    isLast: false,
                  ),

                  // Step 3: Alamedin-1
                  _buildTimelineItem(
                    time: '14:45',
                    title: 'Аламедин-1',
                    subtitle: 'Ожидает погрузки (1 слот)',
                    isCompleted: false,
                    isCurrent: false,
                    isLast: false,
                  ),

                  // Step 4: Finish Wildberries
                  _buildTimelineItem(
                    time: '15:15',
                    title: 'СЦ Wildberries (ул. Абаканская, 121)',
                    subtitle: 'Выгрузка и сдача по накладной',
                    isCompleted: false,
                    isCurrent: false,
                    isLast: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Driver contact and Porter specs
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.darkBlock,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.darkBlockLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.local_shipping, color: AppColors.emerald, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.batchTrip.driverName} • ★ ${widget.batchTrip.driverRating}',
                          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${widget.batchTrip.truckModel} (Слоты: ${widget.bookedSlots.join(', ')})',
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Звонок водителю ${widget.batchTrip.driverName}: +996 702 119 448'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.phone, color: AppColors.emerald),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            OutlinedButton(
              onPressed: () => context.go('/tracking'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              child: const Text('Перейти в мониторинг доставок', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem({
    required String time,
    required String title,
    required String subtitle,
    required bool isCompleted,
    required bool isCurrent,
    required bool isLast,
  }) {
    Color dotColor;
    IconData icon;

    if (isCompleted) {
      dotColor = AppColors.emerald;
      icon = Icons.check_circle;
    } else if (isCurrent) {
      dotColor = AppColors.orange;
      icon = Icons.local_shipping;
    } else {
      dotColor = AppColors.border;
      icon = Icons.radio_button_unchecked;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Time column
          SizedBox(
            width: 44,
            child: Text(
              time,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                color: isCurrent ? AppColors.orangeDark : AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Indicator & vertical line
          Column(
            children: [
              Icon(icon, size: 20, color: dotColor),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isCompleted ? AppColors.emerald : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),

          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w700,
                      color: isCurrent ? AppColors.darkBlock : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isCurrent ? AppColors.orangeDark : AppColors.textSecondary,
                      fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
