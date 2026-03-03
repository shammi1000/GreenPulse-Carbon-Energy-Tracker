import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../state/log_store.dart';
import '../../widgets/metric_card.dart';
import '../../widgets/section_title.dart';
import '../goals/goals_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LogStore>();
    if (!store.ready) {
      return const Center(child: CircularProgressIndicator());
    }

    final carbon = store.totalCarbonKg;
    final energy = store.totalEnergyKwh;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        _HeroPanel(carbonKg: carbon, energyKwh: energy),
        const SizedBox(height: 12),
        MetricCard(
          title: 'Total carbon footprint',
          value: Formatters.kgCo2(carbon),
          subtitle: 'Across all logged activities',
          icon: Icons.co2,
        ),
        const SizedBox(height: 10),
        MetricCard(
          title: 'Energy tracked',
          value: Formatters.kwh(energy),
          subtitle: 'Electricity + Gas + Devices',
          icon: Icons.bolt,
        ),
        const SizedBox(height: 18),
        SectionTitle(
          title: 'This week’s focus',
          actionLabel: 'Goals',
          onAction: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const GoalsScreen()),
            );
          },
        ),
        const SizedBox(height: 10),
        const _FocusCards(),
        const SizedBox(height: 18),
        const SectionTitle(title: 'Micro-actions (5 min) مهم'),
        const SizedBox(height: 10),
        _TipCard(
          title: 'Enable power saving',
          body: 'Reduce laptop/desktop idle draw. Great for dev teams running long builds.',
          icon: Icons.battery_saver,
        ),
        const SizedBox(height: 10),
        _TipCard(
          title: 'Right-size cloud',
          body: 'Turn off non-prod instances overnight. Automate with schedules.',
          icon: Icons.cloud_done,
        ),
      ],
    );
  }
}

class _HeroPanel extends StatelessWidget {
  final double carbonKg;
  final double energyKwh;

  const _HeroPanel({required this.carbonKg, required this.energyKwh});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = (carbonKg / 60).clamp(0.0, 1.0); // demo goal: 60kg

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: [scheme.primaryContainer, scheme.secondaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your pulse today',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  Formatters.kgCo2(carbonKg),
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  '${Formatters.kwh(energyKwh)} tracked',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.auto_graph),
                  label: const Text('See insights'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: 74,
            height: 74,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 10,
                  backgroundColor: scheme.surface.withOpacity(0.25),
                ),
                Center(
                  child: Text(
                    '${(progress * 100).round()}%',
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _FocusCards extends StatelessWidget {
  const _FocusCards();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: _MiniCard(
            title: 'Device standby',
            value: '-1.8 kg',
            icon: Icons.power_off,
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _MiniCard(
            title: 'Transport',
            value: '-2.4 kg',
            icon: Icons.directions_car,
          ),
        ),
      ],
    );
  }
}

class _MiniCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _MiniCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(height: 10),
            Text(title, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final String title;
  final String body;
  final IconData icon;

  const _TipCard({required this.title, required this.body, required this.icon});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: scheme.onSecondaryContainer),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(body,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
      