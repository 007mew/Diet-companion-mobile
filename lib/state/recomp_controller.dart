import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/default_plan_data.dart';
import '../models/recomp_models.dart';

class RecompController extends ChangeNotifier {
  static const String _storageKey = 'recomp_mobile_state_v1';

  RecompAppData _data = const RecompAppData();
  bool _loaded = false;
  DateTime _selectedDate = DateTime.now();

  RecompAppData get data => _data;
  bool get isLoaded => _loaded;
  DateTime get selectedDate => _selectedDate;

  String get selectedDateKey => formatDate(_selectedDate);

  static String formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  DailyLog get currentDayLog {
    return _data.dailyLogs[selectedDateKey] ??
        DailyLog(date: selectedDateKey, caffeineCutoffDone: true);
  }

  List<MealItem> mealsForWeekday(int weekday) {
    return _data.customMealsByWeekday[weekday] ??
        DefaultPlanData.mealsForWeekday(weekday);
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        _data = RecompAppData.decode(raw);
      } catch (_) {
        _data = const RecompAppData();
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, _data.encode());
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = DateTime(date.year, date.month, date.day);
    notifyListeners();
  }

  void _updateTodayLog(DailyLog Function(DailyLog current) updater) {
    final updated = updater(currentDayLog);
    final nextLogs = Map<String, DailyLog>.from(_data.dailyLogs);
    nextLogs[selectedDateKey] = updated;
    _data = _data.copyWith(dailyLogs: nextLogs);
    notifyListeners();
    _save();
  }

  void toggleMeal(String mealId) {
    _updateTodayLog((log) {
      final list = List<String>.from(log.completedMealIds);
      if (list.contains(mealId)) {
        list.remove(mealId);
      } else {
        list.add(mealId);
      }
      return log.copyWith(completedMealIds: list);
    });
  }

  void saveMealForWeekday(int weekday, MealItem meal) {
    final current = List<MealItem>.from(mealsForWeekday(weekday));
    final idx = current.indexWhere((m) => m.id == meal.id);
    if (idx >= 0) {
      current[idx] = meal;
    } else {
      current.add(meal);
    }
    final nextMap =
        Map<int, List<MealItem>>.from(_data.customMealsByWeekday);
    nextMap[weekday] = current;
    _data = _data.copyWith(customMealsByWeekday: nextMap);
    notifyListeners();
    _save();
  }

  void deleteMealForWeekday(int weekday, String mealId) {
    final current = List<MealItem>.from(mealsForWeekday(weekday))
      ..removeWhere((m) => m.id == mealId);
    final nextMap =
        Map<int, List<MealItem>>.from(_data.customMealsByWeekday);
    nextMap[weekday] = current;
    _data = _data.copyWith(customMealsByWeekday: nextMap);
    notifyListeners();
    _save();
  }

  void resetMenuForWeekday(int weekday) {
    final nextMap =
        Map<int, List<MealItem>>.from(_data.customMealsByWeekday)
          ..remove(weekday);
    _data = _data.copyWith(customMealsByWeekday: nextMap);
    notifyListeners();
    _save();
  }

  void addWater(int amountMl) {
    final now = DateTime.now();
    final hhmm =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    _updateTodayLog((log) {
      final entries = List<WaterLogEntry>.from(log.waterEntries)
        ..add(WaterLogEntry(timeHhmm: hhmm, amountMl: amountMl));
      return log.copyWith(waterEntries: entries);
    });
  }

  void undoLastWater() {
    _updateTodayLog((log) {
      if (log.waterEntries.isEmpty) return log;
      final entries = List<WaterLogEntry>.from(log.waterEntries)..removeLast();
      return log.copyWith(waterEntries: entries);
    });
  }

  void addSteps(int delta) {
    _updateTodayLog((log) {
      final next = (log.steps + delta).clamp(0, 100000);
      return log.copyWith(steps: next);
    });
  }

  void setSteps(int steps) {
    _updateTodayLog((log) => log.copyWith(steps: steps.clamp(0, 100000)));
  }

  void togglePostLunchWalk() {
    _updateTodayLog(
        (log) => log.copyWith(postLunchWalkDone: !log.postLunchWalkDone));
  }

  void togglePostDinnerWalk() {
    _updateTodayLog(
        (log) => log.copyWith(postDinnerWalkDone: !log.postDinnerWalkDone));
  }

  void toggleStrengthDone() {
    _updateTodayLog((log) => log.copyWith(strengthDone: !log.strengthDone));
  }

  void toggleExerciseSet(String exerciseId, int setNumber) {
    _updateTodayLog((log) {
      final map = Map<String, ExerciseLogEntry>.from(log.exerciseLogs);
      final current = map[exerciseId] ?? const ExerciseLogEntry();
      final sets = List<int>.from(current.completedSets);
      if (sets.contains(setNumber)) {
        sets.remove(setNumber);
      } else {
        sets.add(setNumber);
        sets.sort();
      }
      map[exerciseId] = current.copyWith(completedSets: sets);
      return log.copyWith(exerciseLogs: map);
    });
  }

  void logExerciseLoadReps(
    String exerciseId, {
    required double loadKg,
    required int reps,
  }) {
    _updateTodayLog((log) {
      final map = Map<String, ExerciseLogEntry>.from(log.exerciseLogs);
      final current = map[exerciseId] ?? const ExerciseLogEntry();
      map[exerciseId] = current.copyWith(loadKg: loadKg, reps: reps);
      return log.copyWith(exerciseLogs: map);
    });
  }

  void addCardioEntry(CardioLogEntry entry) {
    _updateTodayLog((log) {
      final next = List<CardioLogEntry>.from(log.cardioLogs)..add(entry);
      return log.copyWith(cardioLogs: next);
    });
  }

  void removeCardioEntry(String entryId) {
    _updateTodayLog((log) {
      final next = List<CardioLogEntry>.from(log.cardioLogs)
        ..removeWhere((e) => e.id == entryId);
      return log.copyWith(cardioLogs: next);
    });
  }

  void toggleMorningSunlight() {
    _updateTodayLog(
        (log) => log.copyWith(morningSunlightDone: !log.morningSunlightDone));
  }

  void toggleCaffeineCutoff() {
    _updateTodayLog(
        (log) => log.copyWith(caffeineCutoffDone: !log.caffeineCutoffDone));
  }

  void toggleWindDownStep(String stepId) {
    _updateTodayLog((log) {
      final list = List<String>.from(log.windDownCheckedIds);
      if (list.contains(stepId)) {
        list.remove(stepId);
      } else {
        list.add(stepId);
      }
      return log.copyWith(windDownCheckedIds: list);
    });
  }

  void updateSleepMetrics({double? sleepHours, int? morningEnergy}) {
    _updateTodayLog((log) => log.copyWith(
          sleepHours: sleepHours ?? log.sleepHours,
          morningEnergy: morningEnergy ?? log.morningEnergy,
        ));
  }

  void updateJointComfort(String comfort) {
    _updateTodayLog((log) => log.copyWith(jointComfort: comfort));
  }

  void setWorkoutPhase(WorkoutPhase phase) {
    _data = _data.copyWith(activePhase: phase);
    notifyListeners();
    _save();
  }

  void toggleJointFlareMode() {
    _data = _data.copyWith(jointFlareMode: !_data.jointFlareMode);
    notifyListeners();
    _save();
  }

  void toggleDarkMode() {
    _data = _data.copyWith(darkMode: !_data.darkMode);
    notifyListeners();
    _save();
  }

  void updateProfile(
    UserProfile profile, {
    double? currentWeightKg,
  }) {
    _data = _data.copyWith(profile: profile);
    if (currentWeightKg != null) {
      final nextBio = List<BiometricEntry>.from(_data.biometrics);
      final idx = nextBio.indexWhere((e) => e.date == selectedDateKey);
      if (idx >= 0) {
        final existing = nextBio[idx];
        nextBio[idx] = BiometricEntry(
          date: existing.date,
          weightKg: currentWeightKg,
          waistCm: existing.waistCm,
          uricAcidMgDl: existing.uricAcidMgDl,
        );
      } else {
        nextBio.add(BiometricEntry(
          date: selectedDateKey,
          weightKg: currentWeightKg,
        ));
        nextBio.sort((a, b) => a.date.compareTo(b.date));
      }
      _data = _data.copyWith(
        profile: profile.copyWith(startWeightKg: currentWeightKg),
        biometrics: nextBio,
      );
    }
    notifyListeners();
    _save();
  }

  void addBiometricEntry({
    double? weightKg,
    double? waistCm,
    double? uricAcidMgDl,
  }) {
    final next = List<BiometricEntry>.from(_data.biometrics)
      ..removeWhere((e) => e.date == selectedDateKey)
      ..add(BiometricEntry(
        date: selectedDateKey,
        weightKg: weightKg,
        waistCm: waistCm,
        uricAcidMgDl: uricAcidMgDl,
      ));
    next.sort((a, b) => a.date.compareTo(b.date));
    _data = _data.copyWith(biometrics: next);
    notifyListeners();
    _save();
  }

  Future<void> resetAllData() async {
    _data = const RecompAppData();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
