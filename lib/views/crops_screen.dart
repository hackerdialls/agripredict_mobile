import 'package:flutter/material.dart';

import '../data/crop_catalog.dart';
import '../models/crop.dart';
import 'crop_detail_screen.dart';

/// Grid of the six crops modelled by AgriPredict.
class CropsScreen extends StatelessWidget {
  const CropsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AgriPredict', style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                const SizedBox(height: 4),
                Text('Croissance et rendement des cultures de Côte d\'Ivoire',
                    style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.8,
            ),
            itemCount: cropCatalog.length,
            itemBuilder: (context, i) => _CropCard(crop: cropCatalog[i]),
          ),
        ),
      ],
    );
  }
}

class _CropCard extends StatelessWidget {
  const _CropCard({required this.crop});

  final Crop crop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = Color(crop.colorHex);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('crop-${crop.id}'),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => CropDetailScreen(crop: crop)),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [color.withValues(alpha: 0.25), Colors.transparent],
            ),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(crop.emoji, style: const TextStyle(fontSize: 36)),
              const Spacer(),
              Text(crop.name, style: theme.textTheme.titleLarge),
              Text('${crop.durationDays} jours · ${crop.gddRequired.toInt()} °C·j',
                  style: theme.textTheme.bodySmall),
              const SizedBox(height: 4),
              Text('Cible ${_kg(crop.biomassAt(crop.durationDays.toDouble()))}',
                  style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
            ],
          ),
        ),
      ),
    );
  }
}

String _kg(double v) => v >= 1000
    ? '${(v / 1000).toStringAsFixed(1)} t/ha'
    : '${v.toStringAsFixed(0)} kg/ha';
