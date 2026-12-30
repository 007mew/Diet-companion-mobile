import 'package:flutter/material.dart';
import '../data/default_plan_data.dart';
import '../state/recomp_controller.dart';
import '../theme/balance_bite_theme.dart';

class SleepBiometricsTab extends StatefulWidget {
  final RecompController controller;

  const SleepBiometricsTab({super.key, required this.controller});

  @override
  State<SleepBiometricsTab> createState() => _SleepBiometricsTabState();
}

class _SleepBiometricsTabState extends State<SleepBiometricsTab> {
  final _weightCtrl = TextEditingController();
  final _waistCtrl = TextEditingController();
  final _uricCtrl = TextEditingController();
  final _stepsCtrl = TextEditingController();

  @override
  void dispose() {
    _weightCtrl.dispose();
    _waistCtrl.dispose();
    _uricCtrl.dispose();
    _stepsCtrl.dispose();
    super.dispose();
  }

  void _saveDailyLog() {
    final w = double.tryParse(_weightCtrl.text.trim());
    final waist = double.tryParse(_waistCtrl.text.trim());
    final ua = double.tryParse(_uricCtrl.text.trim());
    final steps = int.tryParse(_stepsCtrl.text.trim());

    if (w != null || waist != null || ua != null) {
      widget.controller.addBiometricEntry(
        weightKg: w,
        waistCm: waist,
        uricAcidMgDl: ua,
      );
    }
    if (steps != null) {
      widget.controller.setSteps(steps);
    }
    _weightCtrl.clear();
    _waistCtrl.clear();
    _uricCtrl.clear();
    _stepsCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Daily log saved for ${widget.controller.selectedDateKey}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final log = widget.controller.currentDayLog;
    final biometrics = widget.controller.data.biometrics;
    final cs = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          elevation: 0,
          color: BalanceBiteTheme.cardColor(context),
          shape: BalanceBiteTheme.cardShape(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Circadian & Sleep Check-In',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Morning Sunlight (5–15 min, 7:00 AM)'),
                  value: log.morningSunlightDone,
                  onChanged: (_) => widget.controller.toggleMorningSunlight(),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('2:00 PM Caffeine Cutoff Respected'),
                  value: log.caffeineCutoffDone,
                  onChanged: (_) => widget.controller.toggleCaffeineCutoff(),
                ),
                const SizedBox(height: 8),
                Text('Sleep Duration: ${log.sleepHours.toStringAsFixed(1)} hrs'),
                Slider(
                  value: log.sleepHours.clamp(4.0, 10.0),
                  min: 4.0,
                  max: 10.0,
                  divisions: 12,
                  label: '${log.sleepHours.toStringAsFixed(1)} h',
                  onChanged: (v) =>
                      widget.controller.updateSleepMetrics(sleepHours: v),
                ),
                Text('Morning Energy: ${log.morningEnergy}/10'),
                Slider(
                  value: log.morningEnergy.toDouble().clamp(1, 10),
                  min: 1,
                  max: 10,
                  divisions: 9,
                  label: '${log.morningEnergy}/10',
                  onChanged: (v) => widget.controller
                      .updateSleepMetrics(morningEnergy: v.round()),
                ),
                const Divider(height: 20),
                Text('60-Min Wind-Down (9:45–10:45 PM)',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                ...DefaultPlanData.windDownChecklist.map((step) {
                  final id = step['id']!;
                  final checked = log.windDownCheckedIds.contains(id);
                  return CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: checked,
                    onChanged: (_) => widget.controller.toggleWindDownStep(id),
                    title: Text('${step['time']} — ${step['title']}'),
                  );
                }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          color: BalanceBiteTheme.cardColor(context),
          shape: BalanceBiteTheme.cardShape(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.monitor_weight_outlined, color: cs.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Daily Weight & Biometrics Log',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Chip(
                      label: Text(widget.controller.selectedDateKey),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _weightCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Weight',
                          hintText: widget.controller.data.latestWeightKg
                              .toStringAsFixed(1),
                          helperText: 'kg',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _waistCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Waist',
                          helperText: 'cm',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _uricCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Uric Acid',
                          helperText: 'mg/dL',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _stepsCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Daily Steps',
                    hintText: '${log.steps}',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                Text('Joint Comfort',
                    style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: ['Calm', 'Mild', 'Flare'].map((level) {
                    return ChoiceChip(
                      label: Text(level),
                      selected: log.jointComfort == level,
                      onSelected: (_) =>
                          widget.controller.updateJointComfort(level),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saveDailyLog,
                    child: const Text('Save Daily Log'),
                  ),
                ),
                if (biometrics.isNotEmpty) ...[
                  const Divider(height: 24),
                  Text('Recent Daily Entries',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 6),
                  ...biometrics.reversed.take(5).map((b) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(b.date),
                        subtitle: Text(
                          [
                            if (b.weightKg != null)
                              '${b.weightKg!.toStringAsFixed(1)} kg',
                            if (b.waistCm != null)
                              '${b.waistCm!.toStringAsFixed(1)} cm',
                            if (b.uricAcidMgDl != null)
                              '${b.uricAcidMgDl!.toStringAsFixed(1)} mg/dL',
                          ].join(' • '),
                        ),
                      )),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
