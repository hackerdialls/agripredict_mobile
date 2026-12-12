import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../models/region.dart';
import '../models/weather_forecast.dart';

/// Fetches daily weather forecasts from the free Open-Meteo REST API
/// (https://open-meteo.com, no API key), with an offline fallback.
class WeatherRepository {
  WeatherRepository({http.Client? client, DateTime Function()? clock})
      : _client = client ?? http.Client(),
        _clock = clock ?? DateTime.now;

  final http.Client _client;
  final DateTime Function() _clock;

  static const _host = 'api.open-meteo.com';

  Uri forecastUri(Region region, {int days = 14}) => Uri.https(_host, '/v1/forecast', {
        'latitude': '${region.latitude}',
        'longitude': '${region.longitude}',
        'daily': 'temperature_2m_max,temperature_2m_min,precipitation_sum',
        'timezone': 'Africa/Abidjan',
        'forecast_days': '${days.clamp(1, 16)}',
      });

  /// Returns the live forecast, or a simulated one when the API is unreachable.
  Future<WeatherForecast> forecast(Region region, {int days = 14}) async {
    try {
      final response = await _client
          .get(forecastUri(region, days: days))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw http.ClientException('HTTP ${response.statusCode}');
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return WeatherForecast.fromOpenMeteoJson(json);
    } catch (_) {
      return simulatedForecast(days: days);
    }
  }

  /// Seasonal offline forecast, same formulas as AgriPredict `open_meteo.py`.
  WeatherForecast simulatedForecast({int days = 14}) {
    final today = _clock();
    final start = DateTime(today.year, today.month, today.day);
    final dayOfYear = start.difference(DateTime(start.year)).inDays + 1;
    double season(int offset, int i) =>
        math.sin(2 * math.pi * (dayOfYear + i + offset) / 365);

    return WeatherForecast(
      isLive: false,
      days: [
        for (var i = 0; i < days; i++)
          DailyWeather(
            date: start.add(Duration(days: i)),
            tMax: 33.0 + 3.5 * season(-90, i),
            tMin: 22.0 + 2.5 * season(-90, i),
            precipitationMm: math.max(0, 4.0 + 3.0 * season(90, i)),
          ),
      ],
    );
  }
}
