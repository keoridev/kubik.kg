import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? code;

  ApiException(this.message, {this.statusCode, this.code});

  @override
  String toString() => 'ApiException($statusCode, code: $code): $message';
}

class JolCargoApiClient {
  final String Function() getBaseUrl;
  final http.Client _client;

  JolCargoApiClient({
    required this.getBaseUrl,
    http.Client? client,
  }) : _client = client ?? http.Client();

  String get baseUrl => getBaseUrl();

  Uri _buildUri(String path, [Map<String, dynamic>? queryParams]) {
    var rawUrl = baseUrl.trim();
    if (rawUrl.endsWith('/')) {
      rawUrl = rawUrl.substring(0, rawUrl.length - 1);
    }
    if (!path.startsWith('/')) {
      path = '/$path';
    }

    final fullUrl = '$rawUrl$path';
    final parsed = Uri.parse(fullUrl);
    if (queryParams != null && queryParams.isNotEmpty) {
      final cleanParams = <String, String>{};
      queryParams.forEach((key, value) {
        if (value != null && value.toString().isNotEmpty) {
          cleanParams[key] = value.toString();
        }
      });
      return parsed.replace(queryParameters: cleanParams);
    }
    return parsed;
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  /// Check server health at GET /health
  Future<Map<String, dynamic>> checkHealth({String? overrideBaseUrl}) async {
    final startTime = DateTime.now();
    final url = overrideBaseUrl ?? baseUrl;
    final uri = Uri.parse('${url.replaceAll(RegExp(r'/+$'), '')}${ApiConfig.healthEndpoint}');

    try {
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 4));

      final latencyMs = DateTime.now().difference(startTime).inMilliseconds;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        return {
          'healthy': true,
          'latencyMs': latencyMs,
          'statusCode': response.statusCode,
          'data': decoded,
        };
      } else {
        return {
          'healthy': false,
          'latencyMs': latencyMs,
          'statusCode': response.statusCode,
          'error': 'Сервер вернул код ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'healthy': false,
        'error': e.toString(),
      };
    }
  }

  /// GET /api/v1/corridors
  Future<List<Map<String, dynamic>>> getCorridors() async {
    final uri = _buildUri(ApiConfig.corridorsEndpoint);
    final response = await _client
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 6));

    final json = _handleResponse(response);
    final data = json['data'];
    if (data is Map && data['hubs'] is List) {
      return (data['hubs'] as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  /// GET /api/v1/trips?hub=...
  Future<List<Map<String, dynamic>>> getTrips({String? hubId, String? district}) async {
    final uri = _buildUri(ApiConfig.tripsEndpoint, {
      ...?hubId != null ? {'hub': hubId} : null,
      ...?district != null ? {'district': district} : null,
    });

    final response = await _client
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 6));

    final json = _handleResponse(response);
    final data = json['data'];
    if (data is List) {
      return data.cast<Map<String, dynamic>>();
    }
    return [];
  }

  /// GET /api/v1/trips/:id/slots
  Future<Map<String, dynamic>> getTripSlots(String tripId) async {
    final uri = _buildUri(ApiConfig.tripSlotsEndpoint(tripId));
    final response = await _client
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 6));

    final json = _handleResponse(response);
    if (json['data'] is Map<String, dynamic>) {
      return json['data'] as Map<String, dynamic>;
    }
    return json;
  }

  /// POST /api/v1/bookings
  Future<Map<String, dynamic>> createBooking({
    required String tripId,
    required List<String> slotCodes,
    required String unitType, // 'bags', 'boxes', 'rolls'
    required int unitsCount,
    required String workshopName,
    String? workshopId,
    String? pickupAddress,
    double lat = 42.8746,
    double lng = 74.5698,
  }) async {
    final uri = _buildUri(ApiConfig.bookingsEndpoint);
    final payload = <String, dynamic>{
      'trip_id': tripId,
      'slot_codes': slotCodes,
      'unit_type': unitType,
      'units_count': unitsCount,
      'workshop_name': workshopName,
      ...?workshopId != null ? {'workshop_id': workshopId} : null,
      'pickup_address': pickupAddress ?? 'Бишкек, швейный цех',
      'pickup_coords': {
        'lat': lat,
        'lng': lng,
      },
    };

    final response = await _client
        .post(
          uri,
          headers: _headers,
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 8));

    final json = _handleResponse(response);
    if (json['data'] is Map<String, dynamic>) {
      return json['data'] as Map<String, dynamic>;
    }
    return json;
  }

  /// POST /api/v1/driver/checkin-qr
  Future<Map<String, dynamic>> driverCheckin({
    required String qrOrPin,
    String? photoUrl,
  }) async {
    final uri = _buildUri(ApiConfig.driverCheckinEndpoint);
    final payload = {
      'qr_code_hash': qrOrPin,
      'pin_code': qrOrPin,
      'bag_photo_url': photoUrl ?? 'https://example.com/bag-photo.jpg',
    };

    final response = await _client
        .post(
          uri,
          headers: _headers,
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 8));

    final json = _handleResponse(response);
    if (json['data'] is Map<String, dynamic>) {
      return json['data'] as Map<String, dynamic>;
    }
    return json;
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (e) {
      throw ApiException(
        'Некорректный JSON от сервера: ${response.body}',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return {'data': decoded};
    } else {
      String errorMessage = 'Ошибка запроса (${response.statusCode})';
      String? errorCode;

      if (decoded is Map && decoded['error'] != null) {
        final err = decoded['error'];
        if (err is Map) {
          errorMessage = err['message']?.toString() ?? errorMessage;
          errorCode = err['code']?.toString();
        } else {
          errorMessage = err.toString();
        }
      }

      throw ApiException(
        errorMessage,
        statusCode: response.statusCode,
        code: errorCode,
      );
    }
  }

  void close() {
    _client.close();
  }
}
