import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/activity_log.dart';
import '../../state/log_store.dart';
import '../../widgets/section_title.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LogStore>();
    final breakdown = store.carbonByCategory;
    final total = store.totalCarbonKg;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Footprint breakdown',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                SizedBox(
                  height: 140,
                  child: _BarChart(values: breakdown, total: total),
                ),
                const SizedBox(height: 12),
                Text(
                  'Tip: Focus on the tallest bar first. The fastest wins are usually transport and idle compute.',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                )
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const SectionTitle(title: 'Category insights'),
        const SizedBox(height: 10),
        ...ActivityCategory.values.map((c) {
          final value = breakdown[c] ?? 0;
          final pct = total <= 0 ? 0 : (value / total);
          return _InsightTile(category: c, value: value, pct: pct);
        }),
        const SizedBox(height: 18),
        const SectionTitle(title: 'Green software checks'),
        const SizedBox(height: 10),
        const _Checklist(),
      ],
    );
  }
}

class _InsightTile extends StatelessWidget {
  final ActivityCategory category;
  final double value;
  final double pct;

  const _InsightTile({required this.category, required this.value, required this.pct});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            _CatBadge(category: category),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_label(category),
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: pct.clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: scheme.surfaceContainerHighest.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(Formatters.kgCo2(value),
                    style: const TextStyle(fontWeight: FontWeight.w900)),
                Text('${(pct * 100).round()}%',
                    style: TextStyle(color: scheme.onSurfaceVariant)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _label(ActivityCategory c) {
    switch (c) {
      case ActivityCategory.electricity:
        return 'Electricity';
      case ActivityCategory.gas:
        return 'Gas / Heating';
      case ActivityCategory.transport:
        return 'Transport';
      case ActivityCategory.cloud:
        return 'Cloud / Compute';
      case ActivityCategory.device:
        return 'Devices';
    }
  }
}

class _CatBadge extends StatelessWidget {
  final ActivityCategory category;

  const _CatBadge({required this.category});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, color) = switch (category) {
      ActivityCategory.electricity => (Icons.bolt, scheme.primaryContainer),
      ActivityCategory.gas => (Icons.local_fire_department, scheme.tertiaryContainer),
      ActivityCategory.transport => (Icons.directions_car, scheme.secondaryContainer),
      ActivityCategory.cloud => (Icons.cloud, scheme.primaryContainer),
      ActivityCategory.device => (Icons.devices, scheme.secondaryContainer),
    };

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: scheme.onSecondaryContainer),
    );
  }
}

class _BarChart extends StatelessWidget {
  final Map<ActivityCategory, double> values;
  final double total;

  const _BarChart({required this.values, required this.total});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxV = values.values.isEmpty ? 1.0 : max(1.0, values.values.reduce(max));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: ActivityCategory.values.map((c) {
        final v = values[c] ?? 0;
        final h = (v / maxV).clamp(0.0, 1.0);
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(Formatters.compact(v), style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(height: 6),
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: FractionallySizedBox(
                      heightFactor: h,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [scheme.primary, scheme.tertiary],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(_short(c), style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  String _short(ActivityCategory c) {
    return switch (c) {
      ActivityCategory.electricity => 'Elec',
      ActivityCategory.gas => 'Gas',
      ActivityCategory.transport => 'Move',
      ActivityCategory.cloud => 'Cloud',
      ActivityCategory.device => 'Dev',
    };
  }
}

class _Checklist extends StatefulWidget {
  const _Checklist();

  @override
  State<_Checklist> createState() => _ChecklistState();
}

class _ChecklistState extends State<_Checklist> {
  final items = <String, bool>{
    'Enable CI caching + skip unchanged jobs': true,
    'Schedule non-prod cloud off-hours': false,
    'Reduce app bundle size (fewer bytes, fewer watts)': false,
    'Measure energy on representative devices': false,
  };

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: items.entries.map((e) {
            return CheckboxListTile(
              value: e.value,
              onChanged: (v) => setState(() => items[e.key] = v ?? false),
              title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w700)),
            );
          }).toList(),
        ),
      ),
    );
  }
}
