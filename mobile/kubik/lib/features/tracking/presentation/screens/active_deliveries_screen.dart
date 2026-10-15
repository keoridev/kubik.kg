import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../corridors/models/batch_trip.dart';
import '../../cubit/tracking_cubit.dart';
import '../../cubit/tracking_state.dart';
import '../../models/active_delivery.dart';
import '../widgets/bishkek_live_map_widget.dart';

class ActiveDeliveriesScreen extends StatelessWidget {
  const ActiveDeliveriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Сборные рейсы в пути'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.emeraldLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.emerald.withValues(alpha: 0.3)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(radius: 4, backgroundColor: AppColors.emerald),
                SizedBox(width: 6),
                Text(
                  'GPS Live',
                  style: TextStyle(
                    color: AppColors.emeraldDark,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: BlocBuilder<TrackingCubit, TrackingState>(
        builder: (context, state) {
          if (!state.hasActiveDeliveries) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(Icons.local_shipping_outlined, size: 40, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Нет активных доставок',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Забронируйте слот в кузове Porter на главном экране за 450 сом.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            itemCount: state.activeDeliveries.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final delivery = state.activeDeliveries[index];
              return _buildDeliveryCard(context, delivery);
            },
          );
        },
      ),
    );
  }

  Widget _buildDeliveryCard(BuildContext context, ActiveDelivery delivery) {
    final order = delivery.order;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Live Bishkek GPS Tracking Map
          BishkekLiveMapWidget(
            currentStepIndex: delivery.currentStepIndex,
            progressPercent: delivery.progressPercent,
            truckPlate: order.porterPlate,
            currentDistrict: delivery.driverLocationDescription,
          ),
          const SizedBox(height: 16),

          // 2. Order ID & Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.electricBlueLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '#${order.id}',
                      style: const TextStyle(
                        color: AppColors.electricBlueDark,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${order.slotCount} ${order.slotCount == 1 ? 'ячейка' : 'ячейки'}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.emeraldLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  order.estimatedArrival,
                  style: const TextStyle(
                    color: AppColors.emeraldDark,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Route endpoints
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.circle, size: 10, color: AppColors.emerald),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Забор: ${order.pickup.name} (${order.specificPickupAddress})',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 4, top: 4, bottom: 4),
                  child: Row(
                    children: [
                      Container(width: 2, height: 16, color: AppColors.border),
                    ],
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded, size: 14, color: AppColors.orangeDark),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Сдача: ${order.destination.name}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Progress Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                delivery.currentStatusText,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.emeraldDark,
                ),
              ),
              Text(
                '${(delivery.progressPercent * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: delivery.progressPercent,
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.emerald),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 18),

          // Driver & Transport Card (Light, Clean Design)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.electricBlueLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.local_shipping_rounded, color: AppColors.electricBlue, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${order.driverName} • ${order.porterPlate}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        order.porterModel,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () async {
                      final cleanPhone = order.driverPhone.replaceAll(RegExp(r'[^0-9+]'), '');
                      final uri = Uri.parse('tel:$cleanPhone');
                      try {
                        await launchUrl(uri);
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Телефон водителя: ${order.driverPhone} (${order.driverName})'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.phone_rounded, color: AppColors.emeraldDark, size: 20),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Checkpoints list
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.zero,
              title: const Text(
                'Детали маршрута и чекпоинты',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              children: [
                const SizedBox(height: 8),

                // Visual route timeline badge
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.electricBlueLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.electricBlue.withValues(alpha: 0.2)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.alt_route_rounded, color: AppColors.electricBlueDark, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Восток-5 (17:40) ➔ ТЭЦ (18:05) ➔ Аламедин-1 (18:20) ➔ СЦ WB Абаканская (18:40)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.electricBlueDark,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Route checkpoints
                ...delivery.routeCheckpoints.map((cp) => _buildCheckpointTile(cp)),

                // Button: Show QR code for driver
                Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 8),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.push(
                        '/tracking-qr',
                        extra: {
                          'batchTrip': BatchTrip(
                            id: order.id,
                            originCorridor: '${order.pickup.name} ➔ ${order.destination.name}',
                            destinationHub: order.destination.name,
                            departureTime: order.estimatedArrival,
                            driverName: order.driverName,
                            driverRating: 4.9,
                            truckModel: '${order.porterModel} • ${order.porterPlate}',
                            totalSlots: 6,
                            occupiedSlots: 3,
                            baseSlotPriceSom: order.totalPrice,
                          ),
                          'bookedSlots': const ['B1'],
                          'paidAmountSom': order.totalPrice,
                          'savedSom': order.savings > 0 ? order.savings : 850,
                        },
                      );
                    },
                    icon: const Icon(Icons.qr_code_rounded, size: 20),
                    label: const Text(
                      'Показать мой QR-код погрузки для водителя',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.electricBlue,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),
          // Demo action button to advance route step
          OutlinedButton(
            onPressed: () {
              context.read<TrackingCubit>().advanceStep(order.id);
            },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              side: const BorderSide(color: AppColors.border, width: 1.5),
            ),
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.fast_forward_rounded, size: 18, color: AppColors.electricBlue),
                  SizedBox(width: 8),
                  Text(
                    'Смоделировать следующий этап рейса',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckpointTile(RouteCheckpoint cp) {
    Color indicatorColor;
    IconData icon;

    if (cp.isCompleted) {
      indicatorColor = AppColors.emerald;
      icon = Icons.check_circle_rounded;
    } else if (cp.isCurrent) {
      indicatorColor = AppColors.electricBlue;
      icon = Icons.radio_button_checked_rounded;
    } else {
      indicatorColor = AppColors.border;
      icon = Icons.radio_button_unchecked;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: indicatorColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        cp.title,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: cp.isCurrent ? FontWeight.w800 : FontWeight.w600,
                          color: cp.isCurrent ? AppColors.electricBlueDark : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      cp.time,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  cp.subtitle,
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
