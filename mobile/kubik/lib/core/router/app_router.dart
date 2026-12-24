import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../../features/corridors/presentation/screens/home_screen.dart';
import '../../features/corridors/presentation/screens/driver_mode_screen.dart';
import '../../features/corridors/presentation/screens/driver_wallet_screen.dart';
import '../../features/corridors/presentation/screens/driver_profile_screen.dart';
import '../../features/corridors/models/batch_trip.dart';
import '../../features/cargo_bay/presentation/screens/cargo_bay_screen.dart';
import '../../features/cargo_bay/presentation/screens/tracking_qr_screen.dart';
import '../../features/tracking/presentation/screens/active_deliveries_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/booking/presentation/screens/order_confirmation_screen.dart';
import '../../features/booking/models/booking_order.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/auth/presentation/screens/workshop_auth_screen.dart';
import '../../features/auth/presentation/screens/driver_auth_screen.dart';
import '../../features/auth/cubit/auth_cubit.dart';
import '../../features/auth/cubit/auth_state.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/splash/presentation/screens/truck_animation_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ScaffoldWithBottomNav(navigationShell: navigationShell);
        },
        branches: [
          // Tab 1: Home / Live Batches
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          // Tab 2: Cargo Bay interactive selection
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cargo-bay-tab',
                builder: (context, state) => const CargoBayScreen(),
              ),
            ],
          ),
          // Tab 3: Tracking live
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tracking',
                builder: (context, state) => const ActiveDeliveriesScreen(),
              ),
            ],
          ),
          // Tab 4: Workshop Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      // Subroutes
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/cargo-bay',
        builder: (context, state) {
          final trip = state.extra as BatchTrip?;
          return CargoBayScreen(batchTrip: trip);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/tracking-qr',
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>;
          return TrackingQrScreen(
            batchTrip: data['batchTrip'] as BatchTrip,
            bookedSlots: data['bookedSlots'] as List<String>,
            paidAmountSom: data['paidAmountSom'] as int,
            savedSom: data['savedSom'] as int,
            pinCode: data['pinCode'] as String? ??
                (data['isDemo'] == false ? 'нет' : '4829'),
            qrCodeHash: data['qrCodeHash'] as String?,
            isDemo: data['isDemo'] as bool? ?? true,
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/order-confirmation',
        builder: (context, state) {
          final order = state.extra as BookingOrder;
          return OrderConfirmationScreen(order: order);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/auth/workshop',
        builder: (context, state) => const WorkshopAuthScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/auth/driver',
        builder: (context, state) => const DriverAuthScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/truck-animation',
        builder: (context, state) => const TruckAnimationScreen(),
      ),
    ],
  );
}

class ScaffoldWithBottomNav extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const ScaffoldWithBottomNav({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        if (authState.isDriver) {
          return const DriverMainShell();
        }
        return _WorkshopScaffold(navigationShell: navigationShell);
      },
    );
  }
}

class DriverMainShell extends StatefulWidget {
  const DriverMainShell({super.key});

  @override
  State<DriverMainShell> createState() => _DriverMainShellState();
}

class _DriverMainShellState extends State<DriverMainShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    DriverModeScreen(showAppBar: true),
    DriverWalletScreen(),
    DriverProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceOf(context),
          border: Border(
            top: BorderSide(color: AppColors.borderOf(context), width: 1.2),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDriverNavItem(
                  index: 0,
                  icon: Icons.navigation_rounded,
                  label: 'Маршрут',
                ),
                _buildDriverNavItem(
                  index: 1,
                  icon: Icons.account_balance_wallet_rounded,
                  label: 'Баланс',
                ),
                _buildDriverNavItem(
                  index: 2,
                  icon: Icons.local_shipping_rounded,
                  label: 'Профиль',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDriverNavItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _currentIndex == index;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.emeraldLightOf(context)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected ? AppColors.emeraldOf(context) : AppColors.textSecondaryOf(context),
              ),
              if (isSelected) ...[
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.emeraldOf(context),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkshopScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const _WorkshopScaffold({required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceOf(context),
          border: Border(
            top: BorderSide(color: AppColors.borderOf(context), width: 1.2),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  context: context,
                  index: 0,
                  icon: Icons.hub_rounded,
                  label: 'Рейсы',
                ),
                _buildNavItem(
                  context: context,
                  index: 1,
                  icon: Icons.grid_view_rounded,
                  label: 'Кузов Porter',
                ),
                _buildNavItem(
                  context: context,
                  index: 2,
                  icon: Icons.local_shipping_rounded,
                  label: 'В пути',
                ),
                _buildNavItem(
                  context: context,
                  index: 3,
                  icon: Icons.storefront_rounded,
                  label: 'Мой цех',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = navigationShell.currentIndex == index;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryLightOf(context)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected ? AppColors.primaryOf(context) : AppColors.textSecondaryOf(context),
              ),
              if (isSelected) ...[
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryOf(context),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
