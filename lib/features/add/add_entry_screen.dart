import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/activity_log.dart';
import '../../state/log_store.dart';

class AddEntryScreen extends StatefulWidget {
  const AddEntryScreen({super.key});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final _formKey = GlobalKey<FormState>();

  ActivityCategory category = ActivityCategory.electricity;
  final amountCtrl = TextEditingController(text: '5');
  final noteCtrl = TextEditingController();

  @override
  void dispose() {
    amountCtrl.dispose();
    noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unitLabel = _unitFor(category);
    final scheme = Theme.of(context).colorScheme;

    final amount = double.tryParse(amountCtrl.text) ?? 0;
    final estimated = _estimateCarbon(category, amount);

    return Scaffold(
      appBar: AppBar(title: const Text('Add entry')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                colors: [scheme.primaryContainer, scheme.tertiaryContainer],
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.eco),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Instant estimate: ${Formatters.kgCo2(estimated)}',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Form(
            key: _formKey,
            child: Column(
              children: [
                DropdownButtonFormField<ActivityCategory>(
                  value: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: ActivityCategory.values
                      .map(
                        (e) => DropdownMenuItem(
                          value: e,
                          child: Text(_labelFor(e)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => category = v);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Amount',
                    helperText: 'Unit: $unitLabel',
                    suffixText: unitLabel,
                  ),
                  validator: (v) {
                    final n = double.tryParse(v ?? '');
                    if (n == null || n <= 0) return 'Enter a value > 0';
                    return null;
                  },
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                    hintText: 'e.g., “Laundry”, “Train commute”, “Build pipeline”',
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Emission factors (demo)',
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 8),
                _FactorLine(
                  label: 'Electricity',
                  value: '${AppConstants.electricityKgCo2PerKwh} kgCO₂e / kWh',
                ),
                _FactorLine(
                  label: 'Gas',
                  value: '${AppConstants.gasKgCo2PerKwh} kgCO₂e / kWh',
                ),
                _FactorLine(
                  label: 'Transport',
                  value: '${AppConstants.transportKgCo2PerKm} kgCO₂e / km',
                ),
                _FactorLine(
                  label: 'Cloud compute',
                  value:
                      '${AppConstants.cloudKgCo2PerComputeHour} kgCO₂e / compute-hour',
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () async {
                    if (!(_formKey.currentState?.validate() ?? false)) return;

                    final store = context.read<LogStore>();
                    final now = DateTime.now();
                    final amount = double.parse(amountCtrl.text);
                    final carbon = _estimateCarbon(category, amount);

                    await store.add(
                      ActivityLog(
                        id: _idFrom(now),
                        timestamp: now,
                        category: category,
                        amount: amount,
                        carbonKg: carbon,
                        note: noteCtrl.text.trim(),
                      ),
                    );

                    if (context.mounted) Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.save),
                  label: const Text('Save entry'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _unitFor(ActivityCategory c) {
    switch (c) {
      case ActivityCategory.transport:
        return 'km';
      case ActivityCategory.cloud:
        return 'hours';
      case ActivityCategory.electricity:
      case ActivityCategory.gas:
      case ActivityCategory.device:
        return 'kWh';
    }
  }

  String _labelFor(ActivityCategory c) {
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

  double _estimateCarbon(ActivityCategory c, double amount) {
    return switch (c) {
      ActivityCategory.electricity => amount * AppConstants.electricityKgCo2PerKwh,
      ActivityCategory.gas => amount * AppConstants.gasKgCo2PerKwh,
      ActivityCategory.transport => amount * AppConstants.transportKgCo2PerKm,
      ActivityCategory.cloud => amount * AppConstants.cloudKgCo2PerComputeHour,
      ActivityCategory.device => amount * (AppConstants.electricityKgCo2PerKwh * 0.85),
    };
  }

  String _idFrom(DateTime t) => t.microsecondsSinceEpoch.toString();
}

class _FactorLine extends StatelessWidget {
  final String label;
  final String value;

  const _FactorLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
