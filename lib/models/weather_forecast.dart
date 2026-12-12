/// One day of weather forecast.
class DailyWeather {
  const DailyWeather({
    required this.date,
    required this.tMax,
    required this.tMin,
    required this.precipitationMm,
  });

  final DateTime date;
  final double tMax;
  final double tMin;
  final double precipitationMm;
}

/// A daily forecast for a region, as returned by the Open-Meteo API.
class WeatherForecast {
  const WeatherForecast({required this.days, required this.isLive});

  final List<DailyWeather> days;

  /// `false` when the data is a simulated offline fallback.
  final bool isLive;

  double get totalPrecipitationMm =>
      days.fold(0, (sum, d) => sum + d.precipitationMm);

  /// Parses the `daily` block of an Open-Meteo `/v1/forecast` response.
  factory WeatherForecast.fromOpenMeteoJson(Map<String, dynamic> json) {
    final daily = json['daily'] as Map<String, dynamic>?;
    if (daily == null) {
      throw const FormatException('Missing "daily" block in Open-Meteo response');
    }
    final dates = (daily['time'] as List).cast<String>();
    final tMax = daily['temperature_2m_max'] as List;
    final tMin = daily['temperature_2m_min'] as List;
    final rain = daily['precipitation_sum'] as List;

    return WeatherForecast(
      isLive: true,
      days: [
        for (var i = 0; i < dates.length; i++)
          DailyWeather(
            date: DateTime.parse(dates[i]),
            tMax: (tMax[i] as num?)?.toDouble() ?? 0,
            tMin: (tMin[i] as num?)?.toDouble() ?? 0,
            precipitationMm: (rain[i] as num?)?.toDouble() ?? 0,
          ),
      ],
    );
  }
}
