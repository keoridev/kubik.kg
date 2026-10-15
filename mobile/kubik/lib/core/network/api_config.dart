import 'package:flutter/foundation.dart';

enum DataSourceMode {
  mock,
  backend;

  bool get isMock => this == DataSourceMode.mock;
  bool get isBackend => this == DataSourceMode.backend;

  String get label => isMock ? 'Mock (Демо)' : 'Go Backend API';
  String get shortLabel => isMock ? 'Mock' : 'Backend';
}

class ApiConfig {
  static const String defaultLocalhostUrl = 'http://localhost:8080';
  static const String defaultAndroidEmulatorUrl = 'http://10.0.2.2:8080';

  static String get platformDefaultUrl {
    if (kIsWeb) return 'http://localhost:8080';
    // For Android emulator vs standard desktop/iOS
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return defaultAndroidEmulatorUrl;
      default:
        return defaultLocalhostUrl;
    }
  }

  // Endpoints
  static const String healthEndpoint = '/health';
  static const String corridorsEndpoint = '/api/v1/corridors';
  static const String tripsEndpoint = '/api/v1/trips';
  static String tripSlotsEndpoint(String tripId) => '/api/v1/trips/$tripId/slots';
  static const String bookingsEndpoint = '/api/v1/bookings';
  static const String driverCheckinEndpoint = '/api/v1/driver/checkin-qr';
  static String tripManifestEndpoint(String tripId) => '/api/v1/driver/trips/$tripId/manifest';
}
