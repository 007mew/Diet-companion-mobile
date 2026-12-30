import 'package:flutter/material.dart';
import '../state/recomp_controller.dart';
import '../theme/balance_bite_theme.dart';

class SettingsTab extends StatefulWidget {
  final RecompController controller;

  const SettingsTab({super.key, required this.controller});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  late final TextEditingController _kcalCtrl;
  late final TextEditingController _proteinCtrl;
  late final TextEditingController _waterCtrl;
  late final TextEditingController _stepsCtrl;
  late final TextEditingController _currentWeightCtrl;
  late final TextEditingController _targetWeightCtrl;

  @override
  void initState() {
    super.initState();
    final p = widget.controller.data.profile;
    _kcalCtrl = TextEditingController(text: '${p.calorieTarget}');
    _proteinCtrl = TextEditingController(text: '${p.proteinTargetG}');
    _waterCtrl = TextEditingController(text: '${p.dailyWaterTargetMl}');
    _stepsCtrl = TextEditingController(text: '${p.dailyStepsTarget}');
    _currentWeightCtrl = TextEditingController(
      text: widget.controller.data.latestWeightKg.toStringAsFixed(1),
    );
    _targetWeightCtrl = TextEditingController(
      text: p.targetWeightKg.toStringAsFixed(1),
    );
  }

  @override
  void dispose() {
    _kcalCtrl.dispose();
    _proteinCtrl.dispose();
    _waterCtrl.dispose();
    _stepsCtrl.dispose();
    _currentWeightCtrl.dispose();
    _targetWeightCtrl.dispose();
    super.dispose();
  }

  void _saveTargets() {
    final p = widget.controller.data.profile;
    final currentWeight = double.tryParse(_currentWeightCtrl.text.trim());
    final updated = p.copyWith(
      calorieTarget: int.tryParse(_kcalCtrl.text.trim()) ?? p.calorieTarget,
      proteinTargetG: int.tryParse(_proteinCtrl.text.trim()) ?? p.proteinTargetG,
      dailyWaterTargetMl:
          int.tryParse(_waterCtrl.text.trim()) ?? p.dailyWaterTargetMl,
      dailyStepsTarget:
          int.tryParse(_stepsCtrl.text.trim()) ?? p.dailyStepsTarget,
      targetWeightKg:
          double.tryParse(_targetWeightCtrl.text.trim()) ?? p.targetWeightKg,
    );
    widget.controller.updateProfile(
      updated,
      currentWeightKg: currentWeight,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('BalanceBite targets updated')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.controller.data;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          elevation: 0,
          color: BalanceBiteTheme.cardColor(context),
          shape: BalanceBiteTheme.cardShape(context),
          child: SwitchListTile(
            title: const Text('Dark Mode'),
            subtitle: const Text('Switch between Light and Dark theme'),
            value: data.darkMode,
            onChanged: (_) => widget.controller.toggleDarkMode(),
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
                Text('Daily Targets',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _kcalCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Calorie Target',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _proteinCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Protein Target (g)',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _waterCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Daily Water (ml)',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _stepsCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Daily Steps',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _currentWeightCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Current Weight (kg)',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _targetWeightCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Target Weight (kg)',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saveTargets,
                    child: const Text('Save Targets'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          color: BalanceBiteTheme.cardColor(context),
          shape: BalanceBiteTheme.cardShape(context),
          child: ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
            title: const Text('Reset Local Data'),
            subtitle: const Text(
                'Clears all locally stored check-ins, biometrics, and custom targets on this device.'),
            onTap: () async {
              await widget.controller.resetAllData();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Local data cleared')),
                );
              }
            },
          ),
        ),
      ],
    );
  }
}
