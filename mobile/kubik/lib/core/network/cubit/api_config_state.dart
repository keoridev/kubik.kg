import 'package:equatable/equatable.dart';
import '../api_config.dart';

class ApiConfigState extends Equatable {
  final DataSourceMode mode;
  final String baseUrl;
  final bool isCheckingHealth;
  final bool? isBackendHealthy;
  final int? lastPingLatencyMs;
  final String? lastPingError;
  final bool autoFallbackToMock;

  const ApiConfigState({
    this.mode = DataSourceMode.mock,
    required this.baseUrl,
    this.isCheckingHealth = false,
    this.isBackendHealthy,
    this.lastPingLatencyMs,
    this.lastPingError,
    this.autoFallbackToMock = true,
  });

  bool get isMock => mode == DataSourceMode.mock;
  bool get isBackend => mode == DataSourceMode.backend;

  ApiConfigState copyWith({
    DataSourceMode? mode,
    String? baseUrl,
    bool? isCheckingHealth,
    bool? isBackendHealthy,
    int? lastPingLatencyMs,
    String? lastPingError,
    bool? autoFallbackToMock,
    bool clearPingError = false,
  }) {
    return ApiConfigState(
      mode: mode ?? this.mode,
      baseUrl: baseUrl ?? this.baseUrl,
      isCheckingHealth: isCheckingHealth ?? this.isCheckingHealth,
      isBackendHealthy: isBackendHealthy ?? this.isBackendHealthy,
      lastPingLatencyMs: lastPingLatencyMs ?? this.lastPingLatencyMs,
      lastPingError: clearPingError ? null : (lastPingError ?? this.lastPingError),
      autoFallbackToMock: autoFallbackToMock ?? this.autoFallbackToMock,
    );
  }

  @override
  List<Object?> get props => [
        mode,
        baseUrl,
        isCheckingHealth,
        isBackendHealthy,
        lastPingLatencyMs,
        lastPingError,
        autoFallbackToMock,
      ];
}
