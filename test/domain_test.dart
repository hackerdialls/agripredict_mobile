import 'package:agripredict_mobile/data/crop_catalog.dart';
import 'package:agripredict_mobile/domain/thermal_time.dart';
import 'package:agripredict_mobile/models/weather_forecast.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final maize = cropCatalog.firstWhere((c) => c.id == 'mais');
  final cassava = cropCatalog.firstWhere((c) => c.id == 'manioc');

  group('dailyGdd (Baskerville-Emin)', () {
    test('whole day above base: mean minus base', () {
      expect(dailyGdd(tMin: 22, tMax: 32, tBase: 10, tCeiling: 40), 17);
    });

    test('whole day below base: zero', () {
      expect(dailyGdd(tMin: 2, tMax: 8, tBase: 10, tCeiling: 40), 0);
    });

    test('temperatures are capped at the ceiling', () {
      expect(dailyGdd(tMin: 30, tMax: 50, tBase: 10, tCeiling: 40), 25);
    });

    test('day crossing the base uses the triangle method', () {
      final g = dailyGdd(tMin: 6, tMax: 20, tBase: 10, tCeiling: 40);
      expect(g, greaterThan(0));
      expect(g, lessThan((6 + 20) / 2));
    });
  });

  group('growth models', () {
    test('logistic curve reaches half its asymptote at t0', () {
      expect(maize.biomassAt(55), closeTo(4500 / 2, 1e-9));
    });

    test('logistic curve is increasing and bounded', () {
      final curve = maize.growthCurve();
      for (var i = 1; i < curve.length; i++) {
        expect(curve[i].$2, greaterThan(curve[i - 1].$2));
      }
      expect(curve.last.$2, lessThan(maize.maxYieldKgHa));
    });

    test('Gompertz curve starts at a*exp(-b)', () {
      expect(cassava.biomassAt(0), closeTo(25000 * 0.049787, 1));
    });

    test('gross margin = yield x price - inputs', () {
      expect(maize.grossMarginFcfaHa(2500), 2500 * 120 - 180000);
    });
  });

  group('thermal time over a forecast', () {
    final forecast = WeatherForecast(
      isLive: true,
      days: [
        for (var i = 0; i < 10; i++)
          DailyWeather(date: DateTime(2026, 1, 1 + i), tMax: 32, tMin: 22, precipitationMm: 0),
      ],
    );

    test('cumulative GDD adds daily values', () {
      final r = thermalTime(maize, forecast);
      expect(r.totalGdd, closeTo(170, 1e-9));
      expect(r.cumulativeGdd.length, 10);
    });

    test('stage and days to maturity', () {
      final r = thermalTime(maize, forecast);
      expect(stageFor(maize, r.totalGdd), 'Germination');
      expect(stageFor(maize, 800), 'Floraison');
      expect(daysToMaturity(maize, r), (2700 / 17).ceil());
    });
  });
}
