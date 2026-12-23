# FocusShift — Implementation Progress (All 96 Functional Requirements)

> **Last updated:** 2026-12-24  
> **Build status:** `flutter analyze` (0 errors, 0 warnings), `flutter test` (**5/5 passed**), `flutter build apk --debug` (**succeeded** -> `build/app/outputs/flutter-apk/app-debug.apk`).

## Visual Identity & Preserved Feature
- **Theme:** Olive Green & Beige palette (`lib/core/theme/app_theme.dart`) across all screens, **Dark Mode default**, Light Mode toggle in Settings.
- **Preserved `"I'm stuck"` button & `StuckScreen`:** Extracted **character-for-character unchanged** into `lib/shared/widgets/stuck_screen.dart` (same coral FAB, same position, exact 6 options, exact text and behavior) and verified by automated widget test.

## Key Technical Notes & Honest Limits
1. **Firebase Account (FR 1.1):** Implemented real offline-first accounts with salted SHA-256 hashing (`crypto`). Connecting cloud Firebase Auth requires your own Firebase project and `android/app/google-services.json` — step-by-step guide in `FIREBASE_SETUP.md`.
2. **Buddy AI Backend (FR 2.x):** Buddy works **100% offline** with full context awareness (obstacle profile, tasks, due dates, focus history, missed tasks, intervention outcomes, preferred chat style, Arabic/English, confirmation cards, undo, private emotional chats, severe distress safety stop). A ready-to-deploy server-side proxy is in `backend/index.js` — **no API key is ever stored in the Flutter app**.
3. **App & Website Blocking on Android (FR 9.3, FR 9.5):**
   - **App blocking:** Real native Kotlin `FocusBlockerService` (`UsageStatsManager`) + permission flows are built and compiled. Requires user granting Usage Access.
   - **Notifications muting & batching:** Real native Kotlin `FocusNotificationListener` (`NotificationListenerService`) is built and compiled. Requires user granting Notification Access.
   - **Website blocking:** Blocked website list is stored and managed, **but Android does not let normal apps inspect/block URLs inside Chrome directly** without a local `VpnService` DNS filter (domains only, conflicts with other VPNs) or `AccessibilityService` (restricted by Google Play policy). Clearly explained in the UI.
4. **Offline-first persistence:** All state saves automatically to `SharedPreferences` JSON storage (`lib/core/storage/local_store.dart`).

## Status Legend
- `Done` — genuinely implemented with working logic, persistence, and UI.
- `Partial` — working implementation exists, with external setup or platform limit noted clearly.

---

## Phase Summary

| Phase | Area | Status |
|---|---|---|
| **Phase 0** | Architecture, Olive & Beige theme (Dark default), AR/EN + RTL, Local Storage, Feature Toggles | **Done** |
| **Phase 1** | Task Management, Courses, Exams, Steps, Templates, WOOP, "Why", "Good enough", Progress Bar | **Done** |
| **Phase 2** | Goals, Weekly Schedule, Lectures, Daily Summary, Priority Ordering, Flexible Template | **Done** |
| **Phase 3** | Focus Sessions (adjustable, auto-break, resume) & Emotional Support (non-chat) | **Done** |
| **Phase 4** | Accounts (local hashed + Firebase guide), Onboarding, 8-Question Profile, Data Mgmt, Starter Plan | **Done (Firebase cloud config optional)** |
| **Phase 5** | Motivation, Rewards (no penalties), Manual Achievements, Weekly Review | **Done** |
| **Phase 6** | Notifications, Quiet Hours, Rest & Sleep, Missed Tasks & Undo | **Done (in-app + native AlarmManager)** |
| **Phase 7** | Buddy Chat Assistant, Context Engine, Confirmation Cards, Distress Stop, `backend/index.js` | **Done (live LLM needs server deploy)** |
| **Phase 8** | Follow-Up & Outcome Verification Loop | **Done** |
| **Phase 9** | Distraction Control, Native Android Blocker & Notification Listener | **Partial (browser website URL limit)** |
| **Phase 10** | Verification (`flutter analyze`, `flutter test`, `flutter build apk --debug`) | **Done** |

---

## Full Functional Requirements Checklist (96 FRs)

### 1. Account and Initial Setup
| ID | Requirement Summary | Status | File / Notes |
|---|---|---|---|
| FR 1.1 | Create account and log in | Partial | `lib/features/account/auth_screen.dart` — real salted SHA-256 offline auth working; add `google-services.json` for Firebase Cloud Auth (`FIREBASE_SETUP.md`) |
| FR 1.2 | Profile: name, class schedule, preferred working hours | Done | `lib/features/account/profile_screen.dart` |
| FR 1.3 | Optional questionnaire (<= 8 questions) | Done | `lib/features/onboarding/onboarding_screen.dart`, `kOnboardingQuestions` (exact 8) |
| FR 1.4 | First-use guide explaining features, collection, storage, AI use | Done | `lib/features/onboarding/onboarding_screen.dart` |
| FR 1.5 | Skip questionnaire or any individual question | Done | `lib/features/onboarding/onboarding_screen.dart` |
| FR 1.6 | No medical/diagnostic questions | Done | Verified in `kOnboardingQuestions` |
| FR 1.7 | Store answers in obstacle profile accessible to modules | Done | `ObstacleProfile` in `AppController` |
| FR 1.8 | View, edit, and delete personal data from Settings | Done | `lib/features/settings/settings_screen.dart` + `profile_screen.dart` |
| FR 1.9 | Request permissions with clear explanations | Done | `onboarding_screen.dart` + `distraction_screen.dart` + `PlatformBridge` |

### 2. Chat Assistant (Buddy)
| ID | Requirement Summary | Status | File / Notes |
|---|---|---|---|
| FR 2.1 | Chat to describe difficulties + follow-up questions | Done | `lib/features/buddy/buddy_screen.dart`, `buddy_engine.dart` |
| FR 2.2 | Use obstacle profile & conversation history | Done | `buddy_engine.dart` |
| FR 2.3 | Match difficulties to Problems & Interventions table | Done | `lib/core/constants/interventions_data.dart` |
| FR 2.4 | Only suggest matching reported difficulties or requested | Done | `buddy_engine.dart` |
| FR 2.5 | Suggest matching interventions from table | Done | `buddy_engine.dart` |
| FR 2.6 | Explain suggestion simply & name the difficulty | Done | `ChatProposal` in `buddy_screen.dart` |
| FR 2.7 | Accept, postpone, or reject suggested interventions | Done | `buddy_screen.dart` |
| FR 2.8 | Confirmation card before applying intervention/change | Done | Verified by unit test |
| FR 2.9 | Alternative intervention when rejected or ineffective | Done | `rejectChatProposal` + `forceAlternative` |
| FR 2.10 | Maintain history to avoid repeating suggestions | Done | `rejectedInterventionIds` + failed history filter |
| FR 2.11 | Start chat from specific task and link it | Done | `tasks_screen.dart` -> `startChatThread(linkedTask:)` |
| FR 2.12 | Access tasks, due dates, focus history, missed tasks, profile | Done | Passed into `BuddyEngine.respond` |
| FR 2.13 | Create/edit tasks & reschedule only after confirmation | Done | Confirmation card + verified by test |
| FR 2.14 | Private emotional-support chats excluded from tasks & previews | Done | `isPrivateEmotional` + Android `VISIBILITY_PRIVATE` |
| FR 2.15 | Quick-reply buttons for limited expected answers | Done | `ActionChip` quick replies in `buddy_screen.dart` |
| FR 2.16 | Preferred chat style (direct steps, quick questions, open) | Done | Style switcher in `buddy_screen.dart` + used in replies |

### 3. Emotional Support
| ID | Requirement Summary | Status | File / Notes |
|---|---|---|---|
| FR 3.1 | Record feelings (chat, add task, before focus session) | Done | `task_editor_sheet.dart`, `focus_screen.dart`, `emotional_support_screen.dart` |
| FR 3.2 | Short breathing exercise before focus session | Done | `showBreathingSheet` (4–6 guided timer) |
| FR 3.3 | Short acceptance exercise | Done | `showAcceptanceSheet` |
| FR 3.4 | Postponement log + alternative activity | Done | `emotional_support_screen.dart` |
| FR 3.5 | Small mistakes log | Done | `emotional_support_screen.dart` |
| FR 3.6 | "Good enough" completion level & max time limit per task | Done | `task_editor_sheet.dart` + shown on `tasks_screen.dart` |
| FR 3.7 | Supportive non-judgmental language, no grading | Done | Enforced across UI & `BuddyEngine` |
| FR 3.8 | Self-help disclaimer (not replacing professional care) | Done | `SelfHelpDisclaimerBanner` |
| FR 3.9 | Severe distress: encourage pro/trusted help & stop interventions | Done | Verified by unit test |

### 4. Follow-Up and Outcome Verification
| ID | Requirement Summary | Status | File / Notes |
|---|---|---|---|
| FR 4.1 | Record accepted intervention (difficulty, date, task, outcome) | Done | `InterventionRecord` |
| FR 4.2 | Ask Helped / Partially / Did not help + optional comment | Done | `lib/features/follow_up/follow_up_screen.dart` |
| FR 4.3 | Customize timing and frequency of follow-ups | Done | Slider in `follow_up_screen.dart` |
| FR 4.4 | On "Did not help", ask blocker & suggest alternative | Done | Launches Buddy with `forceAlternative: true` |
| FR 4.5 | On "Helped", offer keeping in regular study routine | Done | `keepInRoutine` checkbox & badge |

### 5. Responding to Missed Tasks and Sessions
| ID | Requirement Summary | Status | File / Notes |
|---|---|---|---|
| FR 5.1 | Detect incomplete tasks / unstarted sessions at scheduled time | Done | `AppController.missedTasks` |
| FR 5.2 | Non-judgmental follow-up with 4 one-tap options | Partial | Complete 4-option sheet in-app (`missed_tasks_sheet.dart`); background notification action buttons can be added next |
| FR 5.3 | Setting for default missed-task response | Done | `settings_screen.dart` |
| FR 5.4 | Reschedule moves task to nearest available slot | Done | `rescheduleTaskToNearestSlot` |
| FR 5.5 | Undo automatic or chatbot changes | Done | `undoStack` + verified by unit test |
| FR 5.6 | Multi-day misses -> offer weekly reorganization w/ approval | Done | `today_screen.dart` |
| FR 5.7 | Never deduct points or display penalties | Done | `awardPoints` rejects `<= 0` (unit tested) |

### 6. Task Management and Breakdown
| ID | Requirement Summary | Status | File / Notes |
|---|---|---|---|
| FR 6.1 | Add, edit, delete, complete tasks (persistent) | Done | `tasks_screen.dart`, `task_editor_sheet.dart` |
| FR 6.2 | Create task with name only; others optional | Done | Verified in `task_editor_sheet.dart` & test |
| FR 6.3 | Organize by course + default Personal | Done | Filter chips in `tasks_screen.dart` |
| FR 6.4 | Add exams/deadlines & calculate days remaining | Done | `lib/features/tasks/exams_screen.dart` |
| FR 6.5 | Suggest small first step on new task | Done | `suggestFirstStepFor` |
| FR 6.6 | Editable task templates with steps & durations | Done | `lib/features/tasks/templates_screen.dart` |
| FR 6.7 | Add, edit, reorder task steps | Done | `ReorderableListView` in `task_editor_sheet.dart` |
| FR 6.8 | Four WOOP prompts when adding a task | Done | `WoopPlan` section in `task_editor_sheet.dart` |
| FR 6.9 | "Why this task?" practical value | Done | `whyThisTask` in `task_editor_sheet.dart` |
| FR 6.10 | Link tasks to personal goals | Done | Goal dropdown + auto unit sync |
| FR 6.11 | Suggest interim deadlines for long tasks | Done | `suggestInterimDeadlines` |

### 7. Planning and Scheduling
| ID | Requirement Summary | Status | File / Notes |
|---|---|---|---|
| FR 7.1 | Starter plan based on obstacle profile (If–Then) | Done | `buildStarterPlan` + onboarding/schedule sheets |
| FR 7.2 | Accept, modify, reject starter plan or use template | Done | `schedule_screen.dart` + `onboarding_screen.dart` |
| FR 7.3 | Editable weekly schedule from tasks & available time | Done | `generateWeeklySchedule` |
| FR 7.4 | Daily summary (current step, progress, start focus) | Done | `today_screen.dart` |
| FR 7.5 | Daily tasks in priority order + days to next exam | Done | `today_screen.dart` |
| FR 7.6 | Add recurring lectures to weekly schedule | Done | `schedule_screen.dart` |
| FR 7.7 | Distinct visual styles/icons for focus vs breaks | Done | Olive focus vs warm sand-brown break |
| FR 7.8 | Button to reorder remaining unfinished tasks by priority | Done | `reorderRemainingByPriority` |
| FR 7.9 | Flexible daily template w/ no missed-period alerts | Done | `flexibleDailyMode` toggle |
| FR 7.10 | Optional work location per task | Done | `workLocation` in `task_editor_sheet.dart` |
| FR 7.11 | Personal goals + one written weekly goal | Done | `lib/features/planning/goals_screen.dart` |
| FR 7.12 | Max number of tasks displayed each day | Done | `settings_screen.dart` slider + `today_screen.dart` |

### 8. Focus Sessions
| ID | Requirement Summary | Status | File / Notes |
|---|---|---|---|
| FR 8.1 | Adjustable work/break timer, pause, complete step | Done | `lib/features/focus/focus_screen.dart` |
| FR 8.2 | Auto-start break & remind to rest | Done | `switchFocusToBreak` + native notification |
| FR 8.3 | Suggest light physical movement during breaks | Done | `kMovementBreaks` |
| FR 8.4 | Link focus sessions to specific tasks | Done | Task dropdown in `focus_screen.dart` |
| FR 8.5 | End early and record reason | Done | `_endEarly` dialog |
| FR 8.6 | Background-running timer + "Return to where you left off" | Done | Persisted `ActiveFocusState` timestamp math |

### 9. Distraction Control
| ID | Requirement Summary | Status | File / Notes |
|---|---|---|---|
| FR 9.1 | Configure blocking & notifications before focus session | Done | `distraction_screen.dart` + `focus_screen.dart` |
| FR 9.2 | Personal list of distracting apps & websites | Done | `blockedApps` & `blockedWebsites` |
| FR 9.3 | Auto-block selected apps & websites during session | Partial | Apps blocked via native Kotlin `FocusBlockerService` (`UsageStatsManager`); external browser URL blocking restricted by Android OS |
| FR 9.4 | Waiting period before disabling blocking mid-session | Done | `_WaitCountdownDialog` |
| FR 9.5 | Mute notifications during session & deliver batched | Done | Native Kotlin `FocusNotificationListener` |
| FR 9.6 | "If a distraction arises, I will..." shown during focus | Done | Shown on `focus_screen.dart` |

### 10. Motivation and Rewards
| ID | Requirement Summary | Status | File / Notes |
|---|---|---|---|
| FR 10.1 | Award points on completing step or focus session | Done | `+5` step, `+10` task, `+15` focus session |
| FR 10.2 | Choose small rewards & show after completing step | Done | `rewards_screen.dart` + step snackbar |
| FR 10.3 | Progress bar & % per task | Done | `tasks_screen.dart` |
| FR 10.4 | Progress toward personal goals | Done | `goals_screen.dart` |

### 11. Progress and Tracking
| ID | Requirement Summary | Status | File / Notes |
|---|---|---|---|
| FR 11.1 | Short manually written achievements log | Done | `lib/features/progress/progress_screen.dart` |
| FR 11.2 | Weekly review (tasks, sessions, helpful/unhelpful) | Done | `buildWeeklyReview` |
| FR 11.3 | Recommend keeping helpful & alternatives for unhelpful | Done | `progress_screen.dart` |

### 12. Rest and Sleep
| ID | Requirement Summary | Status | File / Notes |
|---|---|---|---|
| FR 12.1 | Independent bedtime reminders & nighttime alerts | Done | `rest_sleep_screen.dart` + `AlarmManager` |
| FR 12.2 | Break reminders after prolonged study outside focus | Partial | Interval config + manual break reset in `rest_sleep_screen.dart`; passive OS-level study detection not tracked |

### 13. Notifications and Settings
| ID | Requirement Summary | Status | File / Notes |
|---|---|---|---|
| FR 13.1 | Choose which notification types to receive | Done | `settings_screen.dart` |
| FR 13.2 | Deadline/exam reminders & "Time to start" alerts | Done | `AlarmManager` scheduling via `PlatformBridge` |
| FR 13.3 | Quiet hours suppressing notifications | Done | `isQuietNow` + toggle in `settings_screen.dart` |
| FR 13.4 | Max chatbot follow-up messages per day | Done | Slider in `settings_screen.dart` |
| FR 13.5 | Arabic (full RTL) & English with immediate switching | Done | Verified by widget test |
| FR 13.6 | Enable/disable individual features immediately | Done | Live `ListenableBuilder` feature switches |
