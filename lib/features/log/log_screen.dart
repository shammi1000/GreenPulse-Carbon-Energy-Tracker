import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/activity_log.dart';
import '../../state/log_store.dart';

class LogScreen extends StatelessWidget {
  const LogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LogStore>();
    final logs = store.logs;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.history),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Activity log',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                Text('${logs.length} entries'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (logs.isEmpty)
          const _EmptyState()
        else
          ...logs.map((e) => _LogTile(entry: e)).toList(),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Icon(Icons.spa, size: 44, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 10),
            Text('No entries yet',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text(
              'Tap “Add” to log electricity, transport, cloud compute, and more.',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogTile extends StatelessWidget {
  final ActivityLog entry;

  const _LogTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final store = context.read<LogStore>();
    final scheme = Theme.of(context).colorScheme;

    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(Icons.delete, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) => store.remove(entry.id),
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          leading: _CategoryIcon(category: entry.category),
          title: Text(
            Formatters.kgCo2(entry.carbonKg),
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          subtitle: Text(
            '${Formatters.date(entry.timestamp)} • ${entry.note.isEmpty ? entry.category.name : entry.note}',
          ),
          trailing: Text(
            _unitLabel(entry),
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
      ),
    );
  }

  String _unitLabel(ActivityLog e) {
    switch (e.category) {
      case ActivityCategory.transport:
        return '${e.amount.toStringAsFixed(1)} km';
      case ActivityCategory.cloud:
        return '${e.amount.toStringAsFixed(1)} h';
      case ActivityCategory.electricity:
      case ActivityCategory.gas:
      case ActivityCategory.device:
        return '${e.amount.toStringAsFixed(1)} kWh';
    }
  }
}

class _CategoryIcon extends StatelessWidget {
  final ActivityCategory category;

  const _CategoryIcon({required this.category});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final icon = switch (category) {
      ActivityCategory.electricity => Icons.bolt,
      ActivityCategory.gas => Icons.local_fire_department,
      ActivityCategory.transport => Icons.directions_car,
      ActivityCategory.cloud => Icons.cloud,
      ActivityCategory.device => Icons.devices,
    };

    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: scheme.onPrimaryContainer),
    );
  }
}
