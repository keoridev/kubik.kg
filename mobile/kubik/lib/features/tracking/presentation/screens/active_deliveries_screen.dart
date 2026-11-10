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
      appBar: AppBar(
        title: const Text('Сборные рейсы в пути'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.emeraldLightOf(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.emeraldOf(context).withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(radius: 4, backgroundColor: AppColors.emeraldOf(context)),
                const SizedBox(width: 6),
                Text(
                  'GPS Live',
                  style: TextStyle(
                    color: AppColors.emeraldOf(context),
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
                        color: AppColors.surfaceOf(context),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.borderOf(context)),
                      ),
                      child: Icon(Icons.local_shipping_outlined, size: 40, color: AppColors.textSecondaryOf(context)),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Нет активных доставок',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimaryOf(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Забронируйте слот в кузове Porter на главном экране за 450 сом.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondaryOf(context)),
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
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderOf(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: AppColors.isDark(context) ? 0.2 : 0.04),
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
                      color: AppColors.primaryLightOf(context),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '#${order.id}',
                      style: TextStyle(
                        color: AppColors.primaryOf(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${order.slotCount} ${order.slotCount == 1 ? 'ячейка' : 'ячейки'}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimaryOf(context),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.emeraldLightOf(context),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  order.estimatedArrival,
                  style: TextStyle(
                    color: AppColors.emeraldOf(context),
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
              color: AppColors.surfaceRaisedOf(context),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.circle, size: 10, color: AppColors.emeraldOf(context)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Забор: ${order.pickup.name} (${order.specificPickupAddress})',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimaryOf(context),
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
                      Container(width: 2, height: 16, color: AppColors.borderOf(context)),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Icon(Icons.location_on_rounded, size: 14, color: AppColors.amberOf(context)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Сдача: ${order.destination.name}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimaryOf(context),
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
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.emeraldOf(context),
                ),
              ),
              Text(
                '${(delivery.progressPercent * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimaryOf(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: delivery.progressPercent,
              backgroundColor: AppColors.borderOf(context),
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.emeraldOf(context)),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 18),

          // Driver & Transport Card (Clean Design)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceRaisedOf(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderOf(context)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLightOf(context),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.local_shipping_rounded, color: AppColors.primaryOf(context), size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${order.driverName} • ${order.porterPlate}',
                        style: TextStyle(
                          color: AppColors.textPrimaryOf(context),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        order.porterModel,
                        style: TextStyle(
                          color: AppColors.textSecondaryOf(context),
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
                        color: AppColors.emeraldLightOf(context),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.phone_rounded, color: AppColors.emeraldOf(context), size: 20),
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
              title: Text(
                'Детали маршрута и чекпоинты',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimaryOf(context),
                ),
              ),
              children: [
                const SizedBox(height: 8),

                // Visual route timeline badge
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLightOf(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.primaryOf(context).withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.alt_route_rounded, color: AppColors.primaryOf(context), size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Восток-5 (17:40) ➔ ТЭЦ (18:05) ➔ Аламедин-1 (18:20) ➔ СЦ WB Абаканская (18:40)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryOf(context),
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Route checkpoints
                ...delivery.routeCheckpoints.map((cp) => _buildCheckpointTile(context, cp)),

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
                      backgroundColor: AppColors.primaryOf(context),
                      foregroundColor: AppColors.isDark(context) ? const Color(0xFF0F172A) : Colors.white,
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
              side: BorderSide(color: AppColors.borderOf(context), width: 1.5),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.fast_forward_rounded, size: 18, color: AppColors.primaryOf(context)),
                  const SizedBox(width: 8),
                  Text(
                    'Смоделировать следующий этап рейса',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimaryOf(context)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckpointTile(BuildContext context, RouteCheckpoint cp) {
    Color indicatorColor;
    IconData icon;

    if (cp.isCompleted) {
      indicatorColor = AppColors.emeraldOf(context);
      icon = Icons.check_circle_rounded;
    } else if (cp.isCurrent) {
      indicatorColor = AppColors.primaryOf(context);
      icon = Icons.radio_button_checked_rounded;
    } else {
      indicatorColor = AppColors.borderOf(context);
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
                          color: cp.isCurrent ? AppColors.primaryOf(context) : AppColors.textPrimaryOf(context),
                        ),
                      ),
                    ),
                    Text(
                      cp.time,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMutedOf(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  cp.subtitle,
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondaryOf(context)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
