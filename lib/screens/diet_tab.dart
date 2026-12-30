import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/default_plan_data.dart';
import '../models/recomp_models.dart';
import '../state/recomp_controller.dart';
import '../theme/balance_bite_theme.dart';
import '../widgets/cinematic_motion.dart';

class DietTab extends StatefulWidget {
  final RecompController controller;
  final bool animationsEnabled;

  const DietTab({
    super.key,
    required this.controller,
    this.animationsEnabled = true,
  });

  @override
  State<DietTab> createState() => _DietTabState();
}

class _DietTabState extends State<DietTab> {
  int _sectionIndex = 0;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final weekday = widget.controller.selectedDate.weekday;
    final log = widget.controller.currentDayLog;
    final meals = widget.controller.mealsForWeekday(weekday);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(999),
              border:
                  Border.all(color: cs.outlineVariant.withValues(alpha: 0.65)),
            ),
            child: Row(
              children: [
                _SegmentedTabPill(
                  label: 'Meals',
                  icon: Icons.lunch_dining_rounded,
                  accent: BalanceBiteTheme.movementColor(isDark),
                  selected: _sectionIndex == 0,
                  onTap: () => setState(() => _sectionIndex = 0),
                ),
                _SegmentedTabPill(
                  label: 'Hydration',
                  icon: Icons.water_drop_rounded,
                  accent: BalanceBiteTheme.hydrationColor(isDark),
                  selected: _sectionIndex == 1,
                  onTap: () => setState(() => _sectionIndex = 1),
                ),
                _SegmentedTabPill(
                  label: 'Kitchen Guide',
                  icon: Icons.menu_book_rounded,
                  accent: BalanceBiteTheme.caloriesColor(isDark),
                  selected: _sectionIndex == 2,
                  onTap: () => setState(() => _sectionIndex = 2),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.06, 0),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: _sectionIndex == 0
                ? KeyedSubtree(
                    key: const ValueKey(0),
                    child: _MealsView(
                      controller: widget.controller,
                      weekday: weekday,
                      meals: meals,
                      log: log,
                    ),
                  )
                : _sectionIndex == 1
                    ? KeyedSubtree(
                        key: const ValueKey(1),
                        child: TickerMode(
                          enabled: widget.animationsEnabled,
                          child: _HydrationView(
                            controller: widget.controller,
                            log: log,
                          ),
                        ),
                      )
                    : KeyedSubtree(
                        key: const ValueKey(2),
                        child: _KitchenGuideView(controller: widget.controller),
                      ),
          ),
        ),
      ],
    );
  }
}

class _SegmentedTabPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentedTabPill({
    required this.label,
    required this.icon,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: BouncyTap(
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: BoxDecoration(
            color: selected ? accent : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected ? Colors.white : cs.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? Colors.white : cs.onSurfaceVariant,
                      ),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _MealsView extends StatelessWidget {
  final RecompController controller;
  final int weekday;
  final List<MealItem> meals;
  final DailyLog log;

  const _MealsView({
    required this.controller,
    required this.weekday,
    required this.meals,
    required this.log,
  });

  static const List<String> _weekdayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static Color _slotColor(MealSlot slot, bool isDark) {
    switch (slot) {
      case MealSlot.earlyMorning:
        return BalanceBiteTheme.hydrationColor(isDark);
      case MealSlot.breakfast:
        return BalanceBiteTheme.caloriesColor(isDark);
      case MealSlot.midMorning:
        return BalanceBiteTheme.movementColor(isDark);
      case MealSlot.lunch:
        return BalanceBiteTheme.proteinColor(isDark);
      case MealSlot.eveningChai:
        return isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706);
      case MealSlot.dinner:
        return BalanceBiteTheme.sleepColor(isDark);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final calColor = BalanceBiteTheme.caloriesColor(isDark);
    final protColor = BalanceBiteTheme.proteinColor(isDark);
    final moveColor = BalanceBiteTheme.movementColor(isDark);

    final profile = controller.data.profile;
    final completedMeals =
        meals.where((m) => log.completedMealIds.contains(m.id)).toList();
    final kcalDone = completedMeals.fold<int>(0, (s, m) => s + m.kcal);
    final proteinDone = completedMeals.fold<int>(0, (s, m) => s + m.proteinG);
    final plannedKcal = meals.fold<int>(0, (s, m) => s + m.kcal);
    final plannedProtein = meals.fold<int>(0, (s, m) => s + m.proteinG);

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
      children: [
        StaggeredEntrance(
          index: 0,
          child: Card(
            elevation: 0,
            color: BalanceBiteTheme.cardColor(context),
            shape: BalanceBiteTheme.cardShape(context, accent: moveColor),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_weekdayNames[weekday - 1]} Custom Menu',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              meals.isEmpty
                                  ? 'No meals added yet — build your menu below'
                                  : 'Planned: $plannedKcal kcal • ${plannedProtein}g protein',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: moveColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${completedMeals.length}/${meals.length} eaten',
                          style: TextStyle(
                            color: moveColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _MiniMacroProgress(
                          label: 'Calories',
                          value: '$kcalDone / ${profile.calorieTarget}',
                          color: calColor,
                          progress:
                              (kcalDone / profile.calorieTarget.clamp(1, 10000))
                                  .clamp(0.0, 1.0),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MiniMacroProgress(
                          label: 'Protein',
                          value: '${proteinDone}g / ${profile.proteinTargetG}g',
                          color: protColor,
                          progress: (proteinDone /
                                  profile.proteinTargetG.clamp(1, 500))
                              .clamp(0.0, 1.0),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: BouncyTap(
                          child: FilledButton.tonalIcon(
                            onPressed: () =>
                                _showCustomizeMenuSheet(context, weekday),
                            icon: const Icon(Icons.edit_calendar_rounded,
                                size: 18),
                            label: const Text('Customize Menu'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      BouncyTap(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: moveColor,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () =>
                              _showMealEditorSheet(context, weekday),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Add Meal'),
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
        if (meals.isEmpty)
          StaggeredEntrance(
            index: 1,
            child: Card(
              elevation: 0,
              color: BalanceBiteTheme.cardColor(context),
              shape: BalanceBiteTheme.cardShape(context),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [calColor, protColor],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.restaurant_menu_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Your Menu Starts Clean',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Add your own meals, portions, and macros for ${_weekdayNames[weekday - 1]}—or load uric-acid-friendly starter ideas anytime.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: moveColor,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => _showMealEditorSheet(context, weekday),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Create First Meal'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () =>
                          controller.loadSampleMenuForWeekday(weekday),
                      icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                      label: const Text('Load Sample Uric-Acid Ideas'),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ...List.generate(meals.length, (i) {
            final meal = meals[i];
            final done = log.completedMealIds.contains(meal.id);
            final slotColor = _slotColor(meal.slot, isDark);
            return StaggeredEntrance(
              index: i + 1,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                    color: done
                        ? slotColor.withValues(alpha: 0.11)
                        : BalanceBiteTheme.cardColor(context),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: done
                          ? slotColor.withValues(alpha: 0.65)
                          : cs.outlineVariant.withValues(alpha: 0.7),
                      width: done ? 1.4 : 1.0,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => controller.toggleMeal(meal.id),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 180),
                                transitionBuilder: (child, anim) =>
                                    ScaleTransition(scale: anim, child: child),
                                child: Icon(
                                  done
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  key: ValueKey(done),
                                  color: done ? slotColor : cs.outline,
                                  size: 24,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${meal.slot.label} • ${meal.timeWindow}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: slotColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () =>
                                  _showSwapSheet(context, weekday, meal),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 4),
                                decoration: BoxDecoration(
                                  color: slotColor.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.swap_horiz_rounded,
                                        size: 14, color: slotColor),
                                    const SizedBox(width: 3),
                                    Text(
                                      'Swap',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: slotColor,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () => _showMealEditorSheet(
                                context,
                                weekday,
                                existing: meal,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(
                                  Icons.edit_rounded,
                                  size: 17,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                            InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () => controller.deleteMealForWeekday(
                                  weekday, meal.id),
                              child: const Padding(
                                padding: EdgeInsets.all(4),
                                child: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 17,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(left: 34),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                meal.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      decoration: done
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                              ),
                              if (meal.description.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  meal.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: cs.onSurfaceVariant),
                                ),
                              ],
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  _MacroBadge(
                                    icon: Icons.local_fire_department_rounded,
                                    text: '${meal.kcal} kcal',
                                    color: calColor,
                                  ),
                                  _MacroBadge(
                                    icon: Icons.egg_alt_rounded,
                                    text: '${meal.proteinG}g protein',
                                    color: protColor,
                                  ),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(999),
                                    onTap: () => _showMealEditorSheet(
                                      context,
                                      weekday,
                                      existing: meal,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color:
                                            slotColor.withValues(alpha: 0.16),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.tune_rounded,
                                              size: 13, color: slotColor),
                                          const SizedBox(width: 4),
                                          Text(
                                            meal.portionLabel,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(
                                                  color: slotColor,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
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
              ),
            );
          }),
      ],
    );
  }

  void _showCustomizeMenuSheet(BuildContext context, int weekday) {
    final currentMeals = controller.mealsForWeekday(weekday);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Customize Day Menu',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                TextButton.icon(
                  onPressed: () {
                    controller.resetMenuForWeekday(weekday);
                    Navigator.pop(ctx);
                  },
                  icon: const Icon(Icons.clear_all),
                  label: const Text('Clear Day'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (currentMeals.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('No custom meals on this day yet.'),
                    const SizedBox(height: 10),
                    FilledButton.tonalIcon(
                      onPressed: () {
                        controller.loadSampleMenuForWeekday(weekday);
                        Navigator.pop(ctx);
                      },
                      icon: const Icon(Icons.auto_awesome_rounded),
                      label: const Text('Load Sample Uric-Acid Plan'),
                    ),
                  ],
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: currentMeals.length,
                  itemBuilder: (context, idx) {
                    final m = currentMeals[idx];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(m.title),
                      subtitle: Text(
                          '${m.slot.label} • ${m.kcal} kcal • ${m.proteinG} g'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () {
                              Navigator.pop(ctx);
                              _showMealEditorSheet(context, weekday,
                                  existing: m);
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () {
                              controller.deleteMealForWeekday(weekday, m.id);
                              Navigator.pop(ctx);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showSwapSheet(BuildContext context, int weekday, MealItem target) {
    final candidates = <MealItem>[];
    for (final dayMeals in DefaultPlanData.weeklyMealsByWeekday.values) {
      for (final m in dayMeals) {
        if (m.slot == target.slot && m.title != target.title) {
          candidates.add(m);
        }
      }
    }
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Swap ${target.slot.label}',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Pick an idea or write your own custom meal:',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            if (candidates.isNotEmpty)
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: candidates.length,
                  itemBuilder: (context, idx) {
                    final alt = candidates[idx];
                    return ListTile(
                      title: Text(alt.title),
                      subtitle:
                          Text('~${alt.kcal} kcal • ${alt.proteinG} g protein'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        controller.saveMealForWeekday(
                          weekday,
                          target.copyWith(
                            title: alt.title,
                            description: alt.description,
                            kcal: alt.kcal,
                            proteinG: alt.proteinG,
                          ),
                        );
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _showMealEditorSheet(context, weekday, existing: target);
                },
                icon: const Icon(Icons.edit),
                label: const Text('Custom Edit Meal'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMealEditorSheet(
    BuildContext context,
    int weekday, {
    MealItem? existing,
  }) {
    var slot = existing?.slot ?? MealSlot.lunch;
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final timeCtrl =
        TextEditingController(text: existing?.timeWindow ?? '1:30–2:00 PM');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final baseKcal = existing?.kcal ?? 400;
    final baseProtein = existing?.proteinG ?? 25;
    final kcalCtrl = TextEditingController(text: '$baseKcal');
    final proteinCtrl = TextEditingController(text: '$baseProtein');
    final portionCtrl =
        TextEditingController(text: existing?.portionLabel ?? '1 serving');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existing == null ? 'Add Custom Meal' : 'Edit Meal',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<MealSlot>(
                  value: slot,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Meal Slot'),
                  items: MealSlot.values
                      .map((s) =>
                          DropdownMenuItem(value: s, child: Text(s.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => slot = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleCtrl,
                  style: BalanceBiteTheme.inputTextStyle,
                  decoration: const InputDecoration(
                    labelText: 'Meal Title',
                    hintText: 'e.g. Paneer Bhurji + 2 Phulkas',
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [0.5, 1.0, 1.5, 2.0].map((mult) {
                    return ActionChip(
                      label: Text('${mult == 1.0 ? "1" : mult}× portion'),
                      onPressed: () {
                        kcalCtrl.text = '${(baseKcal * mult).round()}';
                        proteinCtrl.text = '${(baseProtein * mult).round()}';
                        portionCtrl.text = '${mult == 1.0 ? "1" : mult}× serving';
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: timeCtrl,
                        style: BalanceBiteTheme.inputTextStyle,
                        decoration:
                            const InputDecoration(labelText: 'Time Window'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: portionCtrl,
                        style: BalanceBiteTheme.inputTextStyle,
                        decoration: const InputDecoration(labelText: 'Portion'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: kcalCtrl,
                        style: BalanceBiteTheme.inputTextStyle,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'kcal'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: proteinCtrl,
                        style: BalanceBiteTheme.inputTextStyle,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Protein (g)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  style: BalanceBiteTheme.inputTextStyle,
                  maxLines: 2,
                  decoration:
                      const InputDecoration(labelText: 'Ingredients / Notes'),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      final title = titleCtrl.text.trim();
                      if (title.isEmpty) return;
                      final meal = MealItem(
                        id: existing?.id ??
                            'custom_${DateTime.now().millisecondsSinceEpoch}',
                        slot: slot,
                        timeWindow: timeCtrl.text.trim(),
                        title: title,
                        description: descCtrl.text.trim(),
                        kcal: int.tryParse(kcalCtrl.text.trim()) ?? 0,
                        proteinG: int.tryParse(proteinCtrl.text.trim()) ?? 0,
                        portionLabel: portionCtrl.text.trim().isEmpty
                            ? '1 serving'
                            : portionCtrl.text.trim(),
                      );
                      controller.saveMealForWeekday(weekday, meal);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Save Meal'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniMacroProgress extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final double progress;

  const _MiniMacroProgress({
    required this.label,
    required this.value,
    required this.color,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelSmall),
            Text(
              value,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: progress.clamp(0.0, 1.0)),
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          builder: (context, val, _) => ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: val,
              minHeight: 7,
              color: color,
              backgroundColor: color.withValues(alpha: 0.18),
            ),
          ),
        ),
      ],
    );
  }
}

class _MacroBadge extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _MacroBadge({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _HydrationView extends StatefulWidget {
  final RecompController controller;
  final DailyLog log;

  const _HydrationView({
    required this.controller,
    required this.log,
  });

  @override
  State<_HydrationView> createState() => _HydrationViewState();
}

class _HydrationViewState extends State<_HydrationView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final targetMl = widget.controller.data.profile.dailyWaterTargetMl;
    final totalMl = widget.log.totalWaterMl;
    final progress = (totalMl / targetMl.clamp(1, 10000)).clamp(0.0, 1.0);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hydroColor = BalanceBiteTheme.hydrationColor(isDark);

    var activeAssigned = false;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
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
                    AnimatedBuilder(
                      animation: _animCtrl,
                      builder: (context, _) {
                        return SizedBox(
                          width: 72,
                          height: 86,
                          child: CustomPaint(
                            painter: _LiquidDropletPainter(
                              phase: _animCtrl.value * 2 * math.pi,
                              fillFraction: progress,
                              primaryColor: hydroColor,
                              trackColor: hydroColor.withValues(alpha: 0.22),
                            ),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 18),
                                child: Text(
                                  '${(progress * 100).round()}%',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: progress > 0.45
                                            ? Colors.white
                                            : hydroColor,
                                      ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${(targetMl / 1000).toStringAsFixed(1)} L Zero-Nocturia Hydration Taper',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${(totalMl / 1000).toStringAsFixed(2)} L / ${(targetMl / 1000).toStringAsFixed(1)} L logged today',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: hydroColor,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Front-loaded before 7 PM to flush uric acid without disturbing sleep.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: BouncyTap(
                        child: FilledButton.icon(
                          onPressed: () {
                            if (totalMl < targetMl &&
                                totalMl + 250 >= targetMl) {
                              ConfettiCelebration.burst(context);
                            }
                            widget.controller.addWater(250);
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: hydroColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                          ),
                          icon: const Icon(Icons.water_drop_rounded, size: 15),
                          label: const Text('+250 ml', maxLines: 1),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: BouncyTap(
                        child: FilledButton.tonalIcon(
                          onPressed: () {
                            if (totalMl < targetMl &&
                                totalMl + 500 >= targetMl) {
                              ConfettiCelebration.burst(context);
                            }
                            widget.controller.addWater(500);
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: hydroColor.withValues(alpha: 0.18),
                            foregroundColor: hydroColor,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                          ),
                          icon: const Icon(Icons.local_drink_rounded, size: 15),
                          label: const Text('+500 ml', maxLines: 1),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    BouncyTap(
                      child: OutlinedButton(
                        onPressed: widget.log.waterEntries.isEmpty
                            ? null
                            : widget.controller.undoLastWater,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                        ),
                        child: const Text('Undo', maxLines: 1),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        ...DefaultPlanData.hydrationWindows.map((w) {
          final isDone = totalMl >= w.cumulativeMl;
          final isCurrent = !isDone && !activeAssigned;
          if (isCurrent) activeAssigned = true;

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              elevation: 0,
              color: isCurrent
                  ? hydroColor.withValues(alpha: 0.14)
                  : BalanceBiteTheme.cardColor(context),
              shape: BalanceBiteTheme.cardShape(
                context,
                accent: isCurrent || isDone ? hydroColor : null,
              ),
              child: ListTile(
                leading: AnimatedBuilder(
                  animation: _animCtrl,
                  builder: (context, _) {
                    final wave = math.sin(_animCtrl.value * 2 * math.pi);
                    final dy =
                        isCurrent ? wave * 3.0 : (isDone ? 0.0 : wave * 1.2);
                    final scale = isCurrent ? 1.0 + 0.10 * wave : 1.0;
                    final ringOpacity =
                        isCurrent ? (0.45 - 0.35 * _animCtrl.value) : 0.0;

                    return SizedBox(
                      width: 44,
                      height: 44,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (isCurrent)
                            Container(
                              width: 28 + 16 * _animCtrl.value,
                              height: 28 + 16 * _animCtrl.value,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: hydroColor.withValues(
                                      alpha: ringOpacity.clamp(0.0, 1.0)),
                                  width: 2.2,
                                ),
                              ),
                            ),
                          Transform.translate(
                            offset: Offset(0, dy),
                            child: Transform.scale(
                              scale: scale,
                              child: CircleAvatar(
                                radius: 17,
                                backgroundColor: isDone || isCurrent
                                    ? hydroColor
                                    : hydroColor.withValues(alpha: 0.14),
                                child: Icon(
                                  isDone || isCurrent
                                      ? Icons.water_drop_rounded
                                      : Icons.water_drop_outlined,
                                  size: 18,
                                  color: isDone || isCurrent
                                      ? Colors.white
                                      : hydroColor,
                                ),
                              ),
                            ),
                          ),
                          if (isDone)
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: BalanceBiteTheme.successContainer,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: BalanceBiteTheme.cardColor(context),
                                    width: 1.5,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.check,
                                  size: 12,
                                  color: BalanceBiteTheme.onSuccessContainer,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
                title: Text(
                  '${w.label} (${w.window})',
                  style: TextStyle(
                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  'Target: +${w.targetMl} ml • Cumulative: ${(w.cumulativeMl / 1000).toStringAsFixed(2)} L',
                ),
                trailing: isCurrent
                    ? Chip(
                        label: const Text('Next'),
                        visualDensity: VisualDensity.compact,
                        backgroundColor: hydroColor,
                        labelStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : null,
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _LiquidDropletPainter extends CustomPainter {
  final double phase;
  final double fillFraction;
  final Color primaryColor;
  final Color trackColor;

  _LiquidDropletPainter({
    required this.phase,
    required this.fillFraction,
    required this.primaryColor,
    required this.trackColor,
  });

  Path _dropletPath(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(w * 0.5, h * 0.04)
      ..cubicTo(
        w * 0.86,
        h * 0.44,
        w * 0.96,
        h * 0.72,
        w * 0.5,
        h * 0.96,
      )
      ..cubicTo(
        w * 0.04,
        h * 0.72,
        w * 0.14,
        h * 0.44,
        w * 0.5,
        h * 0.04,
      )
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _dropletPath(size);
    canvas.drawPath(path, Paint()..color = trackColor);

    canvas.save();
    canvas.clipPath(path);

    if (fillFraction > 0.01) {
      final baseTop = size.height * (1.0 - fillFraction.clamp(0.10, 1.0));
      final wavePath = Path()..moveTo(0, size.height);
      for (double x = 0; x <= size.width; x += 2) {
        final y =
            baseTop + math.sin((x / size.width) * 2 * math.pi + phase) * 3.8;
        wavePath.lineTo(x, y);
      }
      wavePath.lineTo(size.width, size.height);
      wavePath.close();

      canvas.drawPath(wavePath, Paint()..color = primaryColor);

      final bubbleY = size.height -
          ((phase / (2 * math.pi)) * size.height * fillFraction)
              .clamp(6.0, size.height * 0.85);
      canvas.drawCircle(
        Offset(size.width * 0.36, bubbleY),
        2.5,
        Paint()..color = Colors.white.withValues(alpha: 0.55),
      );
      canvas.drawCircle(
        Offset(size.width * 0.62, (bubbleY + 12).clamp(16.0, size.height - 8)),
        1.8,
        Paint()..color = Colors.white.withValues(alpha: 0.4),
      );
    }

    canvas.restore();

    canvas.drawPath(
      path,
      Paint()
        ..color = primaryColor.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
  }

  @override
  bool shouldRepaint(covariant _LiquidDropletPainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.fillFraction != fillFraction ||
        oldDelegate.primaryColor != primaryColor;
  }
}

class _KitchenGuideView extends StatefulWidget {
  final RecompController controller;

  const _KitchenGuideView({required this.controller});

  @override
  State<_KitchenGuideView> createState() => _KitchenGuideViewState();
}

class _KitchenGuideViewState extends State<_KitchenGuideView> {
  KitchenTier? _filterTier;

  Color _tierColor(KitchenTier tier) {
    switch (tier) {
      case KitchenTier.eatFreely:
        return const Color(0xFF10B981);
      case KitchenTier.moderate:
        return const Color(0xFFF59E0B);
      case KitchenTier.avoid:
        return const Color(0xFFEF4444);
    }
  }

  void _showItemEditor(BuildContext context, {KitchenGuideItem? existing}) {
    var tier = existing?.tier ?? KitchenTier.eatFreely;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final noteCtrl = TextEditingController(text: existing?.note ?? '');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                existing == null ? 'Add Kitchen Guide Item' : 'Edit Food Guide',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<KitchenTier>(
                value: tier,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Category'),
                items: KitchenTier.values
                    .map((t) =>
                        DropdownMenuItem(value: t, child: Text(t.label)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModalState(() => tier = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameCtrl,
                style: BalanceBiteTheme.inputTextStyle,
                decoration: const InputDecoration(
                  labelText: 'Food / Ingredient',
                  hintText: 'e.g. Bottle Gourd (Lauki)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteCtrl,
                style: BalanceBiteTheme.inputTextStyle,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Portion / Uric-Acid Guidance',
                  hintText: 'e.g. Low purine, great for hydration',
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) return;
                    final item = KitchenGuideItem(
                      id: existing?.effectiveId ??
                          'kg_${DateTime.now().millisecondsSinceEpoch}',
                      name: name,
                      tier: tier,
                      note: noteCtrl.text.trim().isEmpty
                          ? tier.label
                          : noteCtrl.text.trim(),
                    );
                    widget.controller.saveKitchenGuideItem(item);
                    Navigator.pop(ctx);
                  },
                  child: const Text('Save Item'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allItems = widget.controller.kitchenGuideItems;
    final items = _filterTier == null
        ? allItems
        : allItems.where((i) => i.tier == _filterTier).toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final calColor = BalanceBiteTheme.caloriesColor(isDark);

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Card(
          elevation: 0,
          color: BalanceBiteTheme.cardColor(context),
          shape: BalanceBiteTheme.cardShape(context, accent: calColor),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Uric-Acid Kitchen Guide',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: calColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                      ),
                      onPressed: () => _showItemEditor(context),
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('Add Food'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _filterTier == null,
                      onSelected: (_) => setState(() => _filterTier = null),
                    ),
                    ...KitchenTier.values.map((t) {
                      final color = _tierColor(t);
                      return ChoiceChip(
                        label: Text(t.label),
                        selected: _filterTier == t,
                        selectedColor: color.withValues(alpha: 0.22),
                        onSelected: (_) => setState(() => _filterTier = t),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () =>
                          widget.controller.resetKitchenGuideToDefault(),
                      icon: const Icon(Icons.restore_rounded, size: 16),
                      label: const Text('Reset Default'),
                    ),
                    TextButton.icon(
                      onPressed: () => widget.controller.clearKitchenGuide(),
                      icon: const Icon(Icons.clear_all_rounded, size: 16),
                      label: const Text('Clear All'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          Card(
            elevation: 0,
            color: BalanceBiteTheme.cardColor(context),
            shape: BalanceBiteTheme.cardShape(context),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text('No foods in this kitchen guide view yet.'),
                  const SizedBox(height: 10),
                  FilledButton.tonalIcon(
                    onPressed: () => _showItemEditor(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add Custom Food Item'),
                  ),
                ],
              ),
            ),
          )
        else
          ...List.generate(items.length, (index) {
            final item = items[index];
            final badgeColor = _tierColor(item.tier);
            return StaggeredEntrance(
              index: index,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  elevation: 0,
                  color: BalanceBiteTheme.cardColor(context),
                  shape:
                      BalanceBiteTheme.cardShape(context, accent: badgeColor),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: badgeColor.withValues(alpha: 0.18),
                      child: Icon(Icons.restaurant_rounded, color: badgeColor),
                    ),
                    title: Text(
                      item.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text('${item.tier.label} — ${item.note}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit food',
                          icon: const Icon(Icons.edit_rounded, size: 18),
                          onPressed: () =>
                              _showItemEditor(context, existing: item),
                        ),
                        IconButton(
                          tooltip: 'Delete food',
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 18, color: Colors.redAccent),
                          onPressed: () => widget.controller
                              .deleteKitchenGuideItem(item.effectiveId),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}
