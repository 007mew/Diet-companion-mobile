import 'package:flutter_test/flutter_test.dart';
import 'package:recomp_mobile/models/recomp_models.dart';

void main() {
  test('Mifflin-St Jeor BMR and TDEE match 93 kg and 90 kg baselines', () {
    const profile = UserProfile();
    expect(profile.bmr(93.0).round(), 1870);
    expect(profile.tdee(93.0).round(), 2244);
    expect(profile.bmr(90.0).round(), 1840);
    expect(profile.tdee(90.0).round(), 2208);
  });

  test('RecompAppData round-trips through JSON with BalanceBite logs & custom meals', () {
    const initial = RecompAppData(
      activePhase: WorkoutPhase.phase1,
      jointFlareMode: true,
      darkMode: false,
      dailyLogs: {
        '2026-12-30': DailyLog(
          date: '2026-12-30',
          completedMealIds: ['fixed_early_morning'],
          waterEntries: [WaterLogEntry(timeHhmm: '07:15', amountMl: 500)],
          steps: 4200,
          jointComfort: 'Mild',
          exerciseLogs: {
            'p1_squat': ExerciseLogEntry(
              completedSets: [1, 2],
              loadKg: 12.0,
              reps: 10,
            ),
          },
          cardioLogs: [
            CardioLogEntry(
              id: 'c1',
              activityName: 'Outdoor Walk',
              durationMin: 35,
              distanceKm: 2.8,
              paceOrIncline: 'Brisk',
            ),
          ],
        ),
      },
      biometrics: [
        BiometricEntry(date: '2026-12-30', weightKg: 90.0, uricAcidMgDl: 6.8),
      ],
      customMealsByWeekday: {
        DateTime.monday: [
          MealItem(
            id: 'custom_1',
            slot: MealSlot.lunch,
            timeWindow: '1:30–2:00 PM',
            title: 'Custom Paneer Bowl',
            description: 'Toned paneer + lauki + 1 roti',
            kcal: 510,
            proteinG: 31,
            portionLabel: '1 bowl + 1 roti',
          ),
        ],
      },
    );

    final decoded = RecompAppData.decode(initial.encode());
    expect(decoded.activePhase, WorkoutPhase.phase1);
    expect(decoded.jointFlareMode, true);
    expect(decoded.darkMode, false);
    expect(decoded.latestWeightKg, 90.0);
    final log = decoded.dailyLogs['2026-12-30'];
    expect(log?.totalWaterMl, 500);
    expect(log?.steps, 4200);
    expect(log?.jointComfort, 'Mild');
    expect(log?.exerciseLogs['p1_squat']?.completedSets, [1, 2]);
    expect(log?.exerciseLogs['p1_squat']?.loadKg, 12.0);
    expect(log?.cardioLogs.first.activityName, 'Outdoor Walk');
    expect(
      decoded.customMealsByWeekday[DateTime.monday]?.first.title,
      'Custom Paneer Bowl',
    );
  });
}
