# 🌸 FLEUVI

### Your flow, your glow.

<p align="center">
  <a href="https://shreyaaa19.github.io/FLEUVI/">
    <strong>🌷 OPEN FLEUVI — LIVE INTERACTIVE DEMO</strong>
  </a>
</p>

<p align="center">
  A modern, feminine and privacy-conscious menstrual health and period-care application built with Flutter and Dart.
</p>

<p align="center">
  💻 Interactive Web Demo | 📱 Android App | 🔒 Privacy-Focused
</p>

---

## 🌷 About FLEUVI

FLEUVI is a cute, modern menstrual health and wellness application designed to help users understand and manage their menstrual cycles, track daily symptoms, maintain personal health records and build healthy period-care habits.

FLEUVI is available as an Android application and an interactive browser demo.

**Explore the live demo:**  
https://shreyaaa19.github.io/FLEUVI/

The Android application stores personal health records locally using secure storage. The browser demo uses browser-based storage and is intended for demonstration purposes.

> **Health & Wellness Notice:** FLEUVI provides personal tracking and general educational information only. It does not diagnose medical conditions, guarantee cycle predictions or replace advice from a qualified healthcare professional.

---

## ✨ Features

### 1. Animated Launch Screen & Onboarding
- Soft blush and lavender splash screen.
- FLEUVI emblem and tagline.
- Six-step optional onboarding.
- Preferred name and cycle information.
- Cycle information options including "I don't know".
- Period goals, reminder preferences and privacy promise.

### 2. Home Dashboard
- Personalized greeting.
- Cycle day and estimated next period range when sufficient data exists.
- Today's check-in summary.
- Active pad-check reminder card.
- Quick actions and self-care tips.

### 3. Daily Period & Symptom Tracking
- Flow levels: No bleeding, Spotting, Light, Medium and Heavy.
- Pain scale from 0–10.
- Pain locations and notes.
- Multiple symptom selections.
- Mood tracking.
- Daily notes.
- Edit and delete tracking history.

### 4. Interactive Period Calendar & Cycle Estimates
- Interactive monthly calendar.
- Swipe and arrow navigation.
- Actual and estimated period dates.
- Logged symptoms.
- Estimated fertile window and ovulation day.
- Period start and end date management.
- Validation to prevent overlapping or future period entries.
- Estimated date ranges that account for cycle variation.

### 5. Smart Notifications & Menstrual Product Reminders
- Android local notifications.
- Period alerts.
- Daily care reminders.
- Menstrual product selection:
  - Sanitary pads
  - Tampons
  - Menstrual cups
  - Period underwear
  - Reusable cloth pads
  - Other
- Pad-check timer.
- Light, Medium and Heavy flow pacing.
- Change, Snooze, Skip and Stop actions.
- Quiet hours and discreet notification wording.

**Browser demo:** Reminder screens and controls can be explored, but real Android background notifications are not provided by the browser demo.

### 6. FLEUVI Care Hub
- Period hygiene guide.
- Menstrual product safety.
- Do's and Don'ts.
- Myths and facts.
- Food and hydration recommendations.
- Pain management and self-care.
- Guidance on when to seek medical advice.

### 7. Personal Health Diary
- Private personal journal.
- Mood tags.
- Physical and emotional changes.
- Daily observations and notes.
- Keyword search.
- Mood and observation filters.
- Edit and delete entries.

### 8. Privacy, Security & Data Management
- Optional four-digit PIN app lock.
- Salted SHA-256 PIN hashing.
- Optional biometric authentication on supported Android devices.
- Eight-character recovery code.
- Hide preview in Android Recent Apps.
- JSON data export.
- Delete individual diary entries.
- Permanently delete all personal data with confirmation.
- First 12 Months Free information screen.
- No payment gateway or billing implemented.

---

## 💻 Live Interactive Browser Demo

Try FLEUVI directly in your browser without installing the Android application.

### 🌸 [LAUNCH FLEUVI WEB DEMO](https://shreyaaa19.github.io/FLEUVI/)

The browser demo lets visitors explore:

- Onboarding experience.
- Home dashboard.
- Period calendar.
- Daily tracking.
- Care Hub.
- Personal diary.
- Reminder screens.
- PIN lock and privacy settings.

**Browser Demo Privacy Notice:**
- Demo data stays in the browser used for testing.
- Browser storage is different from Android Keystore encryption.
- Avoid entering real or sensitive menstrual health information.
- Clearing browser data may erase demo records.
- Android-only features such as biometric authentication and real background notifications are not available in the browser.

---

## 🛠️ Technology Used

| Technology | Purpose |
|---|---|
| Flutter 3.44.4 | Application framework |
| Dart 3.12.2 | Programming language |
| Material 3 | UI design |
| Google Fonts | Typography |
| flutter_secure_storage | Secure Android local storage |
| flutter_local_notifications | Android notifications |
| timezone | Notification scheduling |
| local_auth | Biometric authentication |
| crypto | Secure hashing |
| share_plus | Sharing and export |
| path_provider | File management |
| Git & GitHub | Version control |
| GitHub Pages | Web demo hosting |
| GitHub Actions | Automated web deployment |

**Supported platforms:** Android and Web browser.

---

## 📂 Project Structure

```text
FLEUVI/
├── android/                  # Android configuration
├── web/                      # Flutter Web configuration
├── assets/                   # Branding and artwork
├── lib/
│   ├── main.dart             # Application entry point
│   ├── app.dart              # Root application and routing
│   ├── core/                 # Theme, colours and reusable widgets
│   ├── data/                 # Models, repositories and services
│   └── features/             # Application feature modules
├── test/                     # Automated tests
├── .github/
│   └── workflows/            # GitHub Actions deployment
├── pubspec.yaml              # Dependencies and metadata
└── README.md                 # Project documentation
```

---

## 🚀 How to Run FLEUVI Locally

### Requirements
- Flutter SDK.
- Dart SDK.
- Android Studio or a suitable code editor.
- Android phone or emulator.

### 1. Clone the repository

```bash
git clone https://github.com/shreyaaa19/FLEUVI.git
```

### 2. Open the project folder

```bash
cd FLEUVI
```

### 3. Check your Flutter setup

```bash
flutter doctor
```

### 4. Install dependencies

```bash
flutter pub get
```

### 5. Run automated tests

```bash
flutter test --no-test-assets
```

### 6. Run the Android application

Connect your Android device with USB debugging enabled.

```bash
flutter run
```

### 7. Run the Web application locally

```bash
flutter run -d chrome
```

---

## 📱 Build the Android APK

Run:

```bash
flutter build apk --release
```

APK output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Transfer the APK to your Android device and install it.

---

## 🌐 Build the Flutter Web Version

Run:

```bash
flutter build web --release --base-href "/FLEUVI/"
```

The generated browser application is located in:

```text
build/web/
```

The live web version is hosted using GitHub Pages and deployed through GitHub Actions.

---

## 🔐 Privacy & Security

FLEUVI is designed with privacy in mind.

- Android health records are stored locally.
- No cloud accounts are required.
- No advertising or third-party tracking is included.
- No payment gateway is implemented.
- Exported JSON records exclude PIN and recovery-code hashes.
- Browser demo data is stored separately in browser storage.

Users should avoid entering sensitive personal health information when exploring the public browser demo.

---

## ⚠️ Known Limitations

- The Android release APK currently uses debug signing keys and is intended for personal testing, not direct Google Play publication.
- No cloud backup or multi-device synchronization is implemented.
- Android notification delivery may be delayed by device battery optimization.
- Browser demo notifications do not provide guaranteed Android-style background alarms.
- Browser storage does not provide the same security guarantees as Android Keystore.
- Biometric authentication and Android Recent Apps privacy protection are Android-specific.
- Google Fonts may require internet access on first use.
- The first 12 months free information is informational only; no billing system is implemented.
- Cycle and ovulation predictions are estimates, not medical guarantees.

---

## 💗 Project Vision

FLEUVI aims to make menstrual health tracking simpler, more comfortable and accessible through thoughtful design, useful reminders, educational resources and privacy-conscious technology.

**Your flow, your glow. 🌸**

---

## 👩‍💻 Developer

**GitHub:** [@shreyaaa19](https://github.com/shreyaaa19)

**Project Repository:** [FLEUVI on GitHub](https://github.com/shreyaaa19/FLEUVI)

**Live Interactive Demo:** [Try FLEUVI](https://shreyaaa19.github.io/FLEUVI/)

---

<p align="center">
  Made with 💗 and Flutter
</p>
