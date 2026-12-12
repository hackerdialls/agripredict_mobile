import 'dart:convert';

import 'package:agripredict_mobile/data/crop_catalog.dart';
import 'package:agripredict_mobile/data/weather_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final abidjan = regions.first;

  const sample = {
    'daily': {
      'time': ['2026-12-12', '2026-12-13'],
      'temperature_2m_max': [31.5, 32.0],
      'temperature_2m_min': [24.1, 23.8],
      'precipitation_sum': [0.0, 6.2],
    },
  };

  test('builds the Open-Meteo request for the region', () {
    final uri = WeatherRepository().forecastUri(abidjan);
    expect(uri.host, 'api.open-meteo.com');
    expect(uri.queryParameters['latitude'], '5.35');
    expect(uri.queryParameters['forecast_days'], '14');
  });

  test('parses a live Open-Meteo response', () async {
    final client = MockClient((_) async => http.Response(jsonEncode(sample), 200));
    final forecast = await WeatherRepository(client: client).forecast(abidjan);

    expect(forecast.isLive, isTrue);
    expect(forecast.days, hasLength(2));
    expect(forecast.days[1].tMax, 32.0);
    expect(forecast.totalPrecipitationMm, closeTo(6.2, 1e-9));
  });

  test('falls back to a simulated forecast on HTTP error', () async {
    final client = MockClient((_) async => http.Response('down', 503));
    final repo = WeatherRepository(client: client, clock: () => DateTime(2026, 12, 12));
    final forecast = await repo.forecast(abidjan);

    expect(forecast.isLive, isFalse);
    expect(forecast.days, hasLength(14));
    expect(forecast.days.first.date, DateTime(2026, 12, 12));
  });
}
