import 'dart:math' as math;

import '../data/crop_catalog.dart';
import '../models/crop.dart';
import '../models/weather_forecast.dart';

/// Growing degree days (GDD) for one day, single-triangle method
/// (Baskerville-Emin), ported from AgriPredict `crop/thermal_time.py`.
double dailyGdd({
  required double tMin,
  required double tMax,
  required double tBase,
  required double tCeiling,
}) {
  final tMinEff = math.min(math.max(tMin, tBase), tCeiling);
  final tMaxEff = math.min(tMax, tCeiling);
  final tMean = (tMinEff + tMaxEff) / 2;
  final tAmp = (tMaxEff - tMinEff) / 2;

  if (tMean <= tBase) return 0;
  if (tMinEff >= tBase) return tMean - tBase;

  final theta = math.acos((tBase - tMean) / (tAmp + 1e-10));
  return math.max(0, ((tMean - tBase) * theta + tAmp * math.sin(theta)) / math.pi);
}

/// Result of a thermal-time analysis of a forecast for one crop.
class ThermalTimeResult {
  const ThermalTimeResult({
    required this.dailyGdd,
    required this.cumulativeGdd,
  });

  final List<double> dailyGdd;
  final List<double> cumulativeGdd;

  double get totalGdd => cumulativeGdd.isEmpty ? 0 : cumulativeGdd.last;

  double get averageDailyGdd =>
      dailyGdd.isEmpty ? 0 : totalGdd / dailyGdd.length;
}

/// Accumulates GDD over the forecast days for [crop].
ThermalTimeResult thermalTime(Crop crop, WeatherForecast forecast) {
  final daily = <double>[];
  final cumulative = <double>[];
  var sum = 0.0;
  for (final day in forecast.days) {
    final g = dailyGdd(
      tMin: day.tMin,
      tMax: day.tMax,
      tBase: crop.baseTempC,
      tCeiling: crop.maxTempC,
    );
    sum += g;
    daily.add(g);
    cumulative.add(sum);
  }
  return ThermalTimeResult(dailyGdd: daily, cumulativeGdd: cumulative);
}

/// Name of the phenological stage reached for a cumulative GDD value.
String stageFor(Crop crop, double cumulativeGdd) {
  for (var i = 0; i < crop.stageThresholds.length; i++) {
    if (cumulativeGdd < crop.stageThresholds[i]) return stageNames[i];
  }
  return stageNames.last;
}

/// Estimated number of days to reach maturity at the forecast's average
/// GDD rate, or `null` if no heat accumulates.
int? daysToMaturity(Crop crop, ThermalTimeResult result) {
  final rate = result.averageDailyGdd;
  if (rate <= 0) return null;
  return (crop.gddRequired / rate).ceil();
}
