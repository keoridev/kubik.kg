import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kubik/core/theme/app_colors.dart';
import 'package:kubik/core/theme/cubit/theme_cubit.dart';
import 'package:kubik/core/widgets/role_switch_sheet.dart';
import 'package:kubik/features/corridors/cubit/corridors_cubit.dart';
import 'package:kubik/features/corridors/cubit/corridors_state.dart';
import 'package:kubik/features/corridors/models/batch_trip.dart';
import 'package:kubik/core/network/widgets/data_source_sheet.dart';
import 'package:kubik/features/corridors/presentation/screens/driver_mode_screen.dart';
import 'package:kubik/core/widgets/jolcargo_logo.dart';
import 'package:kubik/core/widgets/app_skeleton.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Role switcher is handled via RoleSwitchSheet.show(context)
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CorridorsCubit, CorridorsState>(
      builder: (context, state) {
        final cubit = context.read<CorridorsCubit>();

        return Scaffold(
          backgroundColor: AppColors.backgroundOf(context),
          appBar: AppBar(
            backgroundColor: AppColors.surfaceOf(context),
            elevation: 0,
            titleSpacing: 16,
            title: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onLongPress: () => DataSourceSheet.show(context),
                behavior: HitTestBehavior.opaque,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Official 3D Isometric JolCargo Logo
                    GestureDetector(
                      onTap: () => context.push('/splash'),
                      child: const Hero(
                        tag: 'jolcargo_logo_hero',
                        child: JolCargoLogo(size: 32),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'JolCargo',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimaryOf(context),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundOf(context),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.borderOf(context)),
                      ),
                      child: Text(
                        'Бишкек',
                        style: TextStyle(
                          color: AppColors.textSecondaryOf(context),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              // Theme switcher
              IconButton(
                onPressed: () => context.read<ThemeCubit>().toggleTheme(),
                icon: Icon(
                  AppColors.isDark(context) ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  color: AppColors.textSecondaryOf(context),
                  size: 20,
                ),
                tooltip: 'Сменить тему',
              ),
              // Skeleton reload button
              IconButton(
                onPressed: () => cubit.loadBatches(),
                icon: Icon(Icons.sync_rounded, color: AppColors.textSecondaryOf(context), size: 20),
                tooltip: 'Обновить рейсы',
              ),
              // Clean Profile / Role Switch Button
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => RoleSwitchSheet.show(context),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    margin: const EdgeInsets.only(right: 14),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.isDark(context) ? const Color(0xFF1E3A8A).withValues(alpha: 0.4) : AppColors.electricBlueLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.electricBlue.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          state.isSeller ? Icons.storefront_rounded : Icons.local_shipping_rounded,
                          color: AppColors.electricBlue,
                          size: 17,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          state.isSeller ? 'Цех' : 'Водитель',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.isDark(context) ? Colors.white : AppColors.electricBlueDark,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.isDark(context) ? Colors.white : AppColors.electricBlueDark,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: state.isSeller ? _buildSellerView(context, state, cubit) : const DriverModeScreen(showAppBar: false),
        );
      },
    );
  }

  Widget _buildSellerView(BuildContext context, CorridorsState state, CorridorsCubit cubit) {
    if (state.isLoading) {
      return const HomeScreenSkeletonView();
    }

    final isDark = AppColors.isDark(context);

    final districts = [
      'р-н ТЭЦ (Мой цех)',
      'Восток-5',
      'мкр. Тунгуч',
      'Аламедин-1',
      'Ак-Орго',
      'Кызыл-Аскер',
    ];

    return RefreshIndicator(
      onRefresh: () => cubit.refresh(),
      color: AppColors.electricBlue,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.isLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: LinearProgressIndicator(
                  minHeight: 3,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.electricBlue),
                ),
              ),

            // 1. Where to Pick Up: Workshop District Selector
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceOf(context),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderOf(context)),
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
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLightOf(context),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.location_on_rounded, color: AppColors.primaryOf(context), size: 20),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Откуда забрать груз',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondaryOf(context),
                              ),
                            ),
                            Text(
                              'Швейный цех «Айпери»',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimaryOf(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Divider(color: AppColors.borderOf(context), height: 1),
                  const SizedBox(height: 10),

                  Text(
                    'Выберите район цеха:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondaryOf(context),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Horizontal pills for districts (adaptive width with shrinkWrap behavior)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: districts.map((district) {
                        final isSelected = state.selectedPickupDistrict == district ||
                            (district.contains('ТЭЦ') && state.selectedPickupDistrict.contains('ТЭЦ'));

                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () => cubit.selectDistrict(district),
                            borderRadius: BorderRadius.circular(12),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primaryOf(context) : AppColors.surfaceRaisedOf(context),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected ? AppColors.primaryOf(context) : AppColors.borderOf(context),
                                ),
                              ),
                              child: Text(
                                district,
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.visible,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                  color: isSelected
                                      ? (isDark ? const Color(0xFF0F1115) : Colors.white)
                                      : AppColors.textPrimaryOf(context),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 2. Where to Deliver: "Куда везем партию?" (Kaspi / Yandex Go style)
            Text(
              'Куда везем партию?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimaryOf(context),
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 10),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.88,
              children: [
                _buildDestinationCard(
                  context,
                  title: 'СЦ Wildberries',
                  subtitle: 'ул. Абаканская, 121',
                  badge: 'Хит • Каждые 30 мин',
                  priceScheduleBadge: 'от 450 сом • каждые 30 мин',
                  icon: Icons.storefront_rounded,
                  iconBgColor: const Color(0xFFF3E8FF),
                  iconColor: const Color(0xFF9333EA),
                  isSelected: state.selectedHubId == 'wb',
                  onTap: () => cubit.selectHub('wb'),
                ),
                _buildDestinationCard(
                  context,
                  title: 'Рынок Дордой',
                  subtitle: 'Северная стоянка / Кожа',
                  badge: 'Утренний сбор',
                  priceScheduleBadge: 'от 400 сом • рейсы до 18:00',
                  icon: Icons.shopping_bag_rounded,
                  iconBgColor: AppColors.electricBlueLight,
                  iconColor: AppColors.electricBlue,
                  isSelected: state.selectedHubId == 'dordoi',
                  onTap: () => cubit.selectHub('dordoi'),
                ),
                _buildDestinationCard(
                  context,
                  title: 'Рынок Мадина',
                  subtitle: 'ул. Менделеева / Чүй',
                  badge: 'Ткани и фурнитура',
                  priceScheduleBadge: 'от 400 сом • доставка ткани',
                  icon: Icons.inventory_2_rounded,
                  iconBgColor: AppColors.emeraldLight,
                  iconColor: AppColors.emeraldDark,
                  isSelected: state.selectedHubId == 'madina',
                  onTap: () => cubit.selectHub('madina'),
                ),
                _buildDestinationCard(
                  context,
                  title: 'Фулфилмент',
                  subtitle: 'Склады партнеров',
                  badge: 'Упаковка и WB',
                  priceScheduleBadge: 'от 350 сом • 12 складов',
                  icon: Icons.warehouse_rounded,
                  iconBgColor: AppColors.orangeLight,
                  iconColor: AppColors.orangeDark,
                  isSelected: state.selectedHubId == 'fulfillment',
                  onTap: () => cubit.selectHub('fulfillment'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 3. Batches List Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Ближайшие сборные рейсы',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.3,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(radius: 3, backgroundColor: AppColors.emerald),
                      SizedBox(width: 5),
                      Text(
                        'Live',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.emeraldDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 4. Batch Cards
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.liveBatches.length,
              separatorBuilder: (context, index) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final trip = state.liveBatches[index];
                return _buildModernBatchCard(context, trip);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDestinationCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String badge,
    required String priceScheduleBadge,
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryLightOf(context) : AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppColors.primaryOf(context) : AppColors.borderOf(context),
              width: isSelected ? 2.0 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? AppColors.primaryOf(context).withValues(alpha: 0.12)
                    : Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // Semi-transparent Watermark Icon in bottom-right corner (opacity: 0.06, size: 72px)
              Positioned(
                right: -8,
                bottom: -8,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.06,
                    child: Icon(icon, size: 72, color: iconColor),
                  ),
                ),
              ),

              // Card Content
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top: Icon badge + checkmark
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: iconBgColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(icon, size: 20, color: iconColor),
                        ),
                        if (isSelected)
                          Icon(Icons.check_circle_rounded, color: AppColors.primaryOf(context), size: 20),
                      ],
                    ),

                    // Middle: Title & Subtitle
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: isSelected ? AppColors.primaryDarkOf(context) : AppColors.textPrimaryOf(context),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondaryOf(context),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),

                    // Bottom: Price & Frequency Badge
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryLightOf(context)
                              : AppColors.surfaceRaisedOf(context),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primaryOf(context).withValues(alpha: 0.3)
                                : AppColors.borderOf(context),
                          ),
                        ),
                        child: Text(
                          priceScheduleBadge,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: isSelected ? AppColors.primaryDarkOf(context) : AppColors.textSecondaryOf(context),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernBatchCard(BuildContext context, BatchTrip trip) {
    final isDark = AppColors.isDark(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderOf(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Row 1: Time badge & Driver Rating
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLightOf(context),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.access_time_filled_rounded, size: 13, color: AppColors.primaryOf(context)),
                        const SizedBox(width: 4),
                        Text(
                          trip.departureTime.startsWith('Выезд') ? trip.departureTime : 'Выезд: ${trip.departureTime}',
                          style: TextStyle(
                            color: AppColors.primaryDarkOf(context),
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, size: 15, color: Colors.amber),
                  const SizedBox(width: 3),
                  Text(
                    '${trip.driverRating}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimaryOf(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Row 2: Route Visualizer
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceRaisedOf(context),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.radio_button_checked, size: 16, color: AppColors.primaryOf(context)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    trip.originCorridor,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimaryOf(context),
                      height: 1.25,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.textSecondaryOf(context)),
                ),
                Expanded(
                  child: Text(
                    trip.destinationHub,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDarkOf(context),
                      height: 1.25,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Row 3: Truck Space Visualizer (NO letters A1..C2!)
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Row(
                  children: List.generate(6, (slotIdx) {
                    final isOccupied = slotIdx < trip.occupiedSlots;
                    return Expanded(
                      child: Container(
                        height: 22,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: isOccupied
                              ? (isDark ? const Color(0xFF2B3242) : const Color(0xFFE2E8F0))
                              : (isDark ? AppColors.surfaceDark : Colors.white),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isOccupied
                                ? AppColors.borderOf(context)
                                : AppColors.primaryOf(context),
                            width: isOccupied ? 1 : 1.5,
                          ),
                        ),
                        child: isOccupied
                            ? Icon(
                                Icons.lock_rounded,
                                size: 11,
                                color: AppColors.textSecondaryOf(context),
                              )
                            : null, // Чистый пустой прямоугольник с синей рамкой
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Свободно ${trip.availableSlots} из 6 мест',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDarkOf(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Row 4: Price & Book Button
          Row(
            children: [
              // Price column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Весь Портер 1 300 сом',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMutedOf(context),
                        decoration: TextDecoration.lineThrough,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: [
                          Text(
                            'от ${trip.baseSlotPriceSom} сом',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimaryOf(context),
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.emeraldLightOf(context),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Выгода ${1300 - trip.baseSlotPriceSom} с',
                              style: TextStyle(
                                color: AppColors.emeraldDarkOf(context),
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Button
              ElevatedButton.icon(
                onPressed: () {
                  context.push('/cargo-bay', extra: trip);
                },
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: const Text('Выбрать', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryOf(context),
                  foregroundColor: isDark ? const Color(0xFF0F1115) : Colors.white,
                  minimumSize: const Size(110, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
