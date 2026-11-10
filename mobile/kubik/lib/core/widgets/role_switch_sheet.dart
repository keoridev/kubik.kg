import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../../features/auth/cubit/auth_cubit.dart';
import '../../features/auth/models/auth_user.dart' as auth;
import '../../features/corridors/cubit/corridors_cubit.dart';
import '../../features/corridors/cubit/corridors_state.dart';
import '../network/widgets/data_mode_switch_button.dart';

class RoleSwitchSheet {
  static void show(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    final corridorsCubit = context.read<CorridorsCubit>();
    final isDriver = authState.isDriver;
    final user = authState.user;

    final titleName = user?.displayName ?? (isDriver ? 'Азамат Касымов' : 'Швейный цех "Айпери"');
    final subInfo = user?.subtitleInfo ?? (isDriver ? 'Hyundai Porter II • 01KG 774 AB' : 'Район ТЭЦ • ул. Лермонтова');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.borderOf(ctx),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // User Info
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: isDriver
                          ? AppColors.emeraldLight
                          : AppColors.electricBlueLight,
                      child: Icon(
                        isDriver
                            ? Icons.local_shipping_rounded
                            : Icons.storefront_rounded,
                        color: isDriver
                            ? AppColors.emeraldDark
                            : AppColors.electricBlue,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            titleName,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimaryOf(ctx),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subInfo,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondaryOf(ctx),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Divider(color: AppColors.borderOf(ctx), height: 1),
                const SizedBox(height: 16),

                // Role Switcher Title
                Text(
                  'Выберите роль в JolCargo',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimaryOf(ctx),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    // Workshop option
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          corridorsCubit.switchRole(UserRole.sellerWorkshop);
                          context.read<AuthCubit>().switchRole(auth.UserRole.workshop);
                          Navigator.of(ctx).pop();
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
                          decoration: BoxDecoration(
                            color: !isDriver ? AppColors.primaryLightOf(ctx) : AppColors.surfaceOf(ctx),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: !isDriver ? AppColors.primaryOf(ctx) : AppColors.borderOf(ctx),
                              width: !isDriver ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.storefront_rounded,
                                color: !isDriver ? AppColors.primaryOf(ctx) : AppColors.textSecondaryOf(ctx),
                                size: 24,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Швейный цех',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: !isDriver ? FontWeight.w800 : FontWeight.w600,
                                  color: !isDriver ? AppColors.primaryDarkOf(ctx) : AppColors.textPrimaryOf(ctx),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Driver option
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          corridorsCubit.switchRole(UserRole.porterDriver);
                          context.read<AuthCubit>().switchRole(auth.UserRole.driver);
                          Navigator.of(ctx).pop();
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
                          decoration: BoxDecoration(
                            color: isDriver ? AppColors.emeraldLightOf(ctx) : AppColors.surfaceOf(ctx),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDriver ? AppColors.emeraldOf(ctx) : AppColors.borderOf(ctx),
                              width: isDriver ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.local_shipping_rounded,
                                color: isDriver ? AppColors.emeraldOf(ctx) : AppColors.textSecondaryOf(ctx),
                                size: 24,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Водитель',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isDriver ? FontWeight.w800 : FontWeight.w600,
                                  color: isDriver ? AppColors.emeraldDarkOf(ctx) : AppColors.textPrimaryOf(ctx),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Data Mode Switcher
                Text(
                  'Источник данных',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondaryOf(ctx),
                  ),
                ),
                const SizedBox(height: 8),
                const DataModeSwitchButton(isCompact: false),
                const SizedBox(height: 16),

                // Quick Switch / Logout
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.push('/welcome');
                  },
                  icon: const Icon(Icons.logout_rounded, size: 18, color: Colors.redAccent),
                  label: const Text(
                    'Сменить аккаунт / Выйти',
                    style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

