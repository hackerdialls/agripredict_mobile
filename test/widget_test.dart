import 'dart:convert';

import 'package:agripredict_mobile/data/weather_repository.dart';
import 'package:agripredict_mobile/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

WeatherRepository _fakeRepository() => WeatherRepository(
      client: MockClient((_) async => http.Response(
            jsonEncode({
              'daily': {
                'time': ['2026-12-12', '2026-12-13'],
                'temperature_2m_max': [32, 32],
                'temperature_2m_min': [22, 22],
                'precipitation_sum': [0, 8],
              },
            }),
            200,
          )),
    );

void main() {
  testWidgets('shows the six crops and opens a crop detail', (tester) async {
    await tester.pumpWidget(AgriPredictApp(repository: _fakeRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Maïs'), findsOneWidget);
    expect(find.text('Cacao'), findsOneWidget);

    await tester.tap(find.byKey(const Key('crop-mais')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Courbe de croissance'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Floraison'), 200);
    expect(find.text('Floraison'), findsOneWidget);
  });

  testWidgets('forecast tab shows growing degree days from the API', (tester) async {
    await tester.pumpWidget(AgriPredictApp(repository: _fakeRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Prévisions'));
    await tester.pumpAndSettle();

    // Maize: 2 days x (27 - 10) = 34 GDD, 8 mm of rain.
    expect(find.text('34 °C·j'), findsOneWidget);
    expect(find.text('8 mm'), findsOneWidget);
  });
}
