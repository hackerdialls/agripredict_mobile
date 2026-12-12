import 'package:flutter/material.dart';

import '../data/crop_catalog.dart';
import '../models/crop.dart';
import 'widgets/line_chart.dart';
import 'widgets/stat_tile.dart';

/// Growth curve, phenological stages and economics of one crop.
class CropDetailScreen extends StatelessWidget {
  const CropDetailScreen({super.key, required this.crop});

  final Crop crop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final target = crop.biomassAt(crop.durationDays.toDouble());
    final margin = crop.grossMarginFcfaHa(target);
    final gain = (target / crop.nationalYieldKgHa - 1) * 100;
    final modelName = crop.model == GrowthModel.logistic ? 'logistique' : 'Gompertz';

    return Scaffold(
      appBar: AppBar(title: Text('${crop.emoji}  ${crop.name}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(crop.description, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              StatTile(label: 'Rendement cible', value: '${target.toStringAsFixed(0)} kg/ha'),
              StatTile(label: 'Moyenne nationale', value: '${crop.nationalYieldKgHa.toInt()} kg/ha'),
              StatTile(label: 'Écart', value: '+${gain.toStringAsFixed(0)} %'),
              StatTile(label: 'Marge brute', value: '${_fcfa(margin)} FCFA/ha'),
            ],
          ),
          const SizedBox(height: 24),
          Text('Courbe de croissance (modèle $modelName)', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
              child: LineChart(
                points: crop.growthCurve(),
                color: Color(crop.colorHex),
                xLabel: 'jours',
                yLabel: 'Biomasse (kg/ha)',
                height: 220,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Stades phénologiques (degrés-jours cumulés)', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (var i = 0; i < stageNames.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: Color(crop.colorHex).withValues(alpha: 0.2),
                child: Text('${i + 1}'),
              ),
              title: Text(stageNames[i]),
              trailing: Text('${crop.stageThresholds[i].toInt()} °C·j'),
            ),
        ],
      ),
    );
  }
}

String _fcfa(double v) {
  final s = v.round().abs().toString();
  final buf = StringBuffer(v < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
    buf.write(s[i]);
  }
  return buf.toString();
}
