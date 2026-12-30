import 'dart:convert';

enum WorkoutPhase {
  phase0('Phase 0 — Joint Recovery (Weeks 1–2)'),
  phase1('Phase 1 — Foundation A/B (Weeks 3–8)'),
  phase2('Phase 2 — Progressive Recomp (Weeks 9+)');

  final String label;
  const WorkoutPhase(this.label);
}

enum MealSlot {
  earlyMorning('Early Morning'),
  breakfast('Breakfast'),
  midMorning('Mid-Morning'),
  lunch('Lunch'),
  eveningChai('Evening Chai'),
  dinner('Dinner');

  final String label;
  const MealSlot(this.label);
}

enum KitchenTier {
  eatFreely('Eat Freely'),
  moderate('Moderate Portions'),
  avoid('Avoid / Limit');

  final String label;
  const KitchenTier(this.label);
}

class RecommendedTargets {
  final int calorieTarget;
  final int proteinTargetG;
  final int dailyWaterTargetMl;
  final int dailyStepsTarget;
  final int bmrKcal;
  final int tdeeKcal;
  final int deficitKcal;

  const RecommendedTargets({
    required this.calorieTarget,
    required this.proteinTargetG,
    required this.dailyWaterTargetMl,
    required this.dailyStepsTarget,
    required this.bmrKcal,
    required this.tdeeKcal,
    required this.deficitKcal,
  });
}

class UserProfile {
  final String name;
  final int age;
  final bool isMale;
  final double heightCm;
  final double startWeightKg;
  final double targetWeightKg;
  final double activityMultiplier;
  final int dailyWaterTargetMl;
  final int dailyStepsTarget;
  final int calorieTarget;
  final int proteinTargetG;
  final bool autoCalculateTargets;

  const UserProfile({
    this.name = 'Manish',
    this.age = 28,
    this.isMale = true,
    this.heightCm = 172,
    this.startWeightKg = 90.0,
    this.targetWeightKg = 74.0,
    this.activityMultiplier = 1.2,
    this.dailyWaterTargetMl = 4000,
    this.dailyStepsTarget = 8000,
    this.calorieTarget = 1850,
    this.proteinTargetG = 120,
    this.autoCalculateTargets = true,
  });

  UserProfile copyWith({
    String? name,
    int? age,
    bool? isMale,
    double? heightCm,
    double? startWeightKg,
    double? targetWeightKg,
    double? activityMultiplier,
    int? dailyWaterTargetMl,
    int? dailyStepsTarget,
    int? calorieTarget,
    int? proteinTargetG,
    bool? autoCalculateTargets,
  }) {
    return UserProfile(
      name: name ?? this.name,
      age: age ?? this.age,
      isMale: isMale ?? this.isMale,
      heightCm: heightCm ?? this.heightCm,
      startWeightKg: startWeightKg ?? this.startWeightKg,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      activityMultiplier: activityMultiplier ?? this.activityMultiplier,
      dailyWaterTargetMl: dailyWaterTargetMl ?? this.dailyWaterTargetMl,
      dailyStepsTarget: dailyStepsTarget ?? this.dailyStepsTarget,
      calorieTarget: calorieTarget ?? this.calorieTarget,
      proteinTargetG: proteinTargetG ?? this.proteinTargetG,
      autoCalculateTargets: autoCalculateTargets ?? this.autoCalculateTargets,
    );
  }

  double bmr(double currentWeightKg) {
    final base = 10 * currentWeightKg + 6.25 * heightCm - 5 * age;
    return isMale ? base + 5 : base - 161;
  }

  double tdee(double currentWeightKg) =>
      bmr(currentWeightKg) * activityMultiplier;

  /// Computes uric-acid-safe recomposition targets from current & target weight.
  RecommendedTargets recommendedTargets({
    required double currentWeightKg,
    required double targetWeightKg,
  }) {
    final bmrVal = bmr(currentWeightKg).round();
    final tdeeVal = tdee(currentWeightKg).round();
    final deltaKg = currentWeightKg - targetWeightKg;

    final int deficit;
    if (deltaKg > 0.5) {
      // Steady ~350–450 kcal food deficit avoids ketone-driven uric acid spikes.
      deficit = deltaKg >= 10.0 ? 400 : 350;
    } else if (deltaKg < -0.5) {
      deficit = -250;
    } else {
      deficit = 0;
    }

    final rawCalories = (tdeeVal - deficit).clamp(1400, 4000);
    final roundedCalories = ((rawCalories / 10).round() * 10).clamp(1400, 4000);

    // Anchor protein to target weight (~1.6 g/kg) rounded to nearest 5 g.
    final rawProtein = (targetWeightKg * 1.6).clamp(80.0, 200.0);
    final roundedProtein = ((rawProtein / 5).round() * 5).clamp(80, 200);

    // Hydration: uric-acid minimum 3,500 ml, ~45 ml/kg rounded to nearest 250 ml.
    final rawWater = (currentWeightKg * 45).clamp(3500.0, 5500.0);
    final roundedWater = ((rawWater / 250).round() * 250).clamp(3500, 5500);

    // Steps: scale gently between 7,500 and 9,500 based on fat-loss gap.
    final rawSteps = deltaKg > 0.5
        ? (7000 + (deltaKg * 60).clamp(500, 2500))
        : 7500;
    final roundedSteps = ((rawSteps / 500).round() * 500).clamp(7000, 10000);

    return RecommendedTargets(
      calorieTarget: roundedCalories,
      proteinTargetG: roundedProtein,
      dailyWaterTargetMl: roundedWater,
      dailyStepsTarget: roundedSteps,
      bmrKcal: bmrVal,
      tdeeKcal: tdeeVal,
      deficitKcal: tdeeVal - roundedCalories,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'age': age,
        'isMale': isMale,
        'heightCm': heightCm,
        'startWeightKg': startWeightKg,
        'targetWeightKg': targetWeightKg,
        'activityMultiplier': activityMultiplier,
        'dailyWaterTargetMl': dailyWaterTargetMl,
        'dailyStepsTarget': dailyStepsTarget,
        'calorieTarget': calorieTarget,
        'proteinTargetG': proteinTargetG,
        'autoCalculateTargets': autoCalculateTargets,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'] as String? ?? 'Manish',
        age: json['age'] as int? ?? 28,
        isMale: json['isMale'] as bool? ?? true,
        heightCm: (json['heightCm'] as num?)?.toDouble() ?? 172,
        startWeightKg: (json['startWeightKg'] as num?)?.toDouble() ?? 90.0,
        targetWeightKg: (json['targetWeightKg'] as num?)?.toDouble() ?? 74.0,
        activityMultiplier:
            (json['activityMultiplier'] as num?)?.toDouble() ?? 1.2,
        dailyWaterTargetMl: json['dailyWaterTargetMl'] as int? ?? 4000,
        dailyStepsTarget: json['dailyStepsTarget'] as int? ?? 8000,
        calorieTarget: json['calorieTarget'] as int? ?? 1850,
        proteinTargetG: json['proteinTargetG'] as int? ?? 120,
        autoCalculateTargets: json['autoCalculateTargets'] as bool? ?? true,
      );
}

class MealItem {
  final String id;
  final MealSlot slot;
  final String timeWindow;
  final String title;
  final String description;
  final int kcal;
  final int proteinG;
  final String portionLabel;

  const MealItem({
    required this.id,
    required this.slot,
    required this.timeWindow,
    required this.title,
    required this.description,
    required this.kcal,
    required this.proteinG,
    this.portionLabel = '1 serving',
  });

  MealItem copyWith({
    String? id,
    MealSlot? slot,
    String? timeWindow,
    String? title,
    String? description,
    int? kcal,
    int? proteinG,
    String? portionLabel,
  }) {
    return MealItem(
      id: id ?? this.id,
      slot: slot ?? this.slot,
      timeWindow: timeWindow ?? this.timeWindow,
      title: title ?? this.title,
      description: description ?? this.description,
      kcal: kcal ?? this.kcal,
      proteinG: proteinG ?? this.proteinG,
      portionLabel: portionLabel ?? this.portionLabel,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'slot': slot.index,
        'timeWindow': timeWindow,
        'title': title,
        'description': description,
        'kcal': kcal,
        'proteinG': proteinG,
        'portionLabel': portionLabel,
      };

  factory MealItem.fromJson(Map<String, dynamic> json) {
    final slotIdx =
        (json['slot'] as int? ?? 0).clamp(0, MealSlot.values.length - 1);
    return MealItem(
      id: json['id'] as String? ?? '',
      slot: MealSlot.values[slotIdx],
      timeWindow: json['timeWindow'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      kcal: json['kcal'] as int? ?? 0,
      proteinG: json['proteinG'] as int? ?? 0,
      portionLabel: json['portionLabel'] as String? ?? '1 serving',
    );
  }
}

class HydrationWindow {
  final String label;
  final String window;
  final int targetMl;
  final int cumulativeMl;

  const HydrationWindow({
    required this.label,
    required this.window,
    required this.targetMl,
    required this.cumulativeMl,
  });
}

class KitchenGuideItem {
  final String id;
  final String name;
  final KitchenTier tier;
  final String note;

  const KitchenGuideItem({
    this.id = '',
    required this.name,
    required this.tier,
    required this.note,
  });

  String get effectiveId => id.isNotEmpty ? id : '${tier.name}:$name';

  KitchenGuideItem copyWith({
    String? id,
    String? name,
    KitchenTier? tier,
    String? note,
  }) {
    return KitchenGuideItem(
      id: id ?? effectiveId,
      name: name ?? this.name,
      tier: tier ?? this.tier,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': effectiveId,
        'name': name,
        'tier': tier.index,
        'note': note,
      };

  factory KitchenGuideItem.fromJson(Map<String, dynamic> json) {
    final tierIdx =
        (json['tier'] as int? ?? 0).clamp(0, KitchenTier.values.length - 1);
    return KitchenGuideItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      tier: KitchenTier.values[tierIdx],
      note: json['note'] as String? ?? '',
    );
  }
}

class ExerciseItem {
  final String id;
  final String name;
  final String setsReps;
  final String restLabel;
  final int restSeconds;
  final bool jointSafeAltAvailable;
  final String flareAlt;

  const ExerciseItem({
    required this.id,
    required this.name,
    required this.setsReps,
    required this.restLabel,
    required this.restSeconds,
    this.jointSafeAltAvailable = false,
    this.flareAlt = '',
  });
}

class ExerciseLogEntry {
  final List<int> completedSets;
  final double loadKg;
  final int reps;

  const ExerciseLogEntry({
    this.completedSets = const [],
    this.loadKg = 0.0,
    this.reps = 10,
  });

  ExerciseLogEntry copyWith({
    List<int>? completedSets,
    double? loadKg,
    int? reps,
  }) {
    return ExerciseLogEntry(
      completedSets: completedSets ?? this.completedSets,
      loadKg: loadKg ?? this.loadKg,
      reps: reps ?? this.reps,
    );
  }

  Map<String, dynamic> toJson() => {
        'completedSets': completedSets,
        'loadKg': loadKg,
        'reps': reps,
      };

  factory ExerciseLogEntry.fromJson(Map<String, dynamic> json) =>
      ExerciseLogEntry(
        completedSets: (json['completedSets'] as List<dynamic>?)
                ?.map((e) => (e as num).toInt())
                .toList() ??
            const [],
        loadKg: (json['loadKg'] as num?)?.toDouble() ?? 0.0,
        reps: json['reps'] as int? ?? 10,
      );
}

class CardioLogEntry {
  final String id;
  final String activityName;
  final int durationMin;
  final double distanceKm;
  final String paceOrIncline;

  const CardioLogEntry({
    required this.id,
    required this.activityName,
    required this.durationMin,
    this.distanceKm = 0.0,
    this.paceOrIncline = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'activityName': activityName,
        'durationMin': durationMin,
        'distanceKm': distanceKm,
        'paceOrIncline': paceOrIncline,
      };

  factory CardioLogEntry.fromJson(Map<String, dynamic> json) => CardioLogEntry(
        id: json['id'] as String? ?? '',
        activityName: json['activityName'] as String? ?? 'Outdoor Walk',
        durationMin: json['durationMin'] as int? ?? 0,
        distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0.0,
        paceOrIncline: json['paceOrIncline'] as String? ?? '',
      );
}

class WaterLogEntry {
  final String timeHhmm;
  final int amountMl;

  const WaterLogEntry({required this.timeHhmm, required this.amountMl});

  Map<String, dynamic> toJson() => {'timeHhmm': timeHhmm, 'amountMl': amountMl};

  factory WaterLogEntry.fromJson(Map<String, dynamic> json) => WaterLogEntry(
        timeHhmm: json['timeHhmm'] as String? ?? '08:00',
        amountMl: json['amountMl'] as int? ?? 250,
      );
}

class BiometricEntry {
  final String date;
  final double? weightKg;
  final double? waistCm;
  final double? uricAcidMgDl;

  const BiometricEntry({
    required this.date,
    this.weightKg,
    this.waistCm,
    this.uricAcidMgDl,
  });

  Map<String, dynamic> toJson() => {
        'date': date,
        'weightKg': weightKg,
        'waistCm': waistCm,
        'uricAcidMgDl': uricAcidMgDl,
      };

  factory BiometricEntry.fromJson(Map<String, dynamic> json) => BiometricEntry(
        date: json['date'] as String? ?? '',
        weightKg: (json['weightKg'] as num?)?.toDouble(),
        waistCm: (json['waistCm'] as num?)?.toDouble(),
        uricAcidMgDl: (json['uricAcidMgDl'] as num?)?.toDouble(),
      );
}

class DailyLog {
  final String date;
  final List<String> completedMealIds;
  final List<WaterLogEntry> waterEntries;
  final int steps;
  final bool postLunchWalkDone;
  final bool postDinnerWalkDone;
  final bool strengthDone;
  final bool morningSunlightDone;
  final bool caffeineCutoffDone;
  final List<String> windDownCheckedIds;
  final double sleepHours;
  final int morningEnergy;
  final String jointComfort;
  final Map<String, ExerciseLogEntry> exerciseLogs;
  final List<CardioLogEntry> cardioLogs;

  const DailyLog({
    required this.date,
    this.completedMealIds = const [],
    this.waterEntries = const [],
    this.steps = 0,
    this.postLunchWalkDone = false,
    this.postDinnerWalkDone = false,
    this.strengthDone = false,
    this.morningSunlightDone = false,
    this.caffeineCutoffDone = true,
    this.windDownCheckedIds = const [],
    this.sleepHours = 7.5,
    this.morningEnergy = 4,
    this.jointComfort = 'Calm',
    this.exerciseLogs = const {},
    this.cardioLogs = const [],
  });

  int get totalWaterMl =>
      waterEntries.fold<int>(0, (sum, entry) => sum + entry.amountMl);

  DailyLog copyWith({
    List<String>? completedMealIds,
    List<WaterLogEntry>? waterEntries,
    int? steps,
    bool? postLunchWalkDone,
    bool? postDinnerWalkDone,
    bool? strengthDone,
    bool? morningSunlightDone,
    bool? caffeineCutoffDone,
    List<String>? windDownCheckedIds,
    double? sleepHours,
    int? morningEnergy,
    String? jointComfort,
    Map<String, ExerciseLogEntry>? exerciseLogs,
    List<CardioLogEntry>? cardioLogs,
  }) {
    return DailyLog(
      date: date,
      completedMealIds: completedMealIds ?? this.completedMealIds,
      waterEntries: waterEntries ?? this.waterEntries,
      steps: steps ?? this.steps,
      postLunchWalkDone: postLunchWalkDone ?? this.postLunchWalkDone,
      postDinnerWalkDone: postDinnerWalkDone ?? this.postDinnerWalkDone,
      strengthDone: strengthDone ?? this.strengthDone,
      morningSunlightDone: morningSunlightDone ?? this.morningSunlightDone,
      caffeineCutoffDone: caffeineCutoffDone ?? this.caffeineCutoffDone,
      windDownCheckedIds: windDownCheckedIds ?? this.windDownCheckedIds,
      sleepHours: sleepHours ?? this.sleepHours,
      morningEnergy: morningEnergy ?? this.morningEnergy,
      jointComfort: jointComfort ?? this.jointComfort,
      exerciseLogs: exerciseLogs ?? this.exerciseLogs,
      cardioLogs: cardioLogs ?? this.cardioLogs,
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date,
        'completedMealIds': completedMealIds,
        'waterEntries': waterEntries.map((e) => e.toJson()).toList(),
        'steps': steps,
        'postLunchWalkDone': postLunchWalkDone,
        'postDinnerWalkDone': postDinnerWalkDone,
        'strengthDone': strengthDone,
        'morningSunlightDone': morningSunlightDone,
        'caffeineCutoffDone': caffeineCutoffDone,
        'windDownCheckedIds': windDownCheckedIds,
        'sleepHours': sleepHours,
        'morningEnergy': morningEnergy,
        'jointComfort': jointComfort,
        'exerciseLogs': exerciseLogs.map((k, v) => MapEntry(k, v.toJson())),
        'cardioLogs': cardioLogs.map((e) => e.toJson()).toList(),
      };

  factory DailyLog.fromJson(Map<String, dynamic> json) {
    final rawExerciseLogs =
        json['exerciseLogs'] as Map<String, dynamic>? ?? const {};
    return DailyLog(
      date: json['date'] as String? ?? '',
      completedMealIds: (json['completedMealIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      waterEntries: (json['waterEntries'] as List<dynamic>?)
              ?.map((e) => WaterLogEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      steps: json['steps'] as int? ?? 0,
      postLunchWalkDone: json['postLunchWalkDone'] as bool? ?? false,
      postDinnerWalkDone: json['postDinnerWalkDone'] as bool? ?? false,
      strengthDone: json['strengthDone'] as bool? ?? false,
      morningSunlightDone: json['morningSunlightDone'] as bool? ?? false,
      caffeineCutoffDone: json['caffeineCutoffDone'] as bool? ?? true,
      windDownCheckedIds: (json['windDownCheckedIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      sleepHours: (json['sleepHours'] as num?)?.toDouble() ?? 7.5,
      morningEnergy: json['morningEnergy'] as int? ?? 4,
      jointComfort: json['jointComfort'] as String? ?? 'Calm',
      exerciseLogs: rawExerciseLogs.map(
        (k, v) =>
            MapEntry(k, ExerciseLogEntry.fromJson(v as Map<String, dynamic>)),
      ),
      cardioLogs: (json['cardioLogs'] as List<dynamic>?)
              ?.map((e) => CardioLogEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}

class RecompAppData {
  final UserProfile profile;
  final WorkoutPhase activePhase;
  final bool jointFlareMode;
  final bool darkMode;
  final int accentColorIndex;
  final Map<String, DailyLog> dailyLogs;
  final List<BiometricEntry> biometrics;
  final Map<int, List<MealItem>> customMealsByWeekday;
  final List<KitchenGuideItem>? customKitchenGuide;

  const RecompAppData({
    this.profile = const UserProfile(),
    this.activePhase = WorkoutPhase.phase0,
    this.jointFlareMode = false,
    this.darkMode = false,
    this.accentColorIndex = 0,
    this.dailyLogs = const {},
    this.biometrics = const [],
    this.customMealsByWeekday = const {},
    this.customKitchenGuide,
  });

  double get latestWeightKg {
    for (final entry in biometrics.reversed) {
      if (entry.weightKg != null) return entry.weightKg!;
    }
    return profile.startWeightKg;
  }

  RecompAppData copyWith({
    UserProfile? profile,
    WorkoutPhase? activePhase,
    bool? jointFlareMode,
    bool? darkMode,
    int? accentColorIndex,
    Map<String, DailyLog>? dailyLogs,
    List<BiometricEntry>? biometrics,
    Map<int, List<MealItem>>? customMealsByWeekday,
    List<KitchenGuideItem>? customKitchenGuide,
    bool clearCustomKitchenGuide = false,
  }) {
    return RecompAppData(
      profile: profile ?? this.profile,
      activePhase: activePhase ?? this.activePhase,
      jointFlareMode: jointFlareMode ?? this.jointFlareMode,
      darkMode: darkMode ?? this.darkMode,
      accentColorIndex: accentColorIndex ?? this.accentColorIndex,
      dailyLogs: dailyLogs ?? this.dailyLogs,
      biometrics: biometrics ?? this.biometrics,
      customMealsByWeekday: customMealsByWeekday ?? this.customMealsByWeekday,
      customKitchenGuide: clearCustomKitchenGuide
          ? null
          : (customKitchenGuide ?? this.customKitchenGuide),
    );
  }

  String encode() => jsonEncode({
        'profile': profile.toJson(),
        'activePhase': activePhase.index,
        'jointFlareMode': jointFlareMode,
        'darkMode': darkMode,
        'accentColorIndex': accentColorIndex,
        'dailyLogs': dailyLogs.map((k, v) => MapEntry(k, v.toJson())),
        'biometrics': biometrics.map((e) => e.toJson()).toList(),
        'customMealsByWeekday': customMealsByWeekday.map(
          (k, v) => MapEntry(k.toString(), v.map((m) => m.toJson()).toList()),
        ),
        if (customKitchenGuide != null)
          'customKitchenGuide':
              customKitchenGuide!.map((e) => e.toJson()).toList(),
      });

  factory RecompAppData.decode(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final phaseIdx = (map['activePhase'] as int? ?? 0)
        .clamp(0, WorkoutPhase.values.length - 1);
    final rawLogs = map['dailyLogs'] as Map<String, dynamic>? ?? {};
    final logs = rawLogs.map(
      (k, v) => MapEntry(k, DailyLog.fromJson(v as Map<String, dynamic>)),
    );
    final bio = (map['biometrics'] as List<dynamic>?)
            ?.map((e) => BiometricEntry.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [];
    final rawCustomMeals =
        map['customMealsByWeekday'] as Map<String, dynamic>? ?? {};
    final customMeals = <int, List<MealItem>>{};
    rawCustomMeals.forEach((k, v) {
      final weekday = int.tryParse(k);
      if (weekday != null && v is List) {
        customMeals[weekday] = v
            .map((e) => MealItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    });
    final rawKitchen = map['customKitchenGuide'] as List<dynamic>?;
    final kitchenGuide = rawKitchen
        ?.map((e) => KitchenGuideItem.fromJson(e as Map<String, dynamic>))
        .toList();
    return RecompAppData(
      profile: map['profile'] != null
          ? UserProfile.fromJson(map['profile'] as Map<String, dynamic>)
          : const UserProfile(),
      activePhase: WorkoutPhase.values[phaseIdx],
      jointFlareMode: map['jointFlareMode'] as bool? ?? false,
      darkMode: map['darkMode'] as bool? ?? false,
      accentColorIndex: (map['accentColorIndex'] as int? ?? 0).clamp(0, 5),
      dailyLogs: logs,
      biometrics: bio,
      customMealsByWeekday: customMeals,
      customKitchenGuide: kitchenGuide,
    );
  }
}
