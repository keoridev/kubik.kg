import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kubik/core/network/api_config.dart';
import 'package:kubik/core/network/cubit/api_config_cubit.dart';
import 'package:kubik/core/network/widgets/data_mode_switch_button.dart';
import 'package:kubik/features/corridors/data/corridors_repository.dart';

void main() {
  group('ApiConfigCubit', () {
    test('initializes with default mock mode and platform url', () {
      final cubit = ApiConfigCubit();
      expect(cubit.state.mode, DataSourceMode.mock);
      expect(cubit.state.isMock, isTrue);
      expect(cubit.state.isBackend, isFalse);
      expect(cubit.state.autoFallbackToMock, isTrue);
      cubit.close();
    });

    test('toggles mode between mock and backend', () {
      final cubit = ApiConfigCubit();
      expect(cubit.state.isMock, isTrue);

      cubit.toggleMode();
      expect(cubit.state.isBackend, isTrue);
      expect(cubit.state.mode, DataSourceMode.backend);

      cubit.toggleMode();
      expect(cubit.state.isMock, isTrue);
      expect(cubit.state.mode, DataSourceMode.mock);
      cubit.close();
    });

    test('updates base URL cleanly', () {
      final cubit = ApiConfigCubit();
      cubit.setBaseUrl('http://192.168.1.150:8080');
      expect(cubit.state.baseUrl, 'http://192.168.1.150:8080');
      cubit.close();
    });
  });

  group('CorridorsRepository with Mock Mode', () {
    test('returns static mock batches when mode is mock', () async {
      final cubit = ApiConfigCubit();
      final repo = CorridorsRepository(
        apiClient: cubit.apiClient,
        getMode: () => cubit.state.mode,
        getAutoFallback: () => cubit.state.autoFallbackToMock,
      );

      final batches = await repo.getLiveBatches();
      expect(batches.isNotEmpty, isTrue);
      expect(batches.length, 4);
      expect(batches.first.id, 'BATCH-402');
      cubit.close();
    });
  });

  group('DataModeSwitchButton and DataSourceSheet UI', () {
    testWidgets('renders compact button and opens sheet to toggle mode', (tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final cubit = ApiConfigCubit();

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: const Scaffold(
              appBar: PreferredSize(
                preferredSize: Size.fromHeight(56),
                child: Row(
                  children: [
                    DataModeSwitchButton(isCompact: true),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Should show 'Mock' label
      expect(find.text('Mock'), findsOneWidget);

      // Tap on switch button
      await tester.tap(find.byType(DataModeSwitchButton));
      await tester.pumpAndSettle();

      // Sheet opens
      expect(find.text('Источник данных приложения'), findsOneWidget);
      expect(find.textContaining('Статичные данные'), findsOneWidget);
      expect(find.textContaining('Реальный Backend API'), findsOneWidget);

      // Select backend mode
      await tester.tap(find.textContaining('Реальный Backend API'));
      await tester.pumpAndSettle();

      // Scroll to apply button if needed and tap
      final applyButton = find.text('Применить режим');
      await tester.ensureVisible(applyButton);
      await tester.tap(applyButton);
      await tester.pumpAndSettle();

      // State is now backend
      expect(cubit.state.isBackend, isTrue);
      expect(find.text('Backend'), findsOneWidget);

      cubit.close();
    });
  });
}
