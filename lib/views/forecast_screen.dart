import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/crop_catalog.dart';
import '../domain/thermal_time.dart';
import '../viewmodels/forecast_view_model.dart';
import 'widgets/line_chart.dart';
import 'widgets/stat_tile.dart';

/// 14-day weather forecast for a region and the heat (growing degree days)
/// it brings to the selected crop.
class ForecastScreen extends StatelessWidget {
  const ForecastScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ForecastViewModel>();
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: vm.load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Prévisions sur 14 jours', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const Key('region-dropdown'),
            initialValue: vm.region.name,
            decoration: const InputDecoration(
              labelText: 'Région',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.place_outlined),
            ),
            items: [
              for (final r in regions) DropdownMenuItem(value: r.name, child: Text(r.name)),
            ],
            onChanged: (name) =>
                vm.selectRegion(regions.firstWhere((r) => r.name == name)),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final c in cropCatalog)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c.name),
                      avatar: Text(c.emoji),
                      showCheckmark: false,
                      selected: c.id == vm.crop.id,
                      onSelected: (_) => vm.selectCrop(c),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ..._content(context, vm),
        ],
      ),
    );
  }

  List<Widget> _content(BuildContext context, ForecastViewModel vm) {
    final theme = Theme.of(context);
    switch (vm.state) {
      case LoadState.idle:
      case LoadState.loading:
        return const [Center(child: Padding(
          padding: EdgeInsets.all(48), child: CircularProgressIndicator()))];
      case LoadState.error:
        return [
          Text(vm.error ?? 'Erreur', style: TextStyle(color: theme.colorScheme.error)),
          TextButton(onPressed: vm.load, child: const Text('Réessayer')),
        ];
      case LoadState.ready:
        break;
    }

    final forecast = vm.forecast!;
    final thermal = vm.thermal!;
    final days = vm.daysToMaturity;
    final stage = stageFor(vm.crop, thermal.totalGdd);

    return [
      if (!forecast.isLive)
        Card(
          color: theme.colorScheme.tertiaryContainer,
          child: ListTile(
            leading: const Icon(Icons.cloud_off),
            title: const Text('Hors ligne : prévisions saisonnières simulées'),
            trailing: TextButton(onPressed: vm.load, child: const Text('Réessayer')),
          ),
        ),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          StatTile(label: 'Degrés-jours (14 j)', value: '${thermal.totalGdd.toStringAsFixed(0)} °C·j'),
          StatTile(label: 'Pluie cumulée', value: '${forecast.totalPrecipitationMm.toStringAsFixed(0)} mm'),
          StatTile(label: 'Stade d\'un semis du jour', value: stage),
          StatTile(
            label: 'Maturité estimée',
            value: days == null ? '—' : '$days jours',
          ),
        ],
      ),
      const SizedBox(height: 20),
      Text('Cumul des degrés-jours — ${vm.crop.name}', style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
          child: LineChart(
            points: [
              for (var i = 0; i < thermal.cumulativeGdd.length; i++)
                ((i + 1).toDouble(), thermal.cumulativeGdd[i]),
            ],
            color: Color(vm.crop.colorHex),
            xLabel: 'jours',
            yLabel: '°C·j cumulés',
          ),
        ),
      ),
      const SizedBox(height: 20),
      Text('Détail journalier', style: theme.textTheme.titleMedium),
      for (var i = 0; i < forecast.days.length; i++)
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            forecast.days[i].precipitationMm >= 5 ? Icons.water_drop : Icons.wb_sunny,
            color: forecast.days[i].precipitationMm >= 5 ? Colors.blue : Colors.orange,
          ),
          title: Text(_date(forecast.days[i].date)),
          subtitle: Text(
              '${forecast.days[i].tMin.toStringAsFixed(0)}–${forecast.days[i].tMax.toStringAsFixed(0)} °C · '
              '${forecast.days[i].precipitationMm.toStringAsFixed(1)} mm'),
          trailing: Text('+${thermal.dailyGdd[i].toStringAsFixed(1)} °C·j'),
        ),
      const SizedBox(height: 8),
      Text('Source : Open-Meteo (open-meteo.com)', style: theme.textTheme.bodySmall),
    ];
  }
}

const _weekdays = ['lun.', 'mar.', 'mer.', 'jeu.', 'ven.', 'sam.', 'dim.'];

String _date(DateTime d) =>
    '${_weekdays[d.weekday - 1]} ${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
