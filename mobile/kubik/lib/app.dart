import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/cubit/theme_cubit.dart';
import 'core/router/app_router.dart';
import 'core/network/cubit/api_config_cubit.dart';
import 'core/network/cubit/api_config_state.dart';
import 'features/corridors/data/corridors_repository.dart';
import 'features/cargo_bay/data/cargo_bay_repository.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/corridors/cubit/corridors_cubit.dart';
import 'features/booking/cubit/booking_cubit.dart';
import 'features/tracking/cubit/tracking_cubit.dart';
import 'features/history/cubit/history_cubit.dart';
import 'features/profile/cubit/profile_cubit.dart';

class JolCargoApp extends StatefulWidget {
  const JolCargoApp({super.key});

  @override
  State<JolCargoApp> createState() => _JolCargoAppState();
}

class _JolCargoAppState extends State<JolCargoApp> {
  late final ApiConfigCubit _apiConfigCubit;
  late final CorridorsRepository _corridorsRepository;
  late final CargoBayRepository _cargoBayRepository;
  late final CorridorsCubit _corridorsCubit;

  @override
  void initState() {
    super.initState();
    _apiConfigCubit = ApiConfigCubit();
    _corridorsRepository = CorridorsRepository(
      apiClient: _apiConfigCubit.apiClient,
      getMode: () => _apiConfigCubit.state.mode,
      getAutoFallback: () => _apiConfigCubit.state.autoFallbackToMock,
    );
    _cargoBayRepository = CargoBayRepository(
      apiClient: _apiConfigCubit.apiClient,
      getMode: () => _apiConfigCubit.state.mode,
      getAutoFallback: () => _apiConfigCubit.state.autoFallbackToMock,
    );
    _corridorsCubit = CorridorsCubit(repository: _corridorsRepository);
  }

  @override
  void dispose() {
    _corridorsCubit.close();
    _apiConfigCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<CorridorsRepository>.value(
          value: _corridorsRepository,
        ),
        RepositoryProvider<CargoBayRepository>.value(
          value: _cargoBayRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
          BlocProvider<ApiConfigCubit>.value(value: _apiConfigCubit),
          BlocProvider<AuthCubit>(create: (_) => AuthCubit()),
          BlocProvider<CorridorsCubit>.value(value: _corridorsCubit),
          BlocProvider<BookingCubit>(create: (_) => BookingCubit()),
          BlocProvider<TrackingCubit>(create: (_) => TrackingCubit()),
          BlocProvider<HistoryCubit>(create: (_) => HistoryCubit()),
          BlocProvider<ProfileCubit>(create: (_) => ProfileCubit()),
        ],
        child: BlocListener<ApiConfigCubit, ApiConfigState>(
          listenWhen: (previous, current) => previous.mode != current.mode,
          listener: (context, state) {
            _corridorsCubit.loadBatches();
          },
          child: BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeMode) {
              return MaterialApp.router(
                title: 'JolCargo (CargoPool KG)',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeMode,
                routerConfig: AppRouter.router,
              );
            },
          ),
        ),
      ),
    );
  }
}
