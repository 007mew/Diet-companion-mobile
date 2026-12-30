import 'package:flutter/material.dart';
import '../state/recomp_controller.dart';
import '../theme/balance_bite_theme.dart';
import '../widgets/cinematic_motion.dart';
import 'splash_screen.dart';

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
  late bool _autoCalc;
  String _livePreviewText = '';
  int _bmrKcal = 0;
  int _tdeeKcal = 0;
  int _deficitKcal = 0;

  @override
  void initState() {
    super.initState();
    _syncControllersFromState(applyPreviewOnly: true);
  }

  void _syncControllersFromState({bool applyPreviewOnly = false}) {
    final p = widget.controller.data.profile;
    _autoCalc = p.autoCalculateTargets;
    if (!applyPreviewOnly) {
      _kcalCtrl.text = '${p.calorieTarget}';
      _proteinCtrl.text = '${p.proteinTargetG}';
      _waterCtrl.text = '${p.dailyWaterTargetMl}';
      _stepsCtrl.text = '${p.dailyStepsTarget}';
      _currentWeightCtrl.text =
          widget.controller.data.latestWeightKg.toStringAsFixed(1);
      _targetWeightCtrl.text = p.targetWeightKg.toStringAsFixed(1);
    } else {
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
    _refreshPreview(applyToFields: false, notify: !applyPreviewOnly);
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

  void _refreshPreview({required bool applyToFields, bool notify = true}) {
    final p = widget.controller.data.profile;
    final cw = double.tryParse(_currentWeightCtrl.text.trim()) ??
        widget.controller.data.latestWeightKg;
    final tw = double.tryParse(_targetWeightCtrl.text.trim()) ?? p.targetWeightKg;
    if (cw <= 20 || tw <= 20) return;

    final rec = p.recommendedTargets(
      currentWeightKg: cw,
      targetWeightKg: tw,
    );
    if (applyToFields) {
      _kcalCtrl.text = '${rec.calorieTarget}';
      _proteinCtrl.text = '${rec.proteinTargetG}';
      _waterCtrl.text = '${rec.dailyWaterTargetMl}';
      _stepsCtrl.text = '${rec.dailyStepsTarget}';
    }
    final mode = rec.deficitKcal > 0
        ? '${rec.deficitKcal} kcal deficit'
        : (rec.deficitKcal < 0
            ? '+${rec.deficitKcal.abs()} kcal surplus'
            : 'maintenance');
    final preview = 'BMR ${rec.bmrKcal} • TDEE ${rec.tdeeKcal} kcal • $mode';
    if (notify) {
      setState(() {
        _bmrKcal = rec.bmrKcal;
        _tdeeKcal = rec.tdeeKcal;
        _deficitKcal = rec.deficitKcal;
        _livePreviewText = preview;
      });
    } else {
      _bmrKcal = rec.bmrKcal;
      _tdeeKcal = rec.tdeeKcal;
      _deficitKcal = rec.deficitKcal;
      _livePreviewText = preview;
    }
  }

  void _saveTargets() {
    final p = widget.controller.data.profile;
    final currentWeight = double.tryParse(_currentWeightCtrl.text.trim());
    final targetWeight =
        double.tryParse(_targetWeightCtrl.text.trim()) ?? p.targetWeightKg;

    final updated = p.copyWith(
      calorieTarget: int.tryParse(_kcalCtrl.text.trim()) ?? p.calorieTarget,
      proteinTargetG: int.tryParse(_proteinCtrl.text.trim()) ?? p.proteinTargetG,
      dailyWaterTargetMl:
          int.tryParse(_waterCtrl.text.trim()) ?? p.dailyWaterTargetMl,
      dailyStepsTarget:
          int.tryParse(_stepsCtrl.text.trim()) ?? p.dailyStepsTarget,
      targetWeightKg: targetWeight,
      autoCalculateTargets: _autoCalc,
    );

    widget.controller.updateProfile(
      updated,
      currentWeightKg: currentWeight,
    );
    _refreshPreview(applyToFields: _autoCalc);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('BalanceBite targets updated')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.controller.data;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final calColor = BalanceBiteTheme.caloriesColor(isDark);
    final protColor = BalanceBiteTheme.proteinColor(isDark);
    final hydroColor = BalanceBiteTheme.hydrationColor(isDark);
    final moveColor = BalanceBiteTheme.movementColor(isDark);
    final sleepColor = BalanceBiteTheme.sleepColor(isDark);
    final wtColor = BalanceBiteTheme.weightColor(isDark);

    final cw = double.tryParse(_currentWeightCtrl.text.trim()) ??
        data.latestWeightKg;
    final tw = double.tryParse(_targetWeightCtrl.text.trim()) ??
        data.profile.targetWeightKg;
    final deltaKg = (cw - tw);
    final activePreset = BalanceBiteTheme.accentPresets[
        data.accentColorIndex.clamp(0, BalanceBiteTheme.accentPresets.length - 1)];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Hero Profile & Personalization Banner
        StaggeredEntrance(
          index: 0,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [
                        cs.primary.withValues(alpha: 0.24),
                        calColor.withValues(alpha: 0.14),
                      ]
                    : [
                        cs.primary.withValues(alpha: 0.13),
                        calColor.withValues(alpha: 0.09),
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: cs.primary.withValues(alpha: 0.35),
                width: 1.2,
              ),
            ),
            child: Row(
              children: [
                const BalanceBiteLogoMark(size: 56),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: cs.primary.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Theme: ${activePreset.name}',
                              style: TextStyle(
                                color: cs.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: wtColor.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              deltaKg.abs() < 0.1
                                  ? 'At Goal'
                                  : '${deltaKg.abs().toStringAsFixed(1)} kg ${deltaKg > 0 ? "to lose" : "to gain"}',
                              style: TextStyle(
                                color: wtColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Personalize & Goals',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _StatTag(
                            icon: Icons.bolt_rounded,
                            label: 'BMR $_bmrKcal',
                            color: sleepColor,
                          ),
                          _StatTag(
                            icon: Icons.local_fire_department_rounded,
                            label: 'TDEE $_tdeeKcal',
                            color: calColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Appearance & Signature Accent Card
        StaggeredEntrance(
          index: 1,
          child: Card(
            elevation: 0,
            color: BalanceBiteTheme.cardColor(context),
            shape: BalanceBiteTheme.cardShape(context, accent: cs.primary),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [cs.primary, sleepColor],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.palette_rounded,
                            color: Colors.white, size: 17),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Appearance & Vibe',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          data.darkMode ? 'Dark' : 'Light',
                          style: TextStyle(
                            color: cs.primary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _ThemeModeCard(
                          icon: Icons.wb_sunny_rounded,
                          label: 'Light Mode',
                          selected: !data.darkMode,
                          accent: calColor,
                          onTap: () {
                            if (data.darkMode) {
                              widget.controller.toggleDarkMode();
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ThemeModeCard(
                          icon: Icons.dark_mode_rounded,
                          label: 'Dark Mode',
                          selected: data.darkMode,
                          accent: sleepColor,
                          onTap: () {
                            if (!data.darkMode) {
                              widget.controller.toggleDarkMode();
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Accent Color',
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: List.generate(
                      BalanceBiteTheme.accentPresets.length,
                      (idx) {
                        final preset = BalanceBiteTheme.accentPresets[idx];
                        final selected = data.accentColorIndex == idx;
                        final swatchColor = data.darkMode
                            ? preset.darkSeed
                            : preset.lightSeed;
                        return BouncyTap(
                          onTap: () => widget.controller.setAccentColor(idx),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected
                                  ? swatchColor.withValues(alpha: 0.16)
                                  : Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest
                                      .withValues(alpha: isDark ? 0.35 : 0.45),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? swatchColor
                                    : Colors.transparent,
                                width: 1.4,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedScale(
                                  scale: selected ? 1.12 : 1.0,
                                  duration: const Duration(milliseconds: 180),
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: swatchColor,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: swatchColor.withValues(
                                              alpha: selected ? 0.45 : 0.18),
                                          blurRadius: selected ? 8 : 2,
                                        ),
                                      ],
                                    ),
                                    child: selected
                                        ? Icon(
                                            Icons.check_rounded,
                                            size: 14,
                                            color: data.darkMode
                                                ? Colors.black
                                                : Colors.white,
                                          )
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  preset.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                        fontWeight: selected
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                        color: selected ? swatchColor : null,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Daily Targets & Dynamic Calculator Card
        StaggeredEntrance(
          index: 2,
          child: Card(
            elevation: 0,
            color: BalanceBiteTheme.cardColor(context),
            shape: BalanceBiteTheme.cardShape(context, accent: calColor),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [calColor, wtColor],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.tune_rounded,
                            color: Colors.white, size: 17),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Daily Targets',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      BouncyTap(
                        onTap: () => _refreshPreview(applyToFields: true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: cs.primary.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.calculate_rounded,
                                  size: 15, color: cs.primary),
                              const SizedBox(width: 5),
                              Text(
                                'Recalculate',
                                style: TextStyle(
                                  color: cs.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  BouncyTap(
                    onTap: () {
                      setState(() => _autoCalc = !_autoCalc);
                      if (_autoCalc) _refreshPreview(applyToFields: true);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: _autoCalc
                            ? cs.primary.withValues(alpha: isDark ? 0.20 : 0.11)
                            : Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest
                                .withValues(alpha: isDark ? 0.35 : 0.45),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _autoCalc
                              ? cs.primary.withValues(alpha: 0.55)
                              : Colors.transparent,
                          width: 1.3,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.auto_fix_high_rounded,
                            size: 19,
                            color: _autoCalc
                                ? cs.primary
                                : cs.onSurfaceVariant,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Auto-calculate from Weight & Goal',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _livePreviewText,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: cs.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _autoCalc,
                            onChanged: (v) {
                              setState(() => _autoCalc = v);
                              if (v) _refreshPreview(applyToFields: true);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _currentWeightCtrl,
                          style: BalanceBiteTheme.inputTextStyle,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) =>
                              _refreshPreview(applyToFields: _autoCalc),
                          decoration: InputDecoration(
                            labelText: 'Current Weight (kg)',
                            prefixIcon: Icon(Icons.monitor_weight_rounded,
                                color: wtColor, size: 18),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _targetWeightCtrl,
                          style: BalanceBiteTheme.inputTextStyle,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) =>
                              _refreshPreview(applyToFields: _autoCalc),
                          decoration: InputDecoration(
                            labelText: 'Target Weight (kg)',
                            prefixIcon: Icon(Icons.flag_rounded,
                                color: moveColor, size: 18),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _kcalCtrl,
                          style: BalanceBiteTheme.inputTextStyle,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Calorie Target',
                            prefixIcon: Icon(Icons.local_fire_department_rounded,
                                color: calColor, size: 18),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _proteinCtrl,
                          style: BalanceBiteTheme.inputTextStyle,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Protein Target (g)',
                            prefixIcon: Icon(Icons.egg_alt_rounded,
                                color: protColor, size: 18),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _waterCtrl,
                          style: BalanceBiteTheme.inputTextStyle,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Daily Water (ml)',
                            prefixIcon: Icon(Icons.water_drop_rounded,
                                color: hydroColor, size: 18),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _stepsCtrl,
                          style: BalanceBiteTheme.inputTextStyle,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Daily Steps',
                            prefixIcon: Icon(Icons.directions_run_rounded,
                                color: moveColor, size: 18),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  BouncyTap(
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _saveTargets,
                        icon: const Icon(Icons.check_circle_rounded, size: 19),
                        label: const Text(
                          'Save Targets',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                  if (_deficitKcal != 0) ...[
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        _deficitKcal > 0
                            ? 'Running a $_deficitKcal kcal/day recomp deficit'
                            : 'Running a ${_deficitKcal.abs()} kcal/day surplus',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Reset Local Data Card
        StaggeredEntrance(
          index: 3,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.redAccent.withValues(alpha: isDark ? 0.12 : 0.07),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.redAccent.withValues(alpha: 0.35),
              ),
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.delete_outline_rounded,
                    color: Colors.redAccent),
              ),
              title: const Text(
                'Reset Local Data',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(
                  'Clears all locally stored check-ins, biometrics, and custom targets on this device.'),
              trailing: const Icon(Icons.chevron_right_rounded,
                  color: Colors.redAccent),
              onTap: () async {
                await widget.controller.resetAllData();
                if (!mounted) return;
                _syncControllersFromState(applyPreviewOnly: false);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Local data cleared')),
                  );
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _StatTag extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatTag({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeModeCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _ThemeModeCard({
    required this.icon,
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BouncyTap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: isDark ? 0.22 : 0.13)
              : Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest
                  .withValues(alpha: isDark ? 0.35 : 0.45),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? accent : Colors.transparent,
            width: 1.4,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected
                  ? accent
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                color: selected ? accent : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
