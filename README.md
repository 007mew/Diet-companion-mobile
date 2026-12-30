# BalanceBite (Mobile — Flutter)

Cross-platform **Android-first, then iOS** mobile companion (`recomp_mobile`) for Indian body recomposition and uric-acid management with local-only on-device persistence (`shared_preferences`).

## Features Included

- **Today (Dashboard)**: Date switcher, Joint-Flare alert banner, Calories (`BMR / TDEE`) and Protein summary cards, quick `+250 ml` / `+500 ml` / `Undo` hydration logging, daily movement & step progress, and **Weight & Daily Log** card with **Log Today** and **Edit** shortcuts.
- **Diet**: Daily Indian eggetarian meal checklist with **Customize Menu**, **Add Meal**, inline **Swap**, and **Edit** support; 4.0 L zero-nocturia hydration taper windows; and Uric-Acid Kitchen Guide (`Eat Freely`, `Moderate Portions`, `Avoid / Limit`).
- **Exercise**: Phase 0 / Phase 1 / Phase 2 strength workouts, Joint-Flare Protection Mode swaps, 5-min warm-up, 5-min cool-down, per-exercise rest timers, tappable set pills (`S1`–`S3`), load/reps logging, and a **Daily Cardio & Activity Log**.
- **Sleep & Biometrics**: Morning sunlight & 2:00 PM caffeine cutoff toggles, sleep hours & morning energy sliders, 60-min wind-down checklist, and date-tagged **Daily Weight & Biometrics Log** (Weight, Waist, Uric Acid, Daily Steps, and Joint Comfort).
- **Settings**: BalanceBite emerald/teal Material 3 Light/Dark theme toggle, editable daily targets including **Current Weight (kg)** and **Target Weight (kg)**, and local data reset.

## Setup & Build (Android First)

1. **Install Flutter SDK & Android Studio** on Windows:
   ```powershell
   winget install Google.Flutter
   winget install Google.AndroidStudio
   ```
   Open Android Studio once to install the **Android SDK** & **Android SDK Command-line Tools**, then run:
   ```powershell
   flutter doctor --android-licenses
   flutter doctor
   ```

2. **Generate Android & iOS platform runners & run on Android**:
   ```powershell
   cd h:\Diet\recomp_mobile
   flutter create . --platforms=android,ios
   flutter pub get
   flutter test
   flutter build apk --release
   ```
   The release APK will be at `build\app\outputs\flutter-apk\app-release.apk` (or run `flutter run` with an Android phone connected via USB debugging).

## Later: iOS Build

On macOS with Xcode installed (or via GitHub Actions / Codemagic CI):
```bash
flutter pub get
flutter build ios --release
```
