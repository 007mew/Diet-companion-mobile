import 'package:flutter/material.dart';
import '../data/default_plan_data.dart';
import '../models/recomp_models.dart';
import '../state/recomp_controller.dart';
import '../theme/balance_bite_theme.dart';

class DietTab extends StatelessWidget {
  final RecompController controller;

  const DietTab({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final weekday = controller.selectedDate.weekday;
    final log = controller.currentDayLog;
    final meals = controller.mealsForWeekday(weekday);
    final completedCount =
        meals.where((m) => log.completedMealIds.contains(m.id)).length;
    final cs = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Meals'),
              Tab(text: 'Hydration'),
              Tab(text: 'Kitchen Guide'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    Card(
                      elevation: 0,
                      color: BalanceBiteTheme.cardColor(context),
                      shape: BalanceBiteTheme.cardShape(context),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Indian Eggetarian Plan',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                                fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Low-purine • Vitamin-C paired',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: BalanceBiteTheme.successContainer,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '$completedCount/${meals.length} checked',
                                    style: const TextStyle(
                                      color:
                                          BalanceBiteTheme.onSuccessContainer,
                                      fontWeight: FontWeight.w600,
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
                                  child: FilledButton.tonalIcon(
                                    onPressed: () => _showCustomizeMenuSheet(
                                        context, weekday),
                                    icon: const Icon(Icons.edit_calendar,
                                        size: 18),
                                    label: const Text('Customize Menu'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FilledButton.icon(
                                  onPressed: () =>
                                      _showMealEditorSheet(context, weekday),
                                  icon: const Icon(Icons.add, size: 18),
                                  label: const Text('Add Meal'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...meals.map((meal) {
                      final done = log.completedMealIds.contains(meal.id);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          elevation: 0,
                          color: BalanceBiteTheme.cardColor(context),
                          shape: BalanceBiteTheme.cardShape(context),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Checkbox(
                                  value: done,
                                  onChanged: (_) =>
                                      controller.toggleMeal(meal.id),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${meal.slot.label} • ${meal.timeWindow}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelMedium
                                                  ?.copyWith(color: cs.primary),
                                            ),
                                          ),
                                          ActionChip(
                                            avatar: const Icon(Icons.swap_horiz,
                                                size: 16),
                                            label: const Text('Swap'),
                                            visualDensity:
                                                VisualDensity.compact,
                                            onPressed: () => _showSwapSheet(
                                                context, weekday, meal),
                                          ),
                                          IconButton(
                                            tooltip: 'Edit meal',
                                            icon: const Icon(
                                                Icons.edit_outlined,
                                                size: 18),
                                            visualDensity:
                                                VisualDensity.compact,
                                            onPressed: () =>
                                                _showMealEditorSheet(
                                              context,
                                              weekday,
                                              existing: meal,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        meal.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                                fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        meal.description,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '~${meal.kcal} kcal • ${meal.proteinG} g protein',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium,
                                          ),
                                          InkWell(
                                            onTap: () => _showMealEditorSheet(
                                              context,
                                              weekday,
                                              existing: meal,
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(Icons.tune,
                                                    size: 14,
                                                    color: cs.primary),
                                                const SizedBox(width: 4),
                                                Text(
                                                  meal.portionLabel,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                          color: cs.primary),
                                                ),
                                              ],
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
                      );
                    }),
                  ],
                ),
                ListView(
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
                            Text(
                              '4.0 L Zero-Nocturia Hydration Taper',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Logged today: ${log.totalWaterMl} ml / ${controller.data.profile.dailyWaterTargetMl} ml',
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              children: [
                                FilledButton(
                                  onPressed: () => controller.addWater(250),
                                  child: const Text('+250 ml'),
                                ),
                                FilledButton.tonal(
                                  onPressed: () => controller.addWater(500),
                                  child: const Text('+500 ml'),
                                ),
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
                    const SizedBox(height: 8),
                    ...DefaultPlanData.hydrationWindows.map(
                      (w) => Card(
                        elevation: 0,
                        color: BalanceBiteTheme.cardColor(context),
                        shape: BalanceBiteTheme.cardShape(context),
                        child: ListTile(
                          leading: Icon(
                            log.totalWaterMl >= w.cumulativeMl
                                ? Icons.check_circle
                                : Icons.water_drop_outlined,
                            color: cs.primary,
                          ),
                          title: Text('${w.label} (${w.window})'),
                          subtitle: Text(
                              'Target: +${w.targetMl} ml • Cumulative: ${(w.cumulativeMl / 1000).toStringAsFixed(2)} L'),
                        ),
                      ),
                    ),
                  ],
                ),
                ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: DefaultPlanData.kitchenGuide.length,
                  itemBuilder: (context, index) {
                    final item = DefaultPlanData.kitchenGuide[index];
                    final Color badgeColor;
                    switch (item.tier) {
                      case KitchenTier.eatFreely:
                        badgeColor = Colors.green;
                      case KitchenTier.moderate:
                        badgeColor = Colors.amber;
                      case KitchenTier.avoid:
                        badgeColor = Colors.redAccent;
                    }
                    return Card(
                      elevation: 0,
                      color: BalanceBiteTheme.cardColor(context),
                      shape: BalanceBiteTheme.cardShape(context),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: badgeColor.withOpacity(0.18),
                          child: Icon(Icons.restaurant, color: badgeColor),
                        ),
                        title: Text(item.name),
                        subtitle: Text('${item.tier.label} — ${item.note}'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCustomizeMenuSheet(BuildContext context, int weekday) {
    final meals = controller.mealsForWeekday(weekday);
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
                  icon: const Icon(Icons.restore),
                  label: const Text('Reset Default'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: meals.length,
                itemBuilder: (context, idx) {
                  final m = meals[idx];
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
                            _showMealEditorSheet(context, weekday, existing: m);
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
              'Pick a low-purine alternative or write your own:',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            if (candidates.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('No preset swaps for this fixed slot — use Custom Edit below.'),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: candidates.length,
                  itemBuilder: (context, idx) {
                    final alt = candidates[idx];
                    return ListTile(
                      title: Text(alt.title),
                      subtitle: Text('~${alt.kcal} kcal • ${alt.proteinG} g protein'),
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
    final kcalCtrl =
        TextEditingController(text: '${existing?.kcal ?? 400}');
    final proteinCtrl =
        TextEditingController(text: '${existing?.proteinG ?? 25}');
    final portionCtrl = TextEditingController(
        text: existing?.portionLabel ?? '1 serving');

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
                  decoration: const InputDecoration(labelText: 'Meal Title'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: timeCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Time Window'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: portionCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Portion'),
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
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'kcal'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: proteinCtrl,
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
