import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/corridors/cubit/corridors_cubit.dart';
import 'features/booking/cubit/booking_cubit.dart';
import 'features/tracking/cubit/tracking_cubit.dart';
import 'features/history/cubit/history_cubit.dart';
import 'features/profile/cubit/profile_cubit.dart';

class JolCargoApp extends StatelessWidget {
  const JolCargoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (_) => AuthCubit(),
        ),
        BlocProvider<CorridorsCubit>(
          create: (_) => CorridorsCubit(),
        ),
        BlocProvider<BookingCubit>(
          create: (_) => BookingCubit(),
        ),
        BlocProvider<TrackingCubit>(
          create: (_) => TrackingCubit(),
        ),
        BlocProvider<HistoryCubit>(
          create: (_) => HistoryCubit(),
        ),
        BlocProvider<ProfileCubit>(
          create: (_) => ProfileCubit(),
        ),
      ],
      child: MaterialApp.router(
        title: 'JolCargo (CargoPool KG)',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
