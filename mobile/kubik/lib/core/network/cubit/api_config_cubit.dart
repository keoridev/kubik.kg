import 'package:flutter_bloc/flutter_bloc.dart';
import '../api_config.dart';
import '../api_client.dart';
import 'api_config_state.dart';

class ApiConfigCubit extends Cubit<ApiConfigState> {
  late final JolCargoApiClient apiClient;

  ApiConfigCubit({String? initialBaseUrl, DataSourceMode initialMode = DataSourceMode.mock})
      : super(ApiConfigState(
          mode: initialMode,
          baseUrl: initialBaseUrl ?? ApiConfig.platformDefaultUrl,
        )) {
    apiClient = JolCargoApiClient(getBaseUrl: () => state.baseUrl);
  }

  void setMode(DataSourceMode mode) {
    if (state.mode == mode) return;
    if (isClosed) return;
    emit(state.copyWith(mode: mode, clearPingError: true));
  }

  void toggleMode() {
    final newMode = state.isMock ? DataSourceMode.backend : DataSourceMode.mock;
    setMode(newMode);
  }

  void setBaseUrl(String url) {
    final cleanUrl = url.trim();
    if (cleanUrl.isEmpty || cleanUrl == state.baseUrl) return;
    if (isClosed) return;
    emit(state.copyWith(
      baseUrl: cleanUrl,
      isBackendHealthy: null,
      clearPingError: true,
    ));
  }

  void setAutoFallback(bool value) {
    if (isClosed) return;
    emit(state.copyWith(autoFallbackToMock: value));
  }

  Future<bool> pingServer({String? testUrl}) async {
    if (isClosed) return false;
    emit(state.copyWith(isCheckingHealth: true, clearPingError: true));
    final result = await apiClient.checkHealth(overrideBaseUrl: testUrl);

    if (isClosed) return false;
    final isHealthy = result['healthy'] == true;
    final latency = result['latencyMs'] as int?;
    final error = result['error']?.toString();

    emit(state.copyWith(
      isCheckingHealth: false,
      isBackendHealthy: isHealthy,
      lastPingLatencyMs: latency,
      lastPingError: error,
    ));

    return isHealthy;
  }

  @override
  Future<void> close() {
    apiClient.close();
    return super.close();
  }
}
