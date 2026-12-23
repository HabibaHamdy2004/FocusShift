# FocusShift 🎯

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-brightgreen)](https://flutter.dev)

**FocusShift** is an executive-function companion and study management mobile application built with Flutter. It helps students and learners stay on track, overcome executive dysfunction (ADHD/procrastination), handle distractions, organize tasks, and maintain emotional well-being—all with an offline-first architecture, bilingual (Arabic & English) support, and an AI Buddy context engine.

---

## 🌟 Key Features

### 📋 1. Intelligent Task Management & WOOP Planning
- **Task Organization:** Categorize tasks by course or personal tag with "Why this task?" practical value notes.
- **WOOP Strategy:** Built-in **Wish, Outcome, Obstacle, Plan** framework for task execution.
- **Exam Countdown:** Track exam dates and calculate remaining preparation days automatically.
- **Task Templates:** Customizable multi-step templates for quick creation.
- **"Good Enough" Threshold:** Set maximum time limits and acceptable completion levels to counter perfectionism.

### 🤖 2. AI Buddy Assistant & Context Engine
- **Context-Aware Assistance:** Uses your tasks, due dates, focus history, and obstacle profile to offer tailored advice.
- **Safety First:** Supports private emotional chats excluded from preview history and includes emergency distress protocols.
- **Confirmation Cards:** All AI-suggested task changes require explicit user approval with single-tap undo.
- **Flexible Backend:** Operates 100% offline or links to a server proxy (`backend/index.js`).

### ⏱️ 3. Focus Sessions & Distraction Control
- **Customizable Timer:** Work/break focus sessions with auto-break switching and rest reminders.
- **Native Android App Blocking:** Integrated Kotlin `FocusBlockerService` (`UsageStatsManager`) to block distracting apps mid-session.
- **Notification Muting & Batching:** Kotlin `FocusNotificationListener` suppresses interruptions during deep focus and delivers them later.
- **Mid-Session Distraction Protocol:** Pre-set "If a distraction arises, I will..." prompts visible during active timers.

### 💚 4. Emotional Support & "I'm Stuck" Emergency Sheet
- **Instant Relief:** Persistent "I'm stuck" floating action button for quick guidance when overwhelmed.
- **Guided Exercises:** Interactive 4-6 second box breathing exercises and self-acceptance prompts.
- **Non-Judgmental Tracking:** Dedicated small-mistakes log and postponement tracking—**never** deducts points or penalizes missed sessions.

### 🌙 5. Rest, Sleep & Habit Tracking
- **Bedtime Reminders:** Customizable sleep alerts and quiet hours.
- **Weekly Review & Rewards:** Non-punitive reward points (+5 step, +10 task, +15 session) redeemable for self-chosen breaks.
- **Outcome Verification:** Follow-up system to track whether suggested interventions helped or need adjustment.

### 🌐 6. Bilingual (Arabic & English) & Olive Dark Theme
- **Full RTL & LTR:** Instant UI switching between Arabic and English with full RTL layout support.
- **Olive & Beige Palette:** Calming Dark-mode default visual identity designed to minimize cognitive strain.

---

## 🏗️ Architecture & Project Structure

```
lib/
├── app.dart                   # Application entry point & MaterialApp configuration
├── main.dart                  # Main initialization (local store, theme)
├── core/
│   ├── constants/             # Interventions data & strings
│   ├── l10n/                  # Localizations (AppStrings AR/EN)
│   ├── models/                # Core domain data models
│   ├── services/              # AppController, BuddyEngine, PlatformBridge
│   ├── storage/               # LocalStore (SharedPreferences JSON wrapper)
│   └── theme/                 # AppTheme (Olive Green & Beige Palette)
├── features/
│   ├── account/               # Profile & Offline/Firebase Authentication
│   ├── buddy/                 # AI Assistant Chat interface
│   ├── distraction/           # Native app blocking & notification controls
│   ├── emotional_support/     # Breathing, acceptance & delay tracking
│   ├── focus/                 # Active Focus Session timer & breaks
│   ├── follow_up/             # Intervention verification loops
│   ├── missed_tasks/          # Reorganization sheet for missed items
│   ├── onboarding/            # 8-Question profile setup guide
│   ├── planning/              # Goals, Weekly Schedule, & Today summary
│   ├── progress/              # Weekly review, achievements & rewards
│   ├── rest_sleep/            # Quiet hours & bedtime scheduler
│   ├── rewards/               # User-defined reward store
│   ├── settings/              # App settings, language & feature toggles
│   └── tasks/                 # Task list, Exams, Templates & Editor
└── shared/
    └── widgets/               # Reusable UI widgets & StuckScreen
```

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (`^3.14.3` or later)
- [Android Studio](https://developer.android.com/studio) or VS Code
- Android Device/Emulator (API 21+ for basic features, API 28+ for native app blocker)

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/HabibaHamdy2004/FocusShift.git
   cd FocusShift
   ```

2. **Get dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

---

## 🔒 Firebase & AI Backend Setup (Optional)

FocusShift operates **100% offline** out of the box with salted SHA-256 local authentication.

To connect your own Firebase project or deploy the AI proxy:
- Follow the step-by-step instructions in [FIREBASE_SETUP.md](FIREBASE_SETUP.md).
- The AI server proxy source code is available in [`backend/index.js`](backend/index.js).

---

## 🧪 Testing & Verification

Run the test suite to verify all core components and widget flows:

```bash
flutter test
```

Analyze code health:

```bash
flutter analyze
```
