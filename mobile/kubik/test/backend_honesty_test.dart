import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kubik/core/network/api_client.dart';
import 'package:kubik/core/network/api_config.dart';
import 'package:kubik/features/cargo_bay/cubit/cargo_bay_state.dart';
import 'package:kubik/features/cargo_bay/data/cargo_bay_repository.dart';
import 'package:kubik/features/cargo_bay/models/cargo_unit_type.dart';
import 'package:kubik/features/corridors/data/corridors_repository.dart';

JolCargoApiClient _api(int status, Object body) => JolCargoApiClient(
      getBaseUrl: () => 'http://test',
      client: MockClient((_) async => http.Response.bytes(utf8.encode(jsonEncode(body)), status)),
    );

CargoBayRepository _cargo(int status, Object body) => CargoBayRepository(
      apiClient: _api(status, body),
      getMode: () => DataSourceMode.backend,
      getAutoFallback: () => true, // значение по умолчанию в приложении
    );

void main() {
  final conflict = {
    'success': false,
    'error': {'code': 'SLOT_ALREADY_TAKEN', 'message': 'Место занято'},
  };

  test('отказ сервера в брони не превращается в фейковый талон', () {
    expect(
      _cargo(409, conflict).submitBooking(
          tripId: 't', slotCodes: ['B1'], unitType: 'bags', unitsCount: 4, workshopName: 'Цех'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'SLOT_ALREADY_TAKEN')),
    );
  });

  test('неверный ПИН не превращается в успешную приемку', () {
    expect(_cargo(404, conflict).driverCheckin(qrOrPin: '0000'), throwsA(isA<ApiException>()));
  });

  test('пустой ответ сервера — это пустой список, а не демо-рейсы', () async {
    final repo = CorridorsRepository(
      apiClient: _api(200, {'success': true, 'data': []}),
      getMode: () => DataSourceMode.backend,
      getAutoFallback: () => true,
    );
    expect(await repo.getLiveBatches(hubId: 'wb'), isEmpty);
  });

  test('цена совпадает с серверной: скидка растет на 50 сом, минимум 300', () {
    int price(List<String> ids) => CargoBayState(
          batchTrip: CorridorsRepository.mockBatches.first,
          unitType: CargoUnitType.bags,
          slots: CargoBayRepository.defaultMockSlots,
          selectedSlotIds: ids,
        ).totalCalculatedPriceSom;
    expect(price(['B1', 'B2']), 850);
    // Порядок нажатий не влияет на цену
    expect(price(['C1', 'B1', 'B2']), price(['B1', 'B2', 'C1']));
    // 450 + 400 + 400 + 350
    expect(price(['B1', 'B2', 'C1', 'C2']), 1600);
  });
}
