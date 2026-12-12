import 'package:flutter/foundation.dart';

import '../data/crop_catalog.dart';
import '../data/weather_repository.dart';
import '../domain/thermal_time.dart' as tt;
import '../models/crop.dart';
import '../models/region.dart';
import '../models/weather_forecast.dart';

enum LoadState { idle, loading, ready, error }

/// MVVM view model: holds the selected crop and region, loads the forecast
/// and exposes the derived agronomic indicators to the views.
class ForecastViewModel extends ChangeNotifier {
  ForecastViewModel(this._repository, {Crop? crop, Region? region})
      : _crop = crop ?? cropCatalog.first,
        _region = region ?? regions.first;

  final WeatherRepository _repository;

  Crop _crop;
  Region _region;
  LoadState _state = LoadState.idle;
  WeatherForecast? _forecast;
  tt.ThermalTimeResult? _thermal;
  String? _error;

  Crop get crop => _crop;
  Region get region => _region;
  LoadState get state => _state;
  WeatherForecast? get forecast => _forecast;
  tt.ThermalTimeResult? get thermal => _thermal;
  String? get error => _error;

  /// Days needed to reach maturity at the current forecast's heat rate.
  int? get daysToMaturity =>
      _thermal == null ? null : tt.daysToMaturity(_crop, _thermal!);

  /// Expected yield at harvest according to the crop's growth model.
  double get expectedYieldKgHa => _crop.biomassAt(_crop.durationDays.toDouble());
  double get expectedMarginFcfaHa => _crop.grossMarginFcfaHa(expectedYieldKgHa);
  double get gainVsNationalPct =>
      (expectedYieldKgHa / _crop.nationalYieldKgHa - 1) * 100;

  void selectCrop(Crop crop) {
    if (crop.id == _crop.id) return;
    _crop = crop;
    if (_forecast != null) _thermal = tt.thermalTime(_crop, _forecast!);
    notifyListeners();
  }

  Future<void> selectRegion(Region region) async {
    if (region.name == _region.name && _forecast != null) return;
    _region = region;
    await load();
  }

  Future<void> load() async {
    _state = LoadState.loading;
    _error = null;
    notifyListeners();
    try {
      _forecast = await _repository.forecast(_region);
      _thermal = tt.thermalTime(_crop, _forecast!);
      _state = LoadState.ready;
    } catch (e) {
      _error = 'Impossible de charger la météo : $e';
      _state = LoadState.error;
    }
    notifyListeners();
  }
}
