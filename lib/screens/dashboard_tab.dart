import 'package:flutter/material.dart';
import '../state/recomp_controller.dart';
import '../theme/balance_bite_theme.dart';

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
    final cs = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _DateHeaderCard(controller: controller),
        const SizedBox(height: 12),
        if (data.jointFlareMode) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? BalanceBiteTheme.darkWarningContainer
                  : BalanceBiteTheme.warningContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.shield,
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
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                title: 'Calories',
                value: '$kcalDone / ${profile.calorieTarget} kcal',
                subtitle: 'BMR $bmr / TDEE $tdee',
                progress:
                    (kcalDone / profile.calorieTarget.clamp(1, 10000)).clamp(0.0, 1.0),
                icon: Icons.local_fire_department_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                title: 'Protein',
                value: '${proteinDone}g / ${profile.proteinTargetG}g',
                subtitle: '${completedMeals.length}/${meals.length} meals done',
                progress:
                    (proteinDone / profile.proteinTargetG.clamp(1, 1000)).clamp(0.0, 1.0),
                icon: Icons.egg_alt_outlined,
              ),
            ),
          ],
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
                    Icon(Icons.water_drop_outlined, color: cs.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Hydration (Uric-Acid Priority)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      '${(waterMl / 1000).toStringAsFixed(2)} / ${(waterTarget / 1000).toStringAsFixed(1)} L',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: cs.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: waterProgress,
                    minHeight: 10,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  remainingWaterL <= 0
                      ? 'Daily uric-acid flush target cleared!'
                      : '${remainingWaterL.toStringAsFixed(2)} L remaining to clear daily uric-acid flush target',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonal(
                        onPressed: () => controller.addWater(250),
                        child: const Text('+250 ml'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.tonal(
                        onPressed: () => controller.addWater(500),
                        child: const Text('+500 ml'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: log.waterEntries.isEmpty
                          ? null
                          : controller.undoLastWater,
                      child: const Text('Undo'),
                    ),
                  ],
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
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.directions_walk, color: cs.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Daily Movement',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      '${log.steps} / ${profile.dailyStepsTarget} steps',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: stepsProgress,
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Daily Walk (Post-Meal)'),
                  value: log.postLunchWalkDone,
                  onChanged: (_) => controller.togglePostLunchWalk(),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Strength Session (${data.activePhase.name.toUpperCase()})'),
                  value: log.strengthDone,
                  onChanged: (_) => controller.toggleStrengthDone(),
                ),
                const SizedBox(height: 4),
                FilledButton.tonalIcon(
                  onPressed: () => controller.addSteps(1000),
                  icon: const Icon(Icons.add),
                  label: const Text('+1,000 steps'),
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
                          Icon(Icons.monitor_weight_outlined,
                              size: 18, color: cs.primary),
                          const SizedBox(width: 6),
                          Text(
                            'Weight & Daily Log',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${currentWeight.toStringAsFixed(1)} kg → Target ${profile.targetWeightKg.toStringAsFixed(1)} kg',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${remainingKg.toStringAsFixed(1)} kg to go • ${hasTodayWeighIn ? "Logged today" : "Tap Log Today"}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: cs.primary,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FilledButton(
                      onPressed: () => onNavigateToTab(3),
                      child: const Text('Log Today'),
                    ),
                    const SizedBox(height: 6),
                    OutlinedButton(
                      onPressed: () => onNavigateToTab(4),
                      child: const Text('Edit'),
                    ),
                  ],
                ),
              ],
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
    final label = '${weekdays[dt.weekday - 1]}, ${months[dt.month - 1]} ${dt.day}';

    return Card(
      elevation: 0,
      color: BalanceBiteTheme.cardColor(context),
      shape: BalanceBiteTheme.cardShape(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => controller
                  .setSelectedDate(dt.subtract(const Duration(days: 1))),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    label: const Text('Today'),
                    onPressed: () => controller.setSelectedDate(DateTime.now()),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () =>
                  controller.setSelectedDate(dt.add(const Duration(days: 1))),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final double progress;
  final IconData icon;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.progress,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: BalanceBiteTheme.cardColor(context),
      shape: BalanceBiteTheme.cardShape(context),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: Theme.of(context).textTheme.labelLarge),
                Icon(icon, size: 18, color: cs.primary),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(value: progress, minHeight: 6),
            ),
            const SizedBox(height: 6),
            Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
