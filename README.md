# AgriPredict Mobile 🌱

![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart&logoColor=white)
![Architecture](https://img.shields.io/badge/Architecture-MVVM-2E7D32)
![Tests](https://img.shields.io/badge/Tests-15%20passed-2ECC71)

**AgriPredict Mobile** is a Flutter companion app for [AgriPredict](https://github.com/hackerdialls/AgriPredict), my crop-yield prediction project for Côte d'Ivoire.
It shows the growth curve of six strategic crops and turns a live 14-day weather forecast into **growing degree days**, the heat a crop accumulates and the main driver of its development.

*Application compagnon Flutter du projet AgriPredict : courbes de croissance de 6 cultures ivoiriennes et prévisions météo transformées en degrés-jours de croissance.*

<p align="center">
  <img src="screenshots/crops.jpg" width="250" alt="Crop catalogue">
  <img src="screenshots/crop_detail.jpg" width="250" alt="Maize growth curve">
  <img src="screenshots/forecast.jpg" width="250" alt="14-day forecast and degree days">
</p>

## Features

- **Crop catalogue:** maize, rice, cassava, yam, cocoa and coffee, with target yield, national average and gross margin in FCFA/ha.
- **Growth curves:** logistic and Gompertz models, drawn with a custom `CustomPainter` (no chart library).
- **Phenological stages:** germination to maturity, expressed in cumulative degree days.
- **14-day forecast for 8 regions** (Abidjan, Yamoussoukro, Bouaké, Korhogo, Man, San Pedro, Daloa, Gagnoa) from the free [Open-Meteo](https://open-meteo.com) REST API.
- **Growing degree days:** single-triangle (Baskerville-Emin) method ported from the Python AgriPredict core, with stage reached and estimated days to maturity.
- **Offline fallback:** a seasonal simulated forecast is shown, and clearly flagged, when the API cannot be reached.

## Architecture (MVVM)

```
lib/
├── models/        Crop, Region, WeatherForecast (pure Dart)
├── data/          crop catalogue + WeatherRepository (Open-Meteo REST client)
├── domain/        thermal_time.dart: degree days, stages, days to maturity
├── viewmodels/    ForecastViewModel (ChangeNotifier, exposed with Provider)
└── views/         screens + reusable widgets (LineChart, StatTile)
```

- **State management:** `provider` + `ChangeNotifier`.
- **Networking:** `http`, with an injectable client so the repository can be tested with `MockClient`.
- **Dependencies:** only `http` and `provider`.

## Tests

```bash
flutter test      # 15 tests
flutter analyze   # no issues
```

- **Unit tests:** degree-day formula (above, below and crossing the base temperature, ceiling), logistic and Gompertz models, gross margin, stages and days to maturity.
- **Repository tests:** request building, parsing a live Open-Meteo response, fallback on HTTP error.
- **Widget tests:** crop grid → detail screen; forecast tab showing degree days computed from a mocked API response.

## Run it

```bash
flutter pub get
flutter run            # Android, iOS, Windows or Chrome
```

## Data sources

- Crop parameters: AgriPredict project (`data/cultures/*.json`).
- Weather: Open-Meteo forecast API (no API key needed).

## Author

**Daouda DIALLO**, Master's student in Computer Engineering, Université Nangui Abrogoua, Abidjan, Côte d'Ivoire.
