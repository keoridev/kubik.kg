import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kubik/core/theme/app_colors.dart';
import 'package:kubik/features/auth/cubit/auth_cubit.dart';
import 'package:kubik/features/auth/cubit/auth_state.dart';
import 'package:kubik/features/auth/models/auth_user.dart' as auth;
import 'package:kubik/features/corridors/cubit/corridors_cubit.dart';
import 'package:kubik/features/corridors/cubit/corridors_state.dart';
import 'package:kubik/features/corridors/models/batch_trip.dart';
import 'package:kubik/core/network/widgets/data_mode_switch_button.dart';
import 'package:kubik/core/network/widgets/data_source_sheet.dart';
import 'package:kubik/features/corridors/presentation/screens/driver_mode_screen.dart';
import 'package:kubik/core/widgets/jolcargo_logo.dart';
import 'package:kubik/core/widgets/app_skeleton.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showProfileQuickSheet(BuildContext context, CorridorsState state, CorridorsCubit cubit) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return BlocBuilder<AuthCubit, AuthState>(
          builder: (context, authState) {
            final user = authState.user;
            final isSeller = state.isSeller;
            final titleName = isSeller
                ? (user?.workshop?.workshopName ?? 'Швейный цех "Айпери"')
                : (user?.driver?.fullName ?? 'Азамат Касымов');
            final subInfo = isSeller
                ? (user?.workshop?.district ?? 'Район ТЭЦ')
                : '${user?.driver?.truckModel ?? "Hyundai Porter II"} • 01KG 774 AB';

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Pull indicator
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Profile User Card
                    Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: AppColors.electricBlueLight,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            isSeller ? Icons.storefront_rounded : Icons.local_shipping_rounded,
                            color: AppColors.electricBlue,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                titleName,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subInfo,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Divider(color: AppColors.border, height: 1),
                    const SizedBox(height: 18),

                    // 1. Role Switcher
                    const Text(
                      'Режим приложения',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              cubit.switchRole(UserRole.sellerWorkshop);
                              context.read<AuthCubit>().switchRole(auth.UserRole.workshop);
                              Navigator.of(ctx).pop();
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
                              decoration: BoxDecoration(
                                color: isSeller ? AppColors.electricBlueLight : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSeller ? AppColors.electricBlue : AppColors.border,
                                  width: isSeller ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.storefront_rounded,
                                    color: isSeller ? AppColors.electricBlue : AppColors.textSecondary,
                                    size: 24,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Швейный цех',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isSeller ? FontWeight.w800 : FontWeight.w600,
                                      color: isSeller ? AppColors.electricBlueDark : AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              cubit.switchRole(UserRole.porterDriver);
                              context.read<AuthCubit>().switchRole(auth.UserRole.driver);
                              Navigator.of(ctx).pop();
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
                              decoration: BoxDecoration(
                                color: !isSeller ? AppColors.electricBlueLight : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: !isSeller ? AppColors.electricBlue : AppColors.border,
                                  width: !isSeller ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.local_shipping_rounded,
                                    color: !isSeller ? AppColors.electricBlue : AppColors.textSecondary,
                                    size: 24,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Водитель',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: !isSeller ? FontWeight.w800 : FontWeight.w600,
                                      color: !isSeller ? AppColors.electricBlueDark : AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // 2. Data Mode Switcher (Server vs Mock)
                    const Text(
                      'Источник данных',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const DataModeSwitchButton(isCompact: false),
                    const SizedBox(height: 20),

                    // 3. Navigation Links
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        context.push('/profile');
                      },
                      icon: const Icon(Icons.badge_outlined, size: 20),
                      label: const Text('Открыть кабинет компании', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        context.push('/welcome');
                      },
                      icon: const Icon(Icons.logout_rounded, size: 18, color: Colors.redAccent),
                      label: const Text('Сменить аккаунт / Выйти', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CorridorsCubit, CorridorsState>(
      builder: (context, state) {
        final cubit = context.read<CorridorsCubit>();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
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
                    const Text(
                      'JolCargo',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Text(
                        'Бишкек',
                        style: TextStyle(
                          color: AppColors.textSecondary,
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
              // Skeleton reload button
              IconButton(
                onPressed: () => cubit.loadBatches(),
                icon: const Icon(Icons.sync_rounded, color: AppColors.textSecondary, size: 20),
                tooltip: 'Обновить рейсы',
              ),
              // Clean Profile / Role Switch Button
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showProfileQuickSheet(context, state, cubit),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    margin: const EdgeInsets.only(right: 14),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.electricBlueLight,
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
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.electricBlueDark,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.electricBlueDark,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: state.isSeller ? _buildSellerView(context, state, cubit) : const DriverModeScreen(),
        );
      },
    );
  }

  Widget _buildSellerView(BuildContext context, CorridorsState state, CorridorsCubit cubit) {
    if (state.isLoading) {
      return const HomeScreenSkeletonView();
    }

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
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.electricBlueLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.location_on_rounded, color: AppColors.electricBlue, size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Откуда забрать груз',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              'Швейный цех «Айпери»',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(color: AppColors.border, height: 1),
                  const SizedBox(height: 10),

                  const Text(
                    'Выберите район цеха:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Horizontal pills for districts
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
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
                                color: isSelected ? AppColors.electricBlue : AppColors.background,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected ? AppColors.electricBlue : AppColors.border,
                                ),
                              ),
                              child: Text(
                                district,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                  color: isSelected ? Colors.white : AppColors.textPrimary,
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
            const Text(
              'Куда везем партию?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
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
              childAspectRatio: 1.05,
              children: [
                _buildDestinationCard(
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

  Widget _buildDestinationCard({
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
            color: isSelected ? AppColors.electricBlueLight : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppColors.electricBlue : AppColors.border,
              width: isSelected ? 2.0 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? AppColors.electricBlue.withValues(alpha: 0.12)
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
                          const Icon(Icons.check_circle_rounded, color: AppColors.electricBlue, size: 20),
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
                            color: isSelected ? AppColors.electricBlueDark : AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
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
                              ? AppColors.electricBlue.withValues(alpha: 0.15)
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.electricBlue.withValues(alpha: 0.3)
                                : AppColors.border,
                          ),
                        ),
                        child: Text(
                          priceScheduleBadge,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: isSelected ? AppColors.electricBlueDark : AppColors.textPrimary,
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
    return Container(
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
                      color: AppColors.electricBlueLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.access_time_filled_rounded, size: 13, color: AppColors.electricBlue),
                        const SizedBox(width: 4),
                        Text(
                          trip.departureTime.startsWith('Выезд') ? trip.departureTime : 'Выезд: ${trip.departureTime}',
                          style: const TextStyle(
                            color: AppColors.electricBlueDark,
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
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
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
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.radio_button_checked, size: 16, color: AppColors.electricBlue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    trip.originCorridor,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.textSecondary),
                ),
                Expanded(
                  child: Text(
                    trip.destinationHub,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.electricBlueDark,
                    ),
                    maxLines: 1,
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
                          color: isOccupied ? const Color(0xFFE2E8F0) : Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isOccupied ? const Color(0xFFCBD5E1) : AppColors.electricBlue,
                            width: isOccupied ? 1 : 1.5,
                          ),
                        ),
                        child: isOccupied
                            ? const Icon(
                                Icons.lock_rounded,
                                size: 11,
                                color: AppColors.textSecondary,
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
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.electricBlueDark,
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
                    const Text(
                      'Весь Портер 1 300 сом',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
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
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.emeraldLight,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Выгода ${1300 - trip.baseSlotPriceSom} с',
                              style: const TextStyle(
                                color: AppColors.emeraldDark,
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
                  backgroundColor: AppColors.electricBlue,
                  foregroundColor: Colors.white,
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
