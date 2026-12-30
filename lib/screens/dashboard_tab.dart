import 'package:flutter/material.dart';
import '../state/recomp_controller.dart';
import '../theme/balance_bite_theme.dart';
import '../widgets/cinematic_motion.dart';

class DashboardTab extends StatelessWidget {
  final RecompController controller;
  final ValueChanged<int> onNavigateToTab;

  const DashboardTab({
    super.key,
    required this.controller,
    required this.onNavigateToTab,
  });

  @override
  Widget build(BuildContext context) {
    final data = controller.data;
    final profile = data.profile;
    final log = controller.currentDayLog;
    final meals = controller.mealsForWeekday(controller.selectedDate.weekday);

    final completedMeals =
        meals.where((m) => log.completedMealIds.contains(m.id)).toList();
    final kcalDone = completedMeals.fold<int>(0, (s, m) => s + m.kcal);
    final proteinDone = completedMeals.fold<int>(0, (s, m) => s + m.proteinG);
    final waterMl = log.totalWaterMl;
    final waterTarget = profile.dailyWaterTargetMl.clamp(1, 10000);
    final waterProgress = (waterMl / waterTarget).clamp(0.0, 1.0);
    final remainingWaterL =
        ((waterTarget - waterMl).clamp(0, waterTarget) / 1000.0);
    final stepsProgress =
        (log.steps / profile.dailyStepsTarget.clamp(1, 100000)).clamp(0.0, 1.0);
    final currentWeight = data.latestWeightKg;
    final bmr = profile.bmr(currentWeight).round();
    final tdee = profile.tdee(currentWeight).round();
    final remainingKg = currentWeight - profile.targetWeightKg;
    final hasTodayWeighIn = data.biometrics
        .any((b) => b.date == controller.selectedDateKey && b.weightKg != null);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final calColor = BalanceBiteTheme.caloriesColor(isDark);
    final protColor = BalanceBiteTheme.proteinColor(isDark);
    final hydroColor = BalanceBiteTheme.hydrationColor(isDark);
    final moveColor = BalanceBiteTheme.movementColor(isDark);
    final wtColor = BalanceBiteTheme.weightColor(isDark);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        StaggeredEntrance(
          index: 0,
          child: _DateHeaderCard(controller: controller),
        ),
        const SizedBox(height: 12),
        if (data.jointFlareMode) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? BalanceBiteTheme.darkWarningContainer
                  : BalanceBiteTheme.warningContainer,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: calColor.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.shield_rounded,
                  color: isDark
                      ? BalanceBiteTheme.darkOnWarningContainer
                      : BalanceBiteTheme.onWarningContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Joint-Flare Protection Active: Keep hydration ≥ 4.0 L, avoid intense lower-body loading, and use gentle swaps.',
                    style: TextStyle(
                      color: isDark
                          ? BalanceBiteTheme.darkOnWarningContainer
                          : BalanceBiteTheme.onWarningContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        StaggeredEntrance(
          index: 1,
          child: Row(
            children: [
              Expanded(
                child: _ColorfulMetricCard(
                  title: 'Calories',
                  value: '$kcalDone / ${profile.calorieTarget} kcal',
                  subtitle: 'BMR $bmr / TDEE $tdee',
                  progress:
                      (kcalDone / profile.calorieTarget.clamp(1, 10000))
                          .clamp(0.0, 1.0),
                  icon: Icons.local_fire_department_rounded,
                  accentColor: calColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ColorfulMetricCard(
                  title: 'Protein',
                  value: '${proteinDone}g / ${profile.proteinTargetG}g',
                  subtitle: '${completedMeals.length}/${meals.length} meals done',
                  progress:
                      (proteinDone / profile.proteinTargetG.clamp(1, 1000))
                          .clamp(0.0, 1.0),
                  icon: Icons.egg_alt_rounded,
                  accentColor: protColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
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
                        color: hydroColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.water_drop_rounded,
                          color: hydroColor, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Hydration Priority',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: waterMl / 1000.0),
                      duration: const Duration(milliseconds: 350),
                      builder: (context, val, _) => Text(
                        '${val.toStringAsFixed(2)} / ${(waterTarget / 1000).toStringAsFixed(1)} L',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: hydroColor,
                                  fontWeight: FontWeight.w800,
                                ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _AnimatedBar(value: waterProgress, color: hydroColor, height: 10),
                const SizedBox(height: 6),
                Text(
                  remainingWaterL <= 0
                      ? 'Daily uric-acid flush target cleared!'
                      : '${remainingWaterL.toStringAsFixed(2)} L remaining to flush uric acid',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: BouncyTap(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: hydroColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          onPressed: () {
                            if (waterMl < waterTarget &&
                                waterMl + 250 >= waterTarget) {
                              ConfettiCelebration.burst(context);
                            }
                            controller.addWater(250);
                          },
                          child: const Text('+250 ml'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: BouncyTap(
                        child: FilledButton.tonal(
                          style: FilledButton.styleFrom(
                            backgroundColor: hydroColor.withValues(alpha: 0.18),
                            foregroundColor: hydroColor,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          onPressed: () {
                            if (waterMl < waterTarget &&
                                waterMl + 500 >= waterTarget) {
                              ConfettiCelebration.burst(context);
                            }
                            controller.addWater(500);
                          },
                          child: const Text('+500 ml'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    BouncyTap(
                      child: OutlinedButton(
                        onPressed: log.waterEntries.isEmpty
                            ? null
                            : controller.undoLastWater,
                        child: const Text('Undo'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        ),
        const SizedBox(height: 12),
        StaggeredEntrance(
          index: 3,
          child: Card(
            elevation: 0,
            color: BalanceBiteTheme.cardColor(context),
            shape: BalanceBiteTheme.cardShape(context, accent: moveColor),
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
                        color: moveColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.directions_run_rounded,
                          color: moveColor, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Daily Movement',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    Text(
                      '${log.steps} / ${profile.dailyStepsTarget}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: moveColor,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _AnimatedBar(value: stepsProgress, color: moveColor, height: 8),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: moveColor,
                  title: const Text('Daily Walk (Post-Meal)'),
                  value: log.postLunchWalkDone,
                  onChanged: (_) {
                    if (!log.postLunchWalkDone) {
                      ConfettiCelebration.burst(context);
                    }
                    controller.togglePostLunchWalk();
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: moveColor,
                  title: Text(
                    'Strength Session (${data.activePhase.label.split(' — ').first})',
                  ),
                  value: log.strengthDone,
                  onChanged: (_) {
                    if (!log.strengthDone) {
                      ConfettiCelebration.burst(context);
                    }
                    controller.toggleStrengthDone();
                  },
                ),
                const SizedBox(height: 4),
                BouncyTap(
                  child: FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      backgroundColor: moveColor.withValues(alpha: 0.18),
                      foregroundColor: moveColor,
                    ),
                    onPressed: () {
                      if (log.steps < profile.dailyStepsTarget &&
                          log.steps + 1000 >= profile.dailyStepsTarget) {
                        ConfettiCelebration.burst(context);
                      }
                      controller.addSteps(1000);
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('+1,000 steps'),
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
        const SizedBox(height: 12),
        StaggeredEntrance(
          index: 4,
          child: Card(
            elevation: 0,
            color: BalanceBiteTheme.cardColor(context),
            shape: BalanceBiteTheme.cardShape(context, accent: wtColor),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: wtColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.monitor_weight_rounded,
                                size: 16, color: wtColor),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Weight & Daily Log',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${currentWeight.toStringAsFixed(1)} kg → Target ${profile.targetWeightKg.toStringAsFixed(1)} kg',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${remainingKg.toStringAsFixed(1)} kg to go • ${hasTodayWeighIn ? "Logged today" : "Tap Log Today"}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: wtColor,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    BouncyTap(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: wtColor,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => onNavigateToTab(3),
                        child: const Text('Log Today'),
                      ),
                    ),
                    const SizedBox(height: 6),
                    BouncyTap(
                      child: OutlinedButton(
                        onPressed: () => onNavigateToTab(4),
                        child: const Text('Edit'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        ),
      ],
    );
  }
}

class _DateHeaderCard extends StatelessWidget {
  final RecompController controller;

  const _DateHeaderCard({required this.controller});

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: controller.selectedDate,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
      helpText: 'Select BalanceBite Date',
    );
    if (picked != null) {
      controller.setSelectedDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dt = controller.selectedDate;
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final label =
        '${weekdays[dt.weekday - 1]}, ${months[dt.month - 1]} ${dt.day}';
    final cs = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: BalanceBiteTheme.cardColor(context),
      shape: BalanceBiteTheme.cardShape(context, accent: cs.primary),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            BouncyTap(
              child: IconButton(
                tooltip: 'Previous day',
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: () => controller
                    .setSelectedDate(dt.subtract(const Duration(days: 1))),
              ),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  BouncyTap(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => _pickDate(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.calendar_month_rounded,
                                size: 16, color: cs.primary),
                            const SizedBox(width: 6),
                            Text(
                              label,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  BouncyTap(
                    child: ActionChip(
                      label: const Text('Today'),
                      onPressed: () =>
                          controller.setSelectedDate(DateTime.now()),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ],
              ),
            ),
            BouncyTap(
              child: IconButton(
                tooltip: 'Next day',
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: () =>
                    controller.setSelectedDate(dt.add(const Duration(days: 1))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorfulMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final double progress;
  final IconData icon;
  final Color accentColor;

  const _ColorfulMetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.progress,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: BalanceBiteTheme.cardColor(context),
      shape: BalanceBiteTheme.cardShape(context, accent: accentColor),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 16, color: accentColor),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            _AnimatedBar(value: progress, color: accentColor, height: 7),
            const SizedBox(height: 6),
            Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _AnimatedBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;

  const _AnimatedBar({
    required this.value,
    required this.color,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: animatedValue,
            minHeight: height,
            color: color,
            backgroundColor: color.withValues(alpha: 0.18),
          ),
        );
      },
    );
  }
}
