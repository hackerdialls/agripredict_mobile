import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/weather_repository.dart';
import 'viewmodels/forecast_view_model.dart';
import 'views/home_screen.dart';

void main() {
  runApp(AgriPredictApp(repository: WeatherRepository()));
}

class AgriPredictApp extends StatelessWidget {
  const AgriPredictApp({super.key, required this.repository});

  final WeatherRepository repository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ForecastViewModel(repository)..load(),
      child: MaterialApp(
        title: 'AgriPredict Mobile',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
