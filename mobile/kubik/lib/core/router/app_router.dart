import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../../features/corridors/presentation/screens/home_screen.dart';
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
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: AppColors.border, width: 1.2),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  index: 0,
                  icon: Icons.hub_rounded,
                  label: 'Рейсы',
                ),
                _buildNavItem(
                  index: 1,
                  icon: Icons.grid_view_rounded,
                  label: 'Кузов Porter',
                ),
                _buildNavItem(
                  index: 2,
                  icon: Icons.local_shipping_rounded,
                  label: 'В пути',
                ),
                _buildNavItem(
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
            color: isSelected ? AppColors.electricBlueLight : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected ? AppColors.electricBlue : AppColors.textSecondary,
              ),
              if (isSelected) ...[
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.electricBlue,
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
