import 'dart:math' as math;

/// Growth model used to describe the biomass curve of a crop.
enum GrowthModel { logistic, gompertz }

/// A crop and its agronomic parameters (ported from AgriPredict `data/cultures/*.json`).
class Crop {
  const Crop({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorHex,
    required this.description,
    required this.model,
    required this.maxYieldKgHa,
    required this.rate,
    required this.inflection,
    required this.durationDays,
    required this.gddRequired,
    required this.baseTempC,
    required this.maxTempC,
    required this.stageThresholds,
    required this.farmGatePriceFcfaKg,
    required this.inputCostFcfaHa,
    required this.nationalYieldKgHa,
  });

  final String id;
  final String name;
  final String emoji;
  final int colorHex;
  final String description;
  final GrowthModel model;

  /// Asymptote of the curve (L for logistic, a for Gompertz), in kg/ha.
  final double maxYieldKgHa;

  /// Growth rate (k for logistic, c for Gompertz), per day.
  final double rate;

  /// Inflection day t0 (logistic) or displacement b (Gompertz).
  final double inflection;

  final int durationDays;
  final double gddRequired;
  final double baseTempC;
  final double maxTempC;

  /// Cumulative growing degree days at which each phenological stage ends.
  final List<double> stageThresholds;

  final double farmGatePriceFcfaKg;
  final double inputCostFcfaHa;
  final double nationalYieldKgHa;

  /// Expected biomass (kg/ha) [day] days after sowing.
  double biomassAt(double day) {
    switch (model) {
      case GrowthModel.logistic:
        return maxYieldKgHa / (1 + math.exp(-rate * (day - inflection)));
      case GrowthModel.gompertz:
        return maxYieldKgHa * math.exp(-inflection * math.exp(-rate * day));
    }
  }

  /// Biomass curve sampled every [step] days from sowing to harvest.
  List<(double day, double biomass)> growthCurve({int step = 5}) => [
        for (var d = 0; d <= durationDays; d += step)
          (d.toDouble(), biomassAt(d.toDouble())),
      ];

  /// Gross margin (FCFA/ha) for a given yield.
  double grossMarginFcfaHa(double yieldKgHa) =>
      yieldKgHa * farmGatePriceFcfaKg - inputCostFcfaHa;
}
