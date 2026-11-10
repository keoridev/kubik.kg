import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/cubit/theme_cubit.dart';
import '../../../../core/widgets/role_switch_sheet.dart';
import '../../../../core/network/widgets/data_source_sheet.dart';
import '../../../../core/widgets/jolcargo_logo.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/cubit/auth_cubit.dart';
import '../../cubit/profile_cubit.dart';
import '../../cubit/profile_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onLongPress: () => DataSourceSheet.show(context),
          behavior: HitTestBehavior.opaque,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const JolCargoLogo(size: 26),
              const SizedBox(width: 8),
              Text(
                'JolCargo',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimaryOf(context),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '• Кабинет',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondaryOf(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: isDark ? Colors.amber : AppColors.textSecondaryOf(context),
            ),
            tooltip: 'Переключить тему',
          ),
          IconButton(
            onPressed: () => RoleSwitchSheet.show(context),
            icon: Icon(
              Icons.swap_horiz_rounded,
              color: AppColors.primaryOf(context),
            ),
            tooltip: 'Сменить роль',
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          final cubit = context.read<ProfileCubit>();

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Workshop Banner Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderOf(context)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: AppColors.primaryLightOf(context),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(Icons.business_center, color: AppColors.primaryOf(context), size: 28),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.companyName,
                                  style: TextStyle(
                                    color: AppColors.textPrimaryOf(context),
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  state.legalForm,
                                  style: TextStyle(
                                    color: AppColors.textSecondaryOf(context),
                                    fontSize: 13,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceRaisedOf(context),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: AppColors.borderOf(context)),
                                      ),
                                      child: Text(
                                        'ИНН: ${state.inn}',
                                        style: TextStyle(
                                          color: AppColors.textPrimaryOf(context),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: isDark ? const Color(0x33A855F7) : const Color(0xFFF3E8FF),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        state.wbSellerId,
                                        style: TextStyle(
                                          color: isDark ? const Color(0xFFC084FC) : const Color(0xFF9333EA),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Divider(color: AppColors.borderOf(context), height: 1),
                      const SizedBox(height: 16),

                      // Metrics
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '${state.totalSavedKgs} сом',
                                    style: TextStyle(
                                      color: AppColors.emeraldOf(context),
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Экономия на пулинге',
                                  style: TextStyle(color: AppColors.textSecondaryOf(context), fontSize: 12, fontWeight: FontWeight.w500),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          Container(width: 1, height: 32, color: AppColors.borderOf(context)),
                          Expanded(
                            child: Column(
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '${state.totalShipmentsCount} рейсов',
                                    style: TextStyle(
                                      color: AppColors.primaryOf(context),
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Отправлено в хабы',
                                  style: TextStyle(color: AppColors.textSecondaryOf(context), fontSize: 12, fontWeight: FontWeight.w500),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Saved Pickup Address
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.borderOf(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.pin_drop, color: AppColors.emeraldOf(context), size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Основной адрес цеха для забора',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimaryOf(context),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Район: ${state.defaultDistrict}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimaryOf(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        state.savedAddress,
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondaryOf(context)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Телефон цеха: ${state.contactPhone}',
                        style: TextStyle(fontSize: 12, color: AppColors.textMutedOf(context)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Settings & Preferences
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.borderOf(context)),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Звонок водителя за 15 минут',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimaryOf(context)),
                        ),
                        subtitle: Text(
                          'Предупреждать цех перед подачей Porter к воротам',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondaryOf(context)),
                        ),
                        activeThumbColor: AppColors.emeraldOf(context),
                        activeTrackColor: AppColors.emeraldLightOf(context),
                        value: state.notifyBeforeArrival,
                        onChanged: cubit.toggleNotify,
                      ),
                      Divider(height: 16, color: AppColors.borderOf(context)),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLightOf(context),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.credit_card, color: AppColors.primaryOf(context), size: 20),
                        ),
                        title: Text(
                          'Привязанная оплата: MBank B2B',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimaryOf(context)),
                        ),
                        subtitle: Text(
                          'Мгновенная оплата слотов без ввода реквизитов',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondaryOf(context)),
                        ),
                        trailing: Icon(Icons.check_circle, color: AppColors.emeraldOf(context), size: 20),
                      ),
                      Divider(height: 16, color: AppColors.borderOf(context)),
                      // Dark Mode Switch ListTile
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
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
                          isDark ? 'Включена (Obsidian Slate)' : 'Выключена (Светлая)',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondaryOf(context)),
                        ),
                      ),
                      Divider(height: 16, color: AppColors.borderOf(context)),
                      // Switch Role ListTile
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        onTap: () => RoleSwitchSheet.show(context),
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.emeraldLightOf(context),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.local_shipping_rounded, color: AppColors.emeraldOf(context), size: 20),
                        ),
                        title: Text(
                          'Переключить режим на "🚛 Водитель"',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimaryOf(context),
                          ),
                        ),
                        subtitle: Text('Экран рейса, баланс и заработок', style: TextStyle(fontSize: 12, color: AppColors.textSecondaryOf(context))),
                        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondaryOf(context)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Dispatcher Support Hotline
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.borderOf(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Диспетчерская служба JolCargo (Бишкек)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimaryOf(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Ежедневно с 06:00 до 22:00. Оперативное перераспределение слотов и решение вопросов на складах WB/Дордой.',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondaryOf(context)),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Звонок диспетчеру: +996 700 112 233')),
                                );
                              },
                              icon: Icon(Icons.call, size: 16, color: AppColors.emeraldOf(context)),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('+996 700 112 233', style: TextStyle(fontSize: 12, color: AppColors.textPrimaryOf(context))),
                              ),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(44),
                                side: BorderSide(color: AppColors.borderOf(context)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Чат в Telegram: @jolkargo_dispatch')),
                                );
                              },
                              icon: Icon(Icons.send, size: 16, color: AppColors.primaryOf(context)),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Telegram', style: TextStyle(fontSize: 12, color: AppColors.textPrimaryOf(context))),
                              ),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(44),
                                side: BorderSide(color: AppColors.borderOf(context)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // About JolCargo Kubik card with replay splash button
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderOf(context)),
                  ),
                  child: Row(
                    children: [
                      const JolCargoLogo(size: 38),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'JolCargo Kubik.kg',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimaryOf(context),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Швейная логистика Бишкека • v1.0.0',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondaryOf(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => context.push('/splash'),
                        icon: Icon(Icons.play_circle_fill_rounded, size: 16, color: AppColors.textSecondaryOf(context)),
                        label: Text('Сплэш', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondaryOf(context))),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      context.read<AuthCubit>().logout();
                      context.push('/welcome');
                    },
                    icon: Icon(Icons.logout_rounded, color: AppColors.amberOf(context)),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Сменить роль или выйти из аккаунта',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.amberOf(context),
                        ),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.amberOf(context).withValues(alpha: 0.5), width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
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
}
