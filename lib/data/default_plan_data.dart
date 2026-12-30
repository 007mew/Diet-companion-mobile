import '../models/recomp_models.dart';

class DefaultPlanData {
  static const List<MealItem> fixedDailyMeals = [
    MealItem(
      id: 'fixed_early_morning',
      slot: MealSlot.earlyMorning,
      timeWindow: '7:00–7:30 AM',
      title: 'Nimbu Pani + Soaked Nuts + Unsweetened Chai',
      description:
          '1 big glass warm nimbu pani (no honey/sugar), 5 soaked almonds + 2 walnut halves, 1 cup adrak-elaichi chai (50 ml toned milk, zero sugar).',
      kcal: 80,
      proteinG: 3,
    ),
    MealItem(
      id: 'fixed_mid_morning',
      slot: MealSlot.midMorning,
      timeWindow: '11:30 AM',
      title: 'Pudina-Jeera Chaas + Whole Vitamin-C Fruit',
      description:
          '1 glass chaas (100 g double-toned dahi + roasted jeera + black salt) and 150 g guava / orange / apple (whole fruit, never juice).',
      kcal: 130,
      proteinG: 4,
    ),
  ];

  static const Map<int, List<MealItem>> weeklyMealsByWeekday = {
    DateTime.monday: [
      MealItem(
        id: 'mon_breakfast',
        slot: MealSlot.breakfast,
        timeWindow: '8:30–9:00 AM',
        title: 'Masala Anda Bhurji + 2 Phulkas + Dahi',
        description:
            '2 whole eggs + 3 egg whites with pyaz, tamatar, haldi (1 tsp oil), 2 phulkas (60 g atta), 100 g plain dahi.',
        kcal: 460,
        proteinG: 30,
      ),
      MealItem(
        id: 'mon_lunch',
        slot: MealSlot.lunch,
        timeWindow: '1:30–2:00 PM',
        title: 'Lauki-Paneer Sabzi + Moong Dal + Roti & Rice',
        description:
            '100 g toned paneer with lauki/capsicum, 1 small katori yellow moong dal (25 g dry), 1 phulka + 1 katori rice + kachumber salad.',
        kcal: 520,
        proteinG: 32,
      ),
      MealItem(
        id: 'mon_chai',
        slot: MealSlot.eveningChai,
        timeWindow: '5:00 PM',
        title: 'Masala Boiled Egg Chaat + Adrak-Tulsi Infusion',
        description:
            '3 boiled egg whites + 1 whole egg with pyaz, tamatar, nimbu, chaat masala + caffeine-free adrak-elaichi-tulsi infusion.',
        kcal: 205,
        proteinG: 17,
      ),
      MealItem(
        id: 'mon_dinner',
        slot: MealSlot.dinner,
        timeWindow: '8:00–8:30 PM',
        title: 'Dahi-Besan Kadhi + Tawa Paneer + 1.5 Phulkas',
        description:
            '150 g dahi + 20 g besan kadhi, 75 g tawa paneer bhurji, 1.5 phulkas (45 g atta), lauki/tori sabzi + cucumber salad.',
        kcal: 460,
        proteinG: 30,
      ),
    ],
    DateTime.tuesday: [
      MealItem(
        id: 'tue_breakfast',
        slot: MealSlot.breakfast,
        timeWindow: '8:30–9:00 AM',
        title: 'Paneer-Stuffed Besan Cheela + 2 Boiled Eggs',
        description:
            '2 cheelas (45 g besan + grated lauki) stuffed with 60 g toned paneer + 2 boiled whole eggs.',
        kcal: 465,
        proteinG: 32,
      ),
      MealItem(
        id: 'tue_lunch',
        slot: MealSlot.lunch,
        timeWindow: '1:30–2:00 PM',
        title: 'Homestyle Anda Curry + Masoor Dal + 1.5 Phulkas',
        description:
            '2 whole eggs + 2 egg whites in light gravy, 1 small katori masoor/toor dal, 1.5 phulkas, bhindi/tinda sabzi, 100 g kheera raita.',
        kcal: 515,
        proteinG: 31,
      ),
      MealItem(
        id: 'tue_chai',
        slot: MealSlot.eveningChai,
        timeWindow: '5:00 PM',
        title: 'Roasted Chana & Makhana + Infusion',
        description:
            '25 g roasted chana + 20 g dry-roasted makhana with haldi & sendha namak + caffeine-free infusion.',
        kcal: 175,
        proteinG: 11,
      ),
      MealItem(
        id: 'tue_dinner',
        slot: MealSlot.dinner,
        timeWindow: '8:00–8:30 PM',
        title: 'Tawa Paneer Tikka + 1.5 Phulkas + Dahi',
        description:
            '120 g toned paneer marinated in 50 g dahi & spices, 1.5 phulkas, 100 g dahi, parwal/tori sabzi.',
        kcal: 475,
        proteinG: 34,
      ),
    ],
  };

  static List<MealItem> mealsForWeekday(int weekday) {
    final daySpecific = weeklyMealsByWeekday[weekday] ??
        weeklyMealsByWeekday[DateTime.monday]!;
    return [
      fixedDailyMeals[0],
      daySpecific[0],
      fixedDailyMeals[1],
      daySpecific[1],
      daySpecific[2],
      daySpecific[3],
    ];
  }

  static const List<HydrationWindow> hydrationWindows = [
    HydrationWindow(
      label: 'Waking + Pre-Breakfast',
      window: '7:00–8:30 AM',
      targetMl: 750,
      cumulativeMl: 750,
    ),
    HydrationWindow(
      label: 'Morning + Chaas',
      window: '8:30 AM–1:00 PM',
      targetMl: 1000,
      cumulativeMl: 1750,
    ),
    HydrationWindow(
      label: 'Afternoon Peak',
      window: '1:00–5:30 PM',
      targetMl: 1250,
      cumulativeMl: 3000,
    ),
    HydrationWindow(
      label: 'Evening + Post-Dinner Walk',
      window: '5:30–8:45 PM',
      targetMl: 800,
      cumulativeMl: 3800,
    ),
    HydrationWindow(
      label: 'Late Sips Only',
      window: '8:45–10:30 PM',
      targetMl: 200,
      cumulativeMl: 4000,
    ),
  ];

  static const List<KitchenGuideItem> kitchenGuide = [
    KitchenGuideItem(
      name: 'Eggs (whole + whites)',
      tier: KitchenTier.eatFreely,
      note: 'Virtually purine-free primary protein.',
    ),
    KitchenGuideItem(
      name: 'Low-Fat Dairy (Dahi, Chaas, Toned Paneer)',
      tier: KitchenTier.eatFreely,
      note: 'Actively helps excrete uric acid.',
    ),
    KitchenGuideItem(
      name: 'Low-Purine Sabzis (Lauki, Tori, Tinda, Bhindi)',
      tier: KitchenTier.eatFreely,
      note: 'High fiber & potassium, gentle on joints.',
    ),
    KitchenGuideItem(
      name: 'Nimbu, Guava, Orange, Adrak, Haldi',
      tier: KitchenTier.eatFreely,
      note: 'Vitamin C & anti-inflammatory support.',
    ),
    KitchenGuideItem(
      name: 'Light Dals (Moong, Masoor, Toor)',
      tier: KitchenTier.moderate,
      note: 'Keep to 1 small katori (25–30 g dry).',
    ),
    KitchenGuideItem(
      name: 'Palak, Gobhi, Matar, Mushroom',
      tier: KitchenTier.moderate,
      note: 'Moderate portions; reduce during active flares.',
    ),
    KitchenGuideItem(
      name: 'Soya Chunks, Soy Milk, Tofu',
      tier: KitchenTier.avoid,
      note: 'Concentrated soy triggers flares for many.',
    ),
    KitchenGuideItem(
      name: 'Sugary Drinks, Packaged Juice, Maida Snacks',
      tier: KitchenTier.avoid,
      note: 'Fructose spikes uric acid synthesis.',
    ),
  ];

  static List<ExerciseItem> exercisesForPhase(WorkoutPhase phase) {
    switch (phase) {
      case WorkoutPhase.phase0:
        return const [
          ExerciseItem(
            id: 'p0_squat',
            name: 'Box / Chair Squat (Controlled)',
            setsReps: '3 × 10–12 reps',
            restLabel: '60s rest',
            restSeconds: 60,
            jointSafeAltAvailable: true,
            flareAlt: 'Seated Leg Extensions / Wall Sit (20–30s)',
          ),
          ExerciseItem(
            id: 'p0_pushup',
            name: 'Incline Wall / Counter Push-Up',
            setsReps: '3 × 10–12 reps',
            restLabel: '60s rest',
            restSeconds: 60,
          ),
          ExerciseItem(
            id: 'p0_bridge',
            name: 'Glute Bridge (2s pause at top)',
            setsReps: '3 × 12–15 reps',
            restLabel: '45s rest',
            restSeconds: 45,
          ),
          ExerciseItem(
            id: 'p0_row',
            name: 'Towel / Band Bent-Over Row',
            setsReps: '3 × 12 reps',
            restLabel: '60s rest',
            restSeconds: 60,
          ),
          ExerciseItem(
            id: 'p0_plank',
            name: 'Incline Plank (Hands on Counter/Bed)',
            setsReps: '3 × 25–35s hold',
            restLabel: '45s rest',
            restSeconds: 45,
          ),
        ];
      case WorkoutPhase.phase1:
        return const [
          ExerciseItem(
            id: 'p1_goblet',
            name: 'Bodyweight / Light Goblet Squat',
            setsReps: '3 × 10–12 reps',
            restLabel: '75s rest',
            restSeconds: 75,
            jointSafeAltAvailable: true,
            flareAlt: 'Glute Bridge + Isometric Wall Sit',
          ),
          ExerciseItem(
            id: 'p1_pushup',
            name: 'Knee or Low-Incline Push-Up',
            setsReps: '3 × 8–12 reps',
            restLabel: '75s rest',
            restSeconds: 75,
          ),
          ExerciseItem(
            id: 'p1_rdl',
            name: 'Dumbbell / Backpack Romanian Deadlift',
            setsReps: '3 × 12 reps',
            restLabel: '75s rest',
            restSeconds: 75,
          ),
          ExerciseItem(
            id: 'p1_press',
            name: 'Seated Overhead Dumbbell Press',
            setsReps: '3 × 10–12 reps',
            restLabel: '60s rest',
            restSeconds: 60,
          ),
          ExerciseItem(
            id: 'p1_deadbug',
            name: 'Dead Bug / Forearm Plank',
            setsReps: '3 × 10/side or 40s',
            restLabel: '45s rest',
            restSeconds: 45,
          ),
        ];
      case WorkoutPhase.phase2:
        return const [
          ExerciseItem(
            id: 'p2_split',
            name: 'Supported Split Squat / Step-Up',
            setsReps: '3 × 10/leg',
            restLabel: '90s rest',
            restSeconds: 90,
            jointSafeAltAvailable: true,
            flareAlt: 'Slow Tempo Box Squat (3s down)',
          ),
          ExerciseItem(
            id: 'p2_pushup',
            name: 'Full or Tempo Push-Up',
            setsReps: '3 × 10–15 reps',
            restLabel: '75s rest',
            restSeconds: 75,
          ),
          ExerciseItem(
            id: 'p2_row',
            name: 'Single-Arm Dumbbell Row',
            setsReps: '3 × 12/side',
            restLabel: '60s rest',
            restSeconds: 60,
          ),
          ExerciseItem(
            id: 'p2_hinge',
            name: 'Single-Leg Glute Bridge / RDL',
            setsReps: '3 × 12 reps',
            restLabel: '60s rest',
            restSeconds: 60,
          ),
          ExerciseItem(
            id: 'p2_core',
            name: 'Side Plank + Bird-Dog',
            setsReps: '3 × 30s/side',
            restLabel: '45s rest',
            restSeconds: 45,
          ),
        ];
    }
  }

  static const List<Map<String, String>> windDownChecklist = [
    {
      'id': 'wd_kitchen',
      'time': '9:45 PM',
      'title': 'Close kitchen, taper water & dim lights',
    },
    {
      'id': 'wd_shower',
      'time': '10:00 PM',
      'title': 'Warm shower + soak 5 almonds for tomorrow',
    },
    {
      'id': 'wd_screens',
      'time': '10:15 PM',
      'title': 'Screens off — phone charging outside reach',
    },
    {
      'id': 'wd_read',
      'time': '10:15–10:40 PM',
      'title': 'Pre-bedtime reading (20–25 min, warm lamp)',
    },
    {
      'id': 'wd_breath',
      'time': '10:40–10:45 PM',
      'title': 'Cool room (18–21 °C) + 4s/6s nasal breathing',
    },
  ];
}
