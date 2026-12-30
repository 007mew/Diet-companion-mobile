import 'dart:async';
import 'package:flutter/material.dart';
import '../data/default_plan_data.dart';
import '../models/recomp_models.dart';
import '../state/recomp_controller.dart';
import '../theme/balance_bite_theme.dart';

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

  final _activityNameCtrl = TextEditingController(text: 'Outdoor Walk');
  final _durationCtrl = TextEditingController(text: '35');
  final _distanceCtrl = TextEditingController(text: '2.8');
  final _paceCtrl = TextEditingController(text: 'Brisk • 0% incline');

  final Map<String, TextEditingController> _loadCtrls = {};
  final Map<String, TextEditingController> _repsCtrls = {};

  @override
  void dispose() {
    _timer?.cancel();
    _activityNameCtrl.dispose();
    _durationCtrl.dispose();
    _distanceCtrl.dispose();
    _paceCtrl.dispose();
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

  void _saveCardio() {
    final name = _activityNameCtrl.text.trim();
    final dur = int.tryParse(_durationCtrl.text.trim()) ?? 0;
    final dist = double.tryParse(_distanceCtrl.text.trim()) ?? 0.0;
    if (name.isEmpty || dur <= 0) return;
    widget.controller.addCardioEntry(
      CardioLogEntry(
        id: 'cardio_${DateTime.now().millisecondsSinceEpoch}',
        activityName: name,
        durationMin: dur,
        distanceKm: dist,
        paceOrIncline: _paceCtrl.text.trim(),
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Logged $name ($dur min)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.controller.data;
    final log = widget.controller.currentDayLog;
    final exercises = DefaultPlanData.exercisesForPhase(data.activePhase);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.all(16),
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
                Text('Training Phase',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                DropdownButtonFormField<WorkoutPhase>(
                  value: data.activePhase,
                  decoration: const InputDecoration(isDense: true),
                  items: WorkoutPhase.values
                      .map((p) => DropdownMenuItem(
                            value: p,
                            child: Text(p.label),
                          ))
                      .toList(),
                  onChanged: (p) {
                    if (p != null) widget.controller.setWorkoutPhase(p);
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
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
        if (_remainingSeconds > 0) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: cs.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _activeTimerLabel,
                        style: TextStyle(color: cs.onPrimary.withOpacity(0.9)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${(_remainingSeconds ~/ 60).toString().padLeft(2, '0')}:${(_remainingSeconds % 60).toString().padLeft(2, '0')} remaining',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                              color: cs.onPrimary,
                              fontWeight: FontWeight.w700,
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
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonalIcon(
              onPressed: () => _startTimer('5-Min Warm-Up', 300),
              icon: const Icon(Icons.play_arrow),
              label: const Text('5m Warm-Up'),
            ),
            FilledButton.tonalIcon(
              onPressed: () => _startTimer('5-Min Cool-Down', 300),
              icon: const Icon(Icons.self_improvement),
              label: const Text('5m Cool-Down'),
            ),
            FilterChip(
              label: const Text('Strength Session Complete'),
              selected: log.strengthDone,
              onSelected: (_) => widget.controller.toggleStrengthDone(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...exercises.map((ex) {
          final showAlt = data.jointFlareMode && ex.jointSafeAltAvailable;
          final entry = log.exerciseLogs[ex.id] ?? const ExerciseLogEntry();
          final loadCtrl = _loadControllerFor(ex.id, entry.loadKg);
          final repsCtrl = _repsControllerFor(ex.id, entry.reps);

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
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
                        FilledButton.icon(
                          onPressed: () => _startTimer(
                              'Rest: ${ex.name}', ex.restSeconds),
                          icon: const Icon(Icons.timer_outlined, size: 16),
                          label: const Text('Start Rest'),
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
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Reps',
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.tonal(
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
          );
        }),
        const SizedBox(height: 4),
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
                    Icon(Icons.directions_walk, color: cs.primary),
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
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _activityNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Activity (Walk, Treadmill, Cycling...)',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _durationCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Duration (min)',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _distanceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Distance (km)',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _paceCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Incline / Pace / Notes',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _saveCardio,
                    icon: const Icon(Icons.add),
                    label: const Text('Save Walk & Cardio'),
                  ),
                ),
                if (log.cardioLogs.isNotEmpty) ...[
                  const Divider(height: 20),
                  ...log.cardioLogs.map(
                    (c) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                          '${c.activityName} • ${c.durationMin} min • ${c.distanceKm.toStringAsFixed(1)} km'),
                      subtitle:
                          c.paceOrIncline.isEmpty ? null : Text(c.paceOrIncline),
                      trailing: IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () =>
                            widget.controller.removeCardioEntry(c.id),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
