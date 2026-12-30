import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/default_plan_data.dart';
import '../models/recomp_models.dart';
import '../state/recomp_controller.dart';
import '../theme/balance_bite_theme.dart';
import '../widgets/cinematic_motion.dart';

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

  double _computeRecoveryScore(DailyLog log) {
    double score = 0;
    if (log.morningSunlightDone) score += 15;
    if (log.caffeineCutoffDone) score += 15;
    score += ((log.sleepHours / 8.0).clamp(0.0, 1.0)) * 30.0;
    score += ((log.morningEnergy / 10.0).clamp(0.0, 1.0)) * 15.0;
    final totalWindDown = DefaultPlanData.windDownChecklist.length;
    if (totalWindDown > 0) {
      score += (log.windDownCheckedIds.length / totalWindDown) * 25.0;
    }
    return score.clamp(0.0, 100.0);
  }

  String _recoveryLabel(double score) {
    if (score >= 80) return 'Optimal Rhythm';
    if (score >= 55) return 'Steady Recovery';
    if (score >= 30) return 'Building Habits';
    return 'Recharge Focus';
  }

  @override
  Widget build(BuildContext context) {
    final log = widget.controller.currentDayLog;
    final biometrics = widget.controller.data.biometrics;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sleepColor = BalanceBiteTheme.sleepColor(isDark);
    final wtColor = BalanceBiteTheme.weightColor(isDark);
    final calColor = BalanceBiteTheme.caloriesColor(isDark);
    final hydroColor = BalanceBiteTheme.hydrationColor(isDark);
    final moveColor = BalanceBiteTheme.movementColor(isDark);

    final totalSteps = DefaultPlanData.windDownChecklist.length;
    final doneSteps = log.windDownCheckedIds.length;
    final windDownProgress =
        totalSteps == 0 ? 0.0 : (doneSteps / totalSteps).clamp(0.0, 1.0);
    final recoveryScore = _computeRecoveryScore(log);
    final energyColor = log.morningEnergy >= 7
        ? moveColor
        : (log.morningEnergy >= 4 ? hydroColor : calColor);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Hero Circadian & Recovery Summary Banner
        StaggeredEntrance(
          index: 0,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [
                        sleepColor.withValues(alpha: 0.24),
                        hydroColor.withValues(alpha: 0.14),
                      ]
                    : [
                        sleepColor.withValues(alpha: 0.14),
                        wtColor.withValues(alpha: 0.09),
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: sleepColor.withValues(alpha: 0.35),
                width: 1.2,
              ),
            ),
            child: Row(
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: recoveryScore / 100.0),
                  duration: const Duration(milliseconds: 520),
                  curve: Curves.easeOutCubic,
                  builder: (context, t, _) {
                    return SizedBox(
                      width: 74,
                      height: 74,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(74, 74),
                            painter: _RecoveryRingPainter(
                              progress: t,
                              startColor: sleepColor,
                              endColor: wtColor,
                              trackColor: sleepColor.withValues(
                                  alpha: isDark ? 0.22 : 0.16),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${(t * 100).round()}%',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      height: 1.0,
                                    ),
                              ),
                              Text(
                                'sync',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: sleepColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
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
                              color: sleepColor.withValues(alpha: 0.20),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _recoveryLabel(recoveryScore),
                              style: TextStyle(
                                color: sleepColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Circadian & Recovery',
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
                          _MiniMetricPill(
                            icon: Icons.bedtime_rounded,
                            label: '${log.sleepHours.toStringAsFixed(1)}h',
                            color: sleepColor,
                          ),
                          _MiniMetricPill(
                            icon: Icons.bolt_rounded,
                            label: '${log.morningEnergy}/10',
                            color: energyColor,
                          ),
                          _MiniMetricPill(
                            icon: Icons.checklist_rounded,
                            label: '$doneSteps/$totalSteps',
                            color: moveColor,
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

        // Interactive Circadian Habits & Sleep / Energy Card
        StaggeredEntrance(
          index: 1,
          child: Card(
            elevation: 0,
            color: BalanceBiteTheme.cardColor(context),
            shape: BalanceBiteTheme.cardShape(context, accent: sleepColor),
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
                            colors: [sleepColor, hydroColor],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.nights_stay_rounded,
                            color: Colors.white, size: 17),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Daily Habits & Rest',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _HabitToggleTile(
                          icon: Icons.wb_sunny_rounded,
                          title: 'Morning Light',
                          subtitle: '7:00 AM • 10 min',
                          active: log.morningSunlightDone,
                          accentColor: calColor,
                          onTap: widget.controller.toggleMorningSunlight,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _HabitToggleTile(
                          icon: Icons.coffee_rounded,
                          title: 'Caffeine Cutoff',
                          subtitle: 'Before 2:00 PM',
                          active: log.caffeineCutoffDone,
                          accentColor: hydroColor,
                          onTap: widget.controller.toggleCaffeineCutoff,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _AnimatedSliderBlock(
                    icon: Icons.bedtime_rounded,
                    title: 'Sleep Duration',
                    badgeText: '${log.sleepHours.toStringAsFixed(1)} hrs',
                    hintText:
                        log.sleepHours >= 7.0 ? 'Optimal target' : 'Aim 7+ hrs',
                    color: sleepColor,
                    value: log.sleepHours.clamp(4.0, 10.0),
                    min: 4.0,
                    max: 10.0,
                    divisions: 12,
                    onChanged: (v) =>
                        widget.controller.updateSleepMetrics(sleepHours: v),
                  ),
                  const SizedBox(height: 8),
                  _AnimatedSliderBlock(
                    icon: Icons.bolt_rounded,
                    title: 'Morning Energy',
                    badgeText: '${log.morningEnergy}/10',
                    hintText: log.morningEnergy >= 7
                        ? 'High readiness'
                        : (log.morningEnergy >= 4 ? 'Moderate' : 'Take it easy'),
                    color: energyColor,
                    value: log.morningEnergy.toDouble().clamp(1, 10),
                    min: 1,
                    max: 10,
                    divisions: 9,
                    onChanged: (v) => widget.controller
                        .updateSleepMetrics(morningEnergy: v.round()),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Interactive 60-Min Wind-Down Routine Card
        StaggeredEntrance(
          index: 2,
          child: Card(
            elevation: 0,
            color: BalanceBiteTheme.cardColor(context),
            shape: BalanceBiteTheme.cardShape(context, accent: hydroColor),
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
                            colors: [hydroColor, sleepColor],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.auto_awesome_rounded,
                            color: Colors.white, size: 17),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '60-Min Wind-Down',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '9:45–10:45 PM',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: (doneSteps == totalSteps
                                  ? moveColor
                                  : sleepColor)
                              .withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$doneSteps/$totalSteps done',
                          style: TextStyle(
                            color:
                                doneSteps == totalSteps ? moveColor : sleepColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: windDownProgress),
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      builder: (context, val, _) => LinearProgressIndicator(
                        value: val,
                        minHeight: 7,
                        backgroundColor: sleepColor.withValues(alpha: 0.14),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          doneSteps == totalSteps ? moveColor : sleepColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...DefaultPlanData.windDownChecklist.asMap().entries.map((e) {
                    final idx = e.key;
                    final step = e.value;
                    final id = step['id']!;
                    final checked = log.windDownCheckedIds.contains(id);
                    final stepColor = _windDownColor(idx, isDark);
                    final stepIcon = _windDownIcon(idx);

                    return Padding(
                      padding: EdgeInsets.only(
                          bottom: idx == totalSteps - 1 ? 0 : 8),
                      child: BouncyTap(
                        onTap: () {
                          if (!checked && doneSteps + 1 == totalSteps) {
                            ConfettiCelebration.burst(context);
                          }
                          widget.controller.toggleWindDownStep(id);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: checked
                                ? stepColor.withValues(
                                    alpha: isDark ? 0.20 : 0.12)
                                : Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest
                                    .withValues(alpha: isDark ? 0.35 : 0.45),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: checked
                                  ? stepColor.withValues(alpha: 0.55)
                                  : Colors.transparent,
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: stepColor.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(stepIcon, color: stepColor, size: 17),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 1.5),
                                      decoration: BoxDecoration(
                                        color:
                                            stepColor.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        step['time'] ?? '',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: stepColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      step['title'] ?? '',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            fontWeight: checked
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: checked
                                      ? stepColor
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: checked
                                        ? stepColor
                                        : Theme.of(context)
                                            .colorScheme
                                            .outline,
                                    width: 1.8,
                                  ),
                                ),
                                child: checked
                                    ? const Icon(
                                        Icons.check_rounded,
                                        size: 15,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Daily Weight & Biometrics Log Card
        StaggeredEntrance(
          index: 3,
          child: Card(
            elevation: 0,
            color: BalanceBiteTheme.cardColor(context),
            shape: BalanceBiteTheme.cardShape(context, accent: wtColor),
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
                            colors: [wtColor, calColor],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.monitor_weight_rounded,
                            color: Colors.white, size: 17),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Daily Weight & Biometrics Log',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: wtColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: wtColor.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          widget.controller.selectedDateKey,
                          style: TextStyle(
                            color: wtColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // 2x2 Grid prevents label clipping like "Uric Ac..." on narrow phones.
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _weightCtrl,
                          style: BalanceBiteTheme.inputTextStyle,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: InputDecoration(
                            labelText: 'Weight (kg)',
                            hintText: widget.controller.data.latestWeightKg
                                .toStringAsFixed(1),
                            prefixIcon:
                                Icon(Icons.scale_rounded, color: wtColor, size: 18),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _waistCtrl,
                          style: BalanceBiteTheme.inputTextStyle,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: InputDecoration(
                            labelText: 'Waist (cm)',
                            hintText: '92.0',
                            prefixIcon: Icon(Icons.straighten_rounded,
                                color: sleepColor, size: 18),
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
                          controller: _uricCtrl,
                          style: BalanceBiteTheme.inputTextStyle,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: InputDecoration(
                            labelText: 'Uric Acid (mg/dL)',
                            hintText: '5.8',
                            prefixIcon: Icon(Icons.biotech_rounded,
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
                            hintText: '${log.steps}',
                            prefixIcon: Icon(Icons.directions_walk_rounded,
                                color: moveColor, size: 18),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Joint Comfort',
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ('Calm', Icons.sentiment_satisfied_alt_rounded, moveColor),
                      ('Mild', Icons.sentiment_neutral_rounded, calColor),
                      ('Flare', Icons.warning_amber_rounded, Colors.redAccent),
                    ].asMap().entries.map((entry) {
                      final idx = entry.key;
                      final (level, icon, chipColor) = entry.value;
                      final selected = log.jointComfort == level;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: idx < 2 ? 8 : 0),
                          child: BouncyTap(
                            onTap: () =>
                                widget.controller.updateJointComfort(level),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: selected
                                    ? chipColor.withValues(alpha: 0.22)
                                    : Theme.of(context)
                                        .colorScheme
                                        .surfaceContainerHighest
                                        .withValues(alpha: 0.40),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected
                                      ? chipColor
                                      : Colors.transparent,
                                  width: 1.4,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    icon,
                                    size: 16,
                                    color: selected
                                        ? chipColor
                                        : Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    level,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: selected ? chipColor : null,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  BouncyTap(
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: wtColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _saveDailyLog,
                        icon: const Icon(Icons.check_circle_rounded, size: 19),
                        label: const Text(
                          'Save Daily Log',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                  if (biometrics.isNotEmpty) ...[
                    const Divider(height: 24),
                    Text(
                      'Recent Daily Entries',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    ...biometrics.reversed.take(5).map((b) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest
                              .withValues(alpha: isDark ? 0.35 : 0.45),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: wtColor.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                b.date,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: wtColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  if (b.weightKg != null)
                                    _EntryBadge(
                                      text:
                                          '${b.weightKg!.toStringAsFixed(1)} kg',
                                      color: wtColor,
                                    ),
                                  if (b.waistCm != null)
                                    _EntryBadge(
                                      text:
                                          '${b.waistCm!.toStringAsFixed(1)} cm',
                                      color: sleepColor,
                                    ),
                                  if (b.uricAcidMgDl != null)
                                    _EntryBadge(
                                      text:
                                          '${b.uricAcidMgDl!.toStringAsFixed(1)} mg/dL',
                                      color: hydroColor,
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Color _windDownColor(int idx, bool isDark) {
    final palette = [
      BalanceBiteTheme.hydrationColor(isDark),
      BalanceBiteTheme.sleepColor(isDark),
      BalanceBiteTheme.caloriesColor(isDark),
      BalanceBiteTheme.weightColor(isDark),
      BalanceBiteTheme.movementColor(isDark),
    ];
    return palette[idx % palette.length];
  }

  IconData _windDownIcon(int idx) {
    const icons = [
      Icons.water_drop_rounded,
      Icons.shower_rounded,
      Icons.phonelink_off_rounded,
      Icons.menu_book_rounded,
      Icons.air_rounded,
    ];
    return icons[idx % icons.length];
  }
}

class _RecoveryRingPainter extends CustomPainter {
  final double progress;
  final Color startColor;
  final Color endColor;
  final Color trackColor;

  const _RecoveryRingPainter({
    required this.progress,
    required this.startColor,
    required this.endColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - 8) / 2;
    const strokeWidth = 7.0;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (progress <= 0.01) return;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    final paint = Paint()
      ..shader = LinearGradient(colors: [startColor, endColor]).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, sweep, false, paint);
  }

  @override
  bool shouldRepaint(covariant _RecoveryRingPainter old) =>
      old.progress != progress ||
      old.startColor != startColor ||
      old.endColor != endColor;
}

class _MiniMetricPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MiniMetricPill({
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

class _HabitToggleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool active;
  final Color accentColor;
  final VoidCallback onTap;

  const _HabitToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.active,
    required this.accentColor,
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
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: active
              ? accentColor.withValues(alpha: isDark ? 0.22 : 0.13)
              : Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest
                  .withValues(alpha: isDark ? 0.35 : 0.45),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active
                ? accentColor.withValues(alpha: 0.65)
                : Colors.transparent,
            width: 1.4,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: active ? 0.25 : 0.14),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 17, color: accentColor),
                ),
                const Spacer(),
                AnimatedScale(
                  scale: active ? 1.0 : 0.85,
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    active
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 20,
                    color: active
                        ? accentColor
                        : Theme.of(context).colorScheme.outline,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedSliderBlock extends StatelessWidget {
  final IconData icon;
  final String title;
  final String badgeText;
  final String hintText;
  final Color color;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  const _AnimatedSliderBlock({
    required this.icon,
    required this.title,
    required this.badgeText,
    required this.hintText,
    required this.color,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: color),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      hintText,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: color,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 5,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            ),
            child: Slider(
              value: value,
              activeColor: color,
              inactiveColor: color.withValues(alpha: 0.20),
              min: min,
              max: max,
              divisions: divisions,
              label: badgeText,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryBadge extends StatelessWidget {
  final String text;
  final Color color;

  const _EntryBadge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
