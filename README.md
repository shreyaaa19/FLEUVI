# FLEUVI


**Your flow, your glow.**

FLEUVI is a cute, modern, privacy-first menstrual health and period-care Android application built with **Flutter** and **Dart**. It stores all personal health records **encrypted on your own phone** — no cloud accounts, no ads, no third-party tracking, and no payment gateway enabled.

> **Health & Wellness Notice:** FLEUVI provides personal tracking and general educational information only. It does **not** diagnose medical conditions, guarantee cycle predictions, or replace advice from a qualified healthcare professional.

---

## Features

- **Animated Launch Screen & Onboarding**
  - Soft blush/lavender splash screen with the FLEUVI emblem and tagline.
  - 6-step optional onboarding: Welcome, Preferred Name (optional), Cycle Info (*with "I don't know" options*), Period Goals, Reminder Preferences, and Privacy Promise.
- **Home Dashboard**
  - Personalized greeting, real Cycle Day & estimated next period range (only once real data exists), Today's check-in summary, active pad check reminder card, quick actions, and gentle self-care tips.
- **Daily Period & Symptom Tracking**
  - Flow levels (*No bleeding, Spotting, Light, Medium, Heavy*).
  - Pain scale (`0–10`) with pain locations and notes.
  - Multi-select symptoms (*Cramps, Headache, Bloating, Nausea, Breast tenderness, Fatigue, Acne, Back pain, Other*).
  - Multi-select moods (*Happy, Calm, Sad, Anxious, Irritated, Emotional, Tired*).
  - Daily note plus full edit & delete history.
- **Interactive Period Calendar & Cycle Estimates**
  - Monthly calendar with swipe & arrow navigation and soft pastel legend (*actual period, estimated period, logged symptoms, estimated fertile window, estimated ovulation day*).
  - Log, edit, and delete period start/end dates with validation (no future dates or overlaps).
  - Clearly labeled **estimated** date ranges that widen automatically for irregular cycle variation.
  - Ovulation & fertile estimates shown **only** when at least 2 recorded periods exist.
- **Smart Offline Notifications & Product Reminders**
  - Real Android local notifications (`flutter_local_notifications` + boot receiver) that survive app close and phone restart.
  - Period alerts (before & on estimated date), customizable daily care reminders (*Water, Morning hygiene, Meal, Night-time hygiene, Sleep*).
  - Multi-select menstrual products (*Sanitary pads, Tampons, Menstrual cups, Period underwear, Reusable cloth pads, Other*).
  - Sanitary pad check timer with flow pacing (*Light / Medium / Heavy*), **`I changed it`**, **`Snooze`**, **`Skip`**, **`Stop`**, quiet hours shifting, and discreet lock-screen wording.
  - Honest status banners — never claims an alert is scheduled unless Android grants permission.
- **FLEUVI Care Hub**
  - **Period Hygiene Guide** (6 topics including handwashing, safe disposal, travel & sleep).
  - **Menstrual Product Safety** (5 separate guides with usage, cleaning & safety notes).
  - **Do's, Don'ts & Myths** (6 topic pairs + 6 myth-vs-fact cards).
  - **Food & Hydration** (balanced, non-curative recommendations).
  - **Pain & Self-Care** (warm compress safety, stretching, relaxation, sleep & **When to seek medical advice**).
- **Personal Health Diary**
  - Dedicated private journal with mood tags, physical changes, emotional changes, observations, daily notes, live keyword search, mood/observation filters, edit, and delete.
- **Privacy, App Lock, Data Control & Free-Year Info**
  - Optional 4-digit **App Lock** (stored as salted SHA-256 hash) + optional biometric unlock (`local_auth`) + offline **8-character Recovery Code**.
  - Optional **Hide preview in Recent Apps** (`FLAG_SECURE`).
  - Export all records or cycle history + diary as clean JSON (PIN/recovery hashes excluded).
  - Delete individual diary entries or permanently delete all data (with `DELETE` confirmation).
  - **First 12 Months Free** info screen (local start date, future premium placeholders, **zero payments/billing**).

---

## Technology Used

- **Framework:** Flutter `3.44.4` (stable) · **Language:** Dart `3.12.2`
- **Platform:** Android (tested on Android 15 / API 35; compiled with SDK 36)
- **Typography & UI:** Material 3 + `google_fonts` (`Quicksand` & `Nunito`)
- **Encrypted Local Storage:** `flutter_secure_storage` (Android Keystore)
- **Notifications:** `flutter_local_notifications` (`21.0.0`) + `timezone`
- **Security & Export:** `local_auth`, `crypto`, `share_plus`, `path_provider`

---

## Project Structure

```text
FLEUVI/
├── android/                  # Android app config, custom launcher icon, splash & receivers
├── assets/                   # Branding artwork (original FLEUVI icon)
├── lib/
│   ├── main.dart             # App entry point
│   ├── app.dart              # Animated splash, App Lock lifecycle & root routing
│   ├── core/                 # Theme, colors, constants & reusable rounded widgets
│   ├── data/                 # Models, encrypted repositories & services (notifications, biometrics, export, hashing)
│   └── features/             # splash, onboarding, navigation, home, cycle, tracking, reminders, care, diary, profile, security, subscription
├── test/                     # Unit & widget tests covering every major feature
├── pubspec.yaml              # Package list & metadata
└── README.md                 # This beginner-friendly guide
```

---

## How to Run FLEUVI (Beginner Guide)

1. Open **PowerShell** and move into the project folder:
   ```powershell
   cd "C:\Users\DELL\OneDrive\Desktop\FLEUVI"
   ```
2. Check your setup:
   ```powershell
   flutter doctor
   ```
3. Run the automated tests:
   ```powershell
   flutter test --no-test-assets
   ```
4. Connect your Android phone with **USB debugging** enabled (and **Install via USB** ON for Redmi/Xiaomi phones), then run:
   ```powershell
   flutter run
   ```
   - Press **`r`** in PowerShell to hot-reload visual tweaks.
   - Press **`q`** to stop the session (the app stays installed).

---

## How to Build the Android Test APK

```powershell
flutter build apk --release
```

The built APK is saved at:
```text
build\app\outputs\flutter-apk\app-release.apk
```

Copy it to your phone (USB File Transfer → **Download** folder), tap it in **File Manager**, allow installs from that source if prompted, and tap **Install**.

> **OneDrive Tip:** Because this project sits inside `OneDrive\Desktop`, OneDrive occasionally marks files inside `build\` as read-only sync placeholders. If Gradle complains it cannot delete a folder inside `build\app\intermediates`, delete only `build\app\intermediates` (never `lib/` or `android/`) and re-run the build command.

---

## Known Limitations

- **Personal testing build:** The release APK is currently signed with debug keys for personal phone testing (not ready for Google Play upload without your own release keystore).
- **Offline-only:** No cloud backup or multi-device sync yet — uninstalling the app or forgetting both your PIN and Recovery Code requires clearing app data.
- **Notification timing on Android:** Uses battery-friendly inexact scheduling (`inexactAllowWhileIdle`). Some phones (especially Redmi/Xiaomi/Oppo/Vivo) may delay alerts unless battery optimization is set to *"No restrictions"* for FLEUVI.
- **Google Fonts:** Fonts download automatically when online; if opened completely offline for the first time, Android safely falls back to the system font.
- **No payments/billing:** The 12-month free window is tracked locally for informational display only. No payment gateway or paid subscription is implemented.
=======
