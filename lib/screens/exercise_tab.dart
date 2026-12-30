import 'dart:async';
import 'package:flutter/material.dart';
import '../data/default_plan_data.dart';
import '../models/recomp_models.dart';
import '../state/recomp_controller.dart';
import '../theme/balance_bite_theme.dart';
import '../widgets/cinematic_motion.dart';

class ExerciseTab extends StatefulWidget {
  final RecompController controller;

  const ExerciseTab({super.key, required this.controller});

  @override
  State<ExerciseTab> createState() => _ExerciseTabState();
}

class _ExerciseTabState extends State<ExerciseTab> {
  Timer? _timer;
  int _remainingSeconds = 0;
  String _activeTimerLabel = '';

  final _durationCtrl = TextEditingController();
  final _distanceCtrl = TextEditingController();
  final _inclineCtrl = TextEditingController();

  final Map<String, TextEditingController> _loadCtrls = {};
  final Map<String, TextEditingController> _repsCtrls = {};

  @override
  void dispose() {
    _timer?.cancel();
    _durationCtrl.dispose();
    _distanceCtrl.dispose();
    _inclineCtrl.dispose();
    for (final c in _loadCtrls.values) {
      c.dispose();
    }
    for (final c in _repsCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _loadControllerFor(String id, double initial) {
    return _loadCtrls.putIfAbsent(
      id,
      () => TextEditingController(
        text: initial > 0 ? initial.toStringAsFixed(0) : '',
      ),
    );
  }

  TextEditingController _repsControllerFor(String id, int initial) {
    return _repsCtrls.putIfAbsent(
      id,
      () => TextEditingController(text: '$initial'),
    );
  }

  void _startTimer(String label, int seconds) {
    _timer?.cancel();
    setState(() {
      _activeTimerLabel = label;
      _remainingSeconds = seconds;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remainingSeconds <= 1) {
        t.cancel();
        if (mounted) {
          setState(() => _remainingSeconds = 0);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Timer complete: $label')),
          );
        }
      } else if (mounted) {
        setState(() => _remainingSeconds -= 1);
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      _remainingSeconds = 0;
      _activeTimerLabel = '';
    });
  }

  void _saveWalkAndCardio({String activityName = 'Outdoor Walk'}) {
    final dur = int.tryParse(_durationCtrl.text.trim()) ?? 0;
    final dist = double.tryParse(_distanceCtrl.text.trim()) ?? 0.0;
    if (dur <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter duration in minutes to log')),
      );
      return;
    }
    widget.controller.addCardioEntry(
      CardioLogEntry(
        id: 'cardio_${DateTime.now().millisecondsSinceEpoch}',
        activityName: activityName,
        durationMin: dur,
        distanceKm: dist,
        paceOrIncline: _inclineCtrl.text.trim(),
      ),
    );
    _durationCtrl.clear();
    _distanceCtrl.clear();
    _inclineCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Logged $activityName • $dur min')),
    );
  }

  void _showCustomActivitySheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final durCtrl = TextEditingController(text: _durationCtrl.text);
    final distCtrl = TextEditingController(text: _distanceCtrl.text);
    final paceCtrl = TextEditingController(text: _inclineCtrl.text);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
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
            Text('Log Activity', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              children: ['Outdoor Walk', 'Treadmill', 'Cycling', 'Mobility']
                  .map((preset) => ActionChip(
                        label: Text(preset),
                        onPressed: () => nameCtrl.text = preset,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: nameCtrl,
              style: BalanceBiteTheme.inputTextStyle,
              decoration: const InputDecoration(
                labelText: 'Activity Name',
                hintText: 'e.g. Treadmill Walk',
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: durCtrl,
                    style: BalanceBiteTheme.inputTextStyle,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Duration (min)',
                      hintText: '35',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: distCtrl,
                    style: BalanceBiteTheme.inputTextStyle,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Distance (km)',
                      hintText: '2.8',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: paceCtrl,
              style: BalanceBiteTheme.inputTextStyle,
              decoration: const InputDecoration(
                labelText: 'Incline / Pace / Notes',
                hintText: 'e.g. 3.0% incline',
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  final name = nameCtrl.text.trim();
                  final dur = int.tryParse(durCtrl.text.trim()) ?? 0;
                  final dist = double.tryParse(distCtrl.text.trim()) ?? 0.0;
                  if (name.isEmpty || dur <= 0) return;
                  widget.controller.addCardioEntry(
                    CardioLogEntry(
                      id: 'cardio_${DateTime.now().millisecondsSinceEpoch}',
                      activityName: name,
                      durationMin: dur,
                      distanceKm: dist,
                      paceOrIncline: paceCtrl.text.trim(),
                    ),
                  );
                  Navigator.pop(ctx);
                },
                child: const Text('Save Activity'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.controller.data;
    final log = widget.controller.currentDayLog;
    final exercises = DefaultPlanData.exercisesForPhase(data.activePhase);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final moveColor = BalanceBiteTheme.movementColor(isDark);
    final hydroColor = BalanceBiteTheme.hydrationColor(isDark);
    final calColor = BalanceBiteTheme.caloriesColor(isDark);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        StaggeredEntrance(
          index: 0,
          child: Card(
            elevation: 0,
            color: BalanceBiteTheme.cardColor(context),
            shape: BalanceBiteTheme.cardShape(context, accent: hydroColor),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Training Phase',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<WorkoutPhase>(
                    value: data.activePhase,
                    isExpanded: true,
                    decoration: const InputDecoration(isDense: true),
                    selectedItemBuilder: (context) => WorkoutPhase.values
                        .map((p) => Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                p.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ))
                        .toList(),
                    items: WorkoutPhase.values
                        .map((p) => DropdownMenuItem(
                              value: p,
                              child: Text(
                                p.label,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ))
                        .toList(),
                    onChanged: (p) {
                      if (p != null) widget.controller.setWorkoutPhase(p);
                    },
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: calColor,
                    title: const Text('Joint-Flare Protection Mode'),
                    subtitle: const Text(
                        'Shows joint-safe swaps for lower-body / knee stress'),
                    value: data.jointFlareMode,
                    onChanged: (_) => widget.controller.toggleJointFlareMode(),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_remainingSeconds > 0) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [hydroColor, moveColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _activeTimerLabel,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${(_remainingSeconds ~/ 60).toString().padLeft(2, '0')}:${(_remainingSeconds % 60).toString().padLeft(2, '0')} remaining',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonal(
                  onPressed: _stopTimer,
                  child: const Text('Stop'),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        StaggeredEntrance(
          index: 1,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              BouncyTap(
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: calColor.withValues(alpha: 0.16),
                    foregroundColor: calColor,
                  ),
                  onPressed: () => _startTimer('5-Min Warm-Up', 300),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('5m Warm-Up'),
                ),
              ),
              BouncyTap(
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: hydroColor.withValues(alpha: 0.16),
                    foregroundColor: hydroColor,
                  ),
                  onPressed: () => _startTimer('5-Min Cool-Down', 300),
                  icon: const Icon(Icons.self_improvement_rounded),
                  label: const Text('5m Cool-Down'),
                ),
              ),
              BouncyTap(
                child: FilterChip(
                  label: const Text('Strength Session Complete'),
                  selected: log.strengthDone,
                  selectedColor: moveColor.withValues(alpha: 0.22),
                  onSelected: (_) {
                    if (!log.strengthDone) {
                      ConfettiCelebration.burst(context);
                    }
                    widget.controller.toggleStrengthDone();
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...exercises.asMap().entries.map((exEntry) {
          final exIdx = exEntry.key;
          final ex = exEntry.value;
          final showAlt = data.jointFlareMode && ex.jointSafeAltAvailable;
          final entry = log.exerciseLogs[ex.id] ?? const ExerciseLogEntry();
          final loadCtrl = _loadControllerFor(ex.id, entry.loadKg);
          final repsCtrl = _repsControllerFor(ex.id, entry.reps);

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: StaggeredEntrance(
              index: exIdx + 2,
              child: Card(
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ex.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                '${ex.setsReps} • ${ex.restLabel}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        BouncyTap(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: hydroColor,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () =>
                                _startTimer('Rest: ${ex.name}', ex.restSeconds),
                            icon: const Icon(Icons.timer_outlined, size: 16),
                            label: const Text('Start Rest'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        for (var setNo = 1; setNo <= 3; setNo++)
                          FilterChip(
                            label: Text('S$setNo'),
                            selected: entry.completedSets.contains(setNo),
                            selectedColor: moveColor.withValues(alpha: 0.25),
                            onSelected: (_) => widget.controller
                                .toggleExerciseSet(ex.id, setNo),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: loadCtrl,
                            style: BalanceBiteTheme.inputTextStyle,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Load (kg)',
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: repsCtrl,
                            style: BalanceBiteTheme.inputTextStyle,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Reps',
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        BouncyTap(
                          child: FilledButton.tonal(
                            style: FilledButton.styleFrom(
                              backgroundColor: moveColor.withValues(alpha: 0.18),
                              foregroundColor: moveColor,
                            ),
                            onPressed: () {
                              final load =
                                  double.tryParse(loadCtrl.text.trim()) ?? 0.0;
                              final reps =
                                  int.tryParse(repsCtrl.text.trim()) ?? 10;
                              widget.controller.logExerciseLoadReps(
                                ex.id,
                                loadKg: load,
                                reps: reps,
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(
                                        'Logged ${ex.name}: ${load.toStringAsFixed(0)} kg × $reps reps')),
                              );
                            },
                            child: const Text('Log Set'),
                          ),
                        ),
                      ],
                    ),
                    if (showAlt) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark
                              ? BalanceBiteTheme.darkWarningContainer
                              : BalanceBiteTheme.warningContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Joint-Safe Flare Swap: ${ex.flareAlt}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? BalanceBiteTheme.darkOnWarningContainer
                                : BalanceBiteTheme.onWarningContainer,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            ),
          );
        }),
        const SizedBox(height: 4),
        StaggeredEntrance(
          index: exercises.length + 2,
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
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: moveColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.directions_walk_rounded,
                          color: moveColor, size: 18),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Daily Cardio & Activity Log',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _showCustomActivitySheet(context),
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('Log Activity'),
                      style: FilledButton.styleFrom(
                        backgroundColor: moveColor.withValues(alpha: 0.18),
                        foregroundColor: moveColor,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _durationCtrl,
                        style: BalanceBiteTheme.inputTextStyle,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Duration',
                          hintText: '35',
                          helperText: 'min',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _distanceCtrl,
                        style: BalanceBiteTheme.inputTextStyle,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Distance',
                          hintText: '2.8',
                          helperText: 'km',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _inclineCtrl,
                        style: BalanceBiteTheme.inputTextStyle,
                        decoration: const InputDecoration(
                          labelText: 'Incline',
                          hintText: '3.0%',
                          helperText: 'or pace',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                BouncyTap(
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: moveColor,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _saveWalkAndCardio(),
                      child: const Text('Save Walk & Cardio'),
                    ),
                  ),
                ),
                if (log.cardioLogs.isNotEmpty) ...[
                  const Divider(height: 22),
                  ...log.cardioLogs.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Logged today • ${c.activityName} • ${c.durationMin} min • ${c.distanceKm.toStringAsFixed(1)} km${c.paceOrIncline.isNotEmpty ? " (${c.paceOrIncline})" : ""}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: BalanceBiteTheme.successContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Done',
                              style: TextStyle(
                                color: BalanceBiteTheme.onSuccessContainer,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove entry',
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 28,
                              minHeight: 28,
                            ),
                            icon: const Icon(Icons.close, size: 16),
                            onPressed: () =>
                                widget.controller.removeCardioEntry(c.id),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        ),
      ],
    );
  }
}
