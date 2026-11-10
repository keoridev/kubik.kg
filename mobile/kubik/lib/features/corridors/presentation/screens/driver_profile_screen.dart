import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:kubik/core/theme/app_colors.dart';
import 'package:kubik/core/theme/cubit/theme_cubit.dart';
import 'package:kubik/core/widgets/jolcargo_logo.dart';
import 'package:kubik/core/widgets/role_switch_sheet.dart';
import 'package:kubik/features/auth/cubit/auth_cubit.dart';
import 'package:kubik/features/auth/cubit/auth_state.dart';

class DriverProfileScreen extends StatefulWidget {
  const DriverProfileScreen({super.key});

  @override
  State<DriverProfileScreen> createState() => _DriverProfileScreenState();
}

class _DriverProfileScreenState extends State<DriverProfileScreen> {
  bool _isOnline = true;

  Future<void> _makePhoneCall(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri.parse('tel:$cleanPhone');
    try {
      final launched = await launchUrl(uri);
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Звонок диспетчеру: $phone')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Звонок диспетчеру: $phone')),
        );
      }
    }
  }

  Future<void> _openTelegram(String username) async {
    final uri = Uri.parse('https://t.me/$username');
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Чат диспетчера: @$username')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Чат диспетчера: @$username')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
        elevation: 0,
        titleSpacing: 12,
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const JolCargoLogo(size: 26),
              const SizedBox(width: 6),
              Text(
                'JolCargo',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimaryOf(context),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF064E3B) : AppColors.emeraldLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Мой Porter',
                  style: TextStyle(
                    color: AppColors.emeraldDark,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          // Theme Switcher Button
          IconButton(
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: AppColors.textSecondaryOf(context),
              size: 20,
            ),
            tooltip: 'Сменить тему',
            padding: const EdgeInsets.all(8),
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 4),
          // Role switch dropdown button
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => RoleSwitchSheet.show(context),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF064E3B).withValues(alpha: 0.4) : AppColors.emeraldLight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.emerald.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.local_shipping_rounded, color: AppColors.emerald, size: 15),
                    SizedBox(width: 4),
                    Text(
                      'Водитель',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.emeraldDark,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.emeraldDark, size: 14),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          final driver = authState.user?.driver;
          final driverName = driver?.fullName ?? 'Азамат Касымов';
          final phone = driver?.phone ?? '+996 700 987 654';
          final truckModel = driver?.truckModel ?? 'Hyundai Porter II';
          final plateNumber = driver?.plateNumber ?? '01KG 774 AB';
          final rating = driver?.rating ?? 4.9;
          final totalEarnings = driver?.totalEarningsSom ?? 96800;
          final tripsCount = driver?.completedTrips ?? 64;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Driver Profile & Avatar Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.borderOf(context)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 32,
                                backgroundColor: isDark ? const Color(0xFF064E3B) : AppColors.emeraldLight,
                                child: const Text(
                                  'АК',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.emeraldDark,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: _isOnline ? AppColors.emerald : Colors.grey,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isDark ? AppColors.surfaceDark : Colors.white,
                                      width: 2.5,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  driverName,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textPrimaryOf(context),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  phone,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondaryOf(context),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFEF3C7),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.star_rounded, size: 16, color: Color(0xFFD97706)),
                                          const SizedBox(width: 4),
                                          Text(
                                            '$rating',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w900,
                                              color: Color(0xFF92400E),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '• 48 отзывов',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondaryOf(context),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Divider(color: AppColors.borderOf(context), height: 1),
                      const SizedBox(height: 16),

                      // Porter Truck Info Card
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceRaisedOf(context),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderOf(context)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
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
                                    truckModel,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimaryOf(context),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$plateNumber • Грузоподъемность 1.5т',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondaryOf(context),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLightOf(context),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '6 слотов',
                                style: TextStyle(
                                  color: AppColors.primaryOf(context),
                                  fontSize: 11,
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
                const SizedBox(height: 16),

                // 2. Big Interactive "На линии / Офлайн" Switch Card
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _isOnline ? AppColors.emeraldOf(context) : AppColors.borderOf(context),
                      width: _isOnline ? 1.8 : 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _isOnline
                            ? AppColors.emeraldOf(context).withValues(alpha: 0.12)
                            : Colors.black.withValues(alpha: 0.02),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: _isOnline
                            ? AppColors.emeraldLightOf(context)
                            : (isDark ? const Color(0xFF334155) : Colors.grey[200]),
                        child: Icon(
                          _isOnline ? Icons.sensors_rounded : Icons.sensors_off_rounded,
                          color: _isOnline ? AppColors.emeraldOf(context) : Colors.grey,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isOnline ? 'На линии (готов к рейсам)' : 'Офлайн (отдых)',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: _isOnline ? AppColors.emeraldOf(context) : AppColors.textPrimaryOf(context),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _isOnline ? 'Диспетчер может назначать вам заказы' : 'Вы не получаете новые заказы',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondaryOf(context)),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isOnline,
                        activeThumbColor: AppColors.emeraldOf(context),
                        activeTrackColor: AppColors.emeraldLightOf(context),
                        onChanged: (val) {
                          setState(() => _isOnline = val);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                val ? 'Статус обновлен: Вы на линии! 🚛' : 'Статус обновлен: Вы ушли офлайн ⏸️',
                              ),
                              backgroundColor: val ? AppColors.emeraldOf(context) : AppColors.textPrimaryOf(context),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 3. Stats Grid (Заработал, Заморожены, Рейсов, Отзывы)
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceOf(context),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.borderOf(context)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.payments_rounded, color: AppColors.emeraldOf(context), size: 18),
                                const SizedBox(width: 6),
                                Text(
                                  'Заработано',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondaryOf(context)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '$totalEarnings сом',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textPrimaryOf(context),
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'За все время',
                              style: TextStyle(fontSize: 11, color: AppColors.textSecondaryOf(context)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceOf(context),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.borderOf(context)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.lock_clock_rounded, color: AppColors.amberOf(context), size: 18),
                                const SizedBox(width: 6),
                                Text(
                                  'Заморожено',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.amberOf(context)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '1 830 сом',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textPrimaryOf(context),
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Текущий рейс #402',
                              style: TextStyle(fontSize: 11, color: AppColors.textSecondaryOf(context)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceOf(context),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.borderOf(context)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.route_rounded, color: AppColors.primaryOf(context), size: 18),
                                const SizedBox(width: 6),
                                Text(
                                  'Рейсов',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondaryOf(context)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$tripsCount рейсов',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimaryOf(context),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '100% выполнено',
                              style: TextStyle(fontSize: 11, color: AppColors.emeraldOf(context), fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceOf(context),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.borderOf(context)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.thumb_up_alt_rounded, color: Colors.amber, size: 18),
                                const SizedBox(width: 6),
                                Text(
                                  'Отзывы',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondaryOf(context)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '⭐ $rating',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimaryOf(context),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '48 оценок 5.0',
                              style: TextStyle(fontSize: 11, color: AppColors.textSecondaryOf(context)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // 4. Contact Dispatcher Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderOf(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.support_agent_rounded, color: AppColors.primaryOf(context), size: 22),
                          const SizedBox(width: 8),
                          Text(
                            'Связь с диспетчером JolCargo',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimaryOf(context),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Поддержка по маршруту, складам WB и Дордой (07:00 – 23:00)',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondaryOf(context)),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _makePhoneCall('+996 700 112 233'),
                              icon: const Icon(Icons.phone_in_talk_rounded, size: 18),
                              label: const Text('Звонок', style: TextStyle(fontWeight: FontWeight.w800)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.emeraldOf(context),
                                foregroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
                                minimumSize: const Size.fromHeight(46),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _openTelegram('jolkargo_dispatch'),
                              icon: Icon(Icons.send_rounded, size: 18, color: AppColors.primaryOf(context)),
                              label: Text('Telegram', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.primaryOf(context))),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primaryOf(context),
                                side: BorderSide(color: AppColors.primaryOf(context), width: 1.2),
                                minimumSize: const Size.fromHeight(46),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // 5. Recent Workshop Reviews
                Text(
                  'Отзывы швейных цехов',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimaryOf(context),
                  ),
                ),
                const SizedBox(height: 8),
                _buildReviewItem(
                  workshopName: 'Цех "Айпери" (Восток-5)',
                  comment: 'Приехал точно ко времени. Баулы аккуратно расставил у дверей кузова, пропуск на WB проверил сам.',
                  date: 'Вчера',
                  rating: 5.0,
                ),
                const SizedBox(height: 8),
                _buildReviewItem(
                  workshopName: 'Цех "StyleKG" (ТЭЦ)',
                  comment: 'Отличный водитель, вежливый. Доставили партию на склад без задержек. Спасибо!',
                  date: '3 дня назад',
                  rating: 5.0,
                ),
                const SizedBox(height: 18),

                // 6. Settings & Quick Actions
                Material(
                  color: AppColors.surfaceOf(context),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.borderOf(context)),
                    ),
                    child: Column(
                      children: [
                      // Dark Mode Switch ListTile
                      SwitchListTile(
                        value: isDark,
                        onChanged: (val) => context.read<ThemeCubit>().toggleTheme(),
                        secondary: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                            color: isDark ? Colors.amber : Colors.blueGrey,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          'Тёмная тема',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimaryOf(context),
                          ),
                        ),
                        subtitle: Text(
                          isDark ? 'Включена' : 'Выключена',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondaryOf(context)),
                        ),
                      ),
                      Divider(color: AppColors.borderOf(context), height: 1),

                      // Switch Role ListTile
                      ListTile(
                        onTap: () => RoleSwitchSheet.show(context),
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.primaryLightOf(context),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.swap_horiz_rounded, color: AppColors.primaryOf(context), size: 20),
                        ),
                        title: Text(
                          'Переключить режим на "Швейный цех"',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimaryOf(context),
                          ),
                        ),
                        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondaryOf(context)),
                      ),
                      Divider(color: AppColors.borderOf(context), height: 1),

                      // Vehicle documents
                      ListTile(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Документы проверены: Техпаспорт и ОСАГО активны')),
                          );
                        },
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.emeraldLightOf(context),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.verified_user_rounded, color: AppColors.emeraldOf(context), size: 20),
                        ),
                        title: Text(
                          'Документы авто и верификация',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimaryOf(context),
                          ),
                        ),
                        subtitle: Text('Статус: Проверено JolCargo KG', style: TextStyle(fontSize: 11, color: AppColors.emeraldOf(context))),
                        trailing: Icon(Icons.check_circle_rounded, color: AppColors.emeraldOf(context), size: 18),
                      ),
                      Divider(color: AppColors.borderOf(context), height: 1),

                      // Logout
                      ListTile(
                        onTap: () => context.push('/welcome'),
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0x33EF4444) : const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 20),
                        ),
                        title: const Text(
                          'Выйти из профиля',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.redAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildReviewItem({
    required String workshopName,
    required String comment,
    required String date,
    required double rating,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                workshopName,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimaryOf(context),
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.star_rounded, size: 15, color: Colors.amber),
                  const SizedBox(width: 3),
                  Text(
                    '$rating',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimaryOf(context),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '• $date',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondaryOf(context)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            comment,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondaryOf(context),
            ),
          ),
        ],
      ),
    );
  }
}

