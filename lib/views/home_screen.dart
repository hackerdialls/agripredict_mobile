import 'package:flutter/material.dart';

import 'crops_screen.dart';
import 'forecast_screen.dart';

/// Root screen with bottom navigation between the crop catalogue and the
/// weather-driven forecast.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const _pages = [CropsScreen(), ForecastScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _index, children: _pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grass), label: 'Cultures'),
          NavigationDestination(icon: Icon(Icons.wb_sunny_outlined), label: 'Prévisions'),
        ],
      ),
    );
  }
}
