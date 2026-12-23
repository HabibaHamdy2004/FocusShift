import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../constants/interventions_data.dart';
import '../models/app_models.dart';
import '../storage/local_store.dart';
import 'buddy_engine.dart';
import 'platform_bridge.dart';

/// Central offline-first state controller for FocusShift.
/// Persists all data automatically to LocalStore so everything survives restart.
class AppController extends ChangeNotifier {
  AppController(this._store) {
    _loadAll();
  }

  static const _storageKey = 'focusshift_state_v1';

  final LocalStore _store;

  UserAccount? account;
  bool isSignedIn = false;
  UserProfile profile = UserProfile();
  ObstacleProfile obstacleProfile = ObstacleProfile();
  AppSettings settings = AppSettings();

  List<TaskItem> tasks = [];
  List<ExamItem> exams = [];
  List<TaskTemplate> templates = [];
  List<PersonalGoal> goals = [];
  List<RecurringLecture> lectures = [];
  List<ScheduleBlock> scheduleBlocks = [];
  List<FocusSessionRecord> focusHistory = [];
  ActiveFocusState? activeFocus;
  List<MoodEntry> moods = [];
  List<PostponeLog> postponeLogs = [];
  List<MistakeLog> mistakeLogs = [];
  List<InterventionRecord> interventions = [];
  List<RewardItem> rewards = [];
  int points = 0; // FR 10.1 & FR 5.7: NEVER deducted!
  List<AchievementEntry> achievements = [];
  List<ChatThread> chatThreads = [];
  List<UndoRecord> undoStack = [];
  List<MutedNotificationItem> batchedNotifications = [];
  DateTime? lastStudyBreakReminder;
  bool isBuddyTyping = false;

  void _loadAll() {
    final data = _store.readJson(_storageKey);
    if (data == null) {
      _seedInitialData();
      _persist();
      return;
    }

    if (data['account'] is Map<String, dynamic>) {
      account = UserAccount.fromJson(data['account'] as Map<String, dynamic>);
    }
    isSignedIn = data['isSignedIn'] as bool? ?? (account != null);
    if (data['profile'] is Map<String, dynamic>) {
      profile = UserProfile.fromJson(data['profile'] as Map<String, dynamic>);
    }
    if (data['obstacleProfile'] is Map<String, dynamic>) {
      obstacleProfile =
          ObstacleProfile.fromJson(data['obstacleProfile'] as Map<String, dynamic>);
    }
    if (data['settings'] is Map<String, dynamic>) {
      settings = AppSettings.fromJson(data['settings'] as Map<String, dynamic>);
    }

    tasks = _readList(data['tasks'], TaskItem.fromJson);
    exams = _readList(data['exams'], ExamItem.fromJson);
    templates = _readList(data['templates'], TaskTemplate.fromJson);
    if (templates.isEmpty) templates = defaultTaskTemplates();
    goals = _readList(data['goals'], PersonalGoal.fromJson);
    lectures = _readList(data['lectures'], RecurringLecture.fromJson);
    scheduleBlocks = _readList(data['scheduleBlocks'], ScheduleBlock.fromJson);
    focusHistory = _readList(data['focusHistory'], FocusSessionRecord.fromJson);
    if (data['activeFocus'] is Map<String, dynamic>) {
      activeFocus =
          ActiveFocusState.fromJson(data['activeFocus'] as Map<String, dynamic>);
    }
    moods = _readList(data['moods'], MoodEntry.fromJson);
    postponeLogs = _readList(data['postponeLogs'], PostponeLog.fromJson);
    mistakeLogs = _readList(data['mistakeLogs'], MistakeLog.fromJson);
    interventions = _readList(data['interventions'], InterventionRecord.fromJson);
    rewards = _readList(data['rewards'], RewardItem.fromJson);
    if (rewards.isEmpty) rewards = defaultRewards();
    points = data['points'] as int? ?? 0;
    achievements = _readList(data['achievements'], AchievementEntry.fromJson);
    chatThreads = _readList(data['chatThreads'], ChatThread.fromJson);
    undoStack = _readList(data['undoStack'], UndoRecord.fromJson);
    _ensureDefaultChatThread();
  }

  List<T> _readList<T>(dynamic raw, T Function(Map<String, dynamic>) parser) {
    if (raw is! List) return [];
    return raw.whereType<Map<String, dynamic>>().map(parser).toList();
  }

  void _seedInitialData() {
    // Preserve the exact 3 starter tasks from the original FocusShift app!
    tasks = [
      TaskItem(
        id: 'seed_1',
        title: 'Study Chapter 3: Linked Lists',
        course: 'Data Structures',
        priority: TaskPriority.high,
        expectedEffortMinutes: 45,
        firstStepSuggestion: 'Open Chapter 3 and read only the first heading.',
        steps: [
          TaskStep(title: 'Read overview & definitions', estimatedMinutes: 10),
          TaskStep(title: 'Trace one linked list example', estimatedMinutes: 20),
          TaskStep(title: 'Solve 2 practice questions', estimatedMinutes: 15),
        ],
      ),
      TaskItem(
        id: 'seed_2',
        title: 'Submit Calculus assignment',
        course: 'Calculus 2',
        priority: TaskPriority.high,
        expectedEffortMinutes: 30,
        firstStepSuggestion: 'Open the assignment PDF and read Question 1.',
        dueDate: DateTime.now().add(const Duration(days: 2)),
      ),
      TaskItem(
        id: 'seed_3',
        title: 'Organize study notes',
        course: 'Personal',
        done: true,
        priority: TaskPriority.low,
      ),
    ];
    templates = defaultTaskTemplates();
    rewards = defaultRewards();
    _ensureDefaultChatThread();
  }

  void _ensureDefaultChatThread() {
    if (chatThreads.isEmpty) {
      chatThreads.add(
        ChatThread(
          id: 'default_buddy',
          title: 'Buddy',
          messages: [
            ChatMessage(
              isUser: false,
              text: settings.languageCode == 'ar'
                  ? 'أهلاً بيك في بادي! أنا مساعد دعم ذاتي للمذاكرة (مش بديل عن المختصين).\nإيه اللي معطلك النهاردة؟'
                  : 'Welcome to Buddy! I offer self-help study support (not a replacement for professional care).\nWhat is getting in your way today?',
              quickReplies: settings.languageCode == 'ar'
                  ? [
                      'مش عارف أبدأ منين',
                      'المهمة كبيرة أوي',
                      'متوتر أو قلقان',
                      'الموبايل بيشتّتني',
                    ]
                  : [
                      "I don't know where to start",
                      'Task feels too big',
                      'Feeling worried',
                      'Phone distraction',
                    ],
            ),
          ],
        ),
      );
    }
  }

  Future<void> _persist() async {
    await _store.writeJson(_storageKey, {
      'account': account?.toJson(),
      'isSignedIn': isSignedIn,
      'profile': profile.toJson(),
      'obstacleProfile': obstacleProfile.toJson(),
      'settings': settings.toJson(),
      'tasks': tasks.map((e) => e.toJson()).toList(),
      'exams': exams.map((e) => e.toJson()).toList(),
      'templates': templates.map((e) => e.toJson()).toList(),
      'goals': goals.map((e) => e.toJson()).toList(),
      'lectures': lectures.map((e) => e.toJson()).toList(),
      'scheduleBlocks': scheduleBlocks.map((e) => e.toJson()).toList(),
      'focusHistory': focusHistory.map((e) => e.toJson()).toList(),
      'activeFocus': activeFocus?.toJson(),
      'moods': moods.map((e) => e.toJson()).toList(),
      'postponeLogs': postponeLogs.map((e) => e.toJson()).toList(),
      'mistakeLogs': mistakeLogs.map((e) => e.toJson()).toList(),
      'interventions': interventions.map((e) => e.toJson()).toList(),
      'rewards': rewards.map((e) => e.toJson()).toList(),
      'points': points,
      'achievements': achievements.map((e) => e.toJson()).toList(),
      'chatThreads': chatThreads.map((e) => e.toJson()).toList(),
      'undoStack': undoStack.take(20).map((e) => e.toJson()).toList(),
    });
  }

  void _commit() {
    notifyListeners();
    _persist();
  }

  // ── Account (FR 1.1) — salted SHA-256 local auth; Firebase adapter ready ──
  String _hashPassword(String salt, String password) {
    final bytes = utf8.encode('$salt::$password');
    return sha256.convert(bytes).toString();
  }

  String _randomSalt() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String? createAccount({required String name, required String email, required String password}) {
    final cleanEmail = email.trim().toLowerCase();
    if (!cleanEmail.contains('@') || password.length < 6) {
      return settings.languageCode == 'ar'
          ? 'اكتب إيميل صحيح وباسورد 6 حروف على الأقل.'
          : 'Enter a valid email and a password of at least 6 characters.';
    }
    final salt = _randomSalt();
    account = UserAccount(
      id: newId('usr'),
      email: cleanEmail,
      salt: salt,
      passwordHash: _hashPassword(salt, password),
      createdAt: DateTime.now(),
    );
    if (name.trim().isNotEmpty) profile.name = name.trim();
    isSignedIn = true;
    _commit();
    return null;
  }

  String? signIn({required String email, required String password}) {
    final acc = account;
    if (acc == null) {
      return settings.languageCode == 'ar'
          ? 'مفيش حساب محفوظ لسه. اعمل حساب جديد الأول.'
          : 'No account found on this device yet. Create one first.';
    }
    final matchEmail = acc.email == email.trim().toLowerCase();
    final matchHash = acc.passwordHash == _hashPassword(acc.salt, password);
    if (!matchEmail || !matchHash) {
      return settings.languageCode == 'ar'
          ? 'الإيميل أو الباسورد مش صح.'
          : 'Incorrect email or password.';
    }
    isSignedIn = true;
    _commit();
    return null;
  }

  void signOut() {
    isSignedIn = false;
    _commit();
  }

  void continueAsGuest() {
    isSignedIn = true;
    _commit();
  }

  // ── Profile & Onboarding (FR 1.2–1.8) ──
  void updateProfile({
    String? name,
    String? classScheduleSummary,
    String? preferredWorkStart,
    String? preferredWorkEnd,
    int? defaultFocusMinutes,
    int? defaultBreakMinutes,
    ChatStyle? chatStyle,
    String? weeklyWrittenGoal,
  }) {
    if (name != null) profile.name = name.trim().isEmpty ? profile.name : name.trim();
    if (classScheduleSummary != null) profile.classScheduleSummary = classScheduleSummary;
    if (preferredWorkStart != null) profile.preferredWorkStart = preferredWorkStart;
    if (preferredWorkEnd != null) profile.preferredWorkEnd = preferredWorkEnd;
    if (defaultFocusMinutes != null) profile.defaultFocusMinutes = defaultFocusMinutes;
    if (defaultBreakMinutes != null) profile.defaultBreakMinutes = defaultBreakMinutes;
    if (chatStyle != null) profile.chatStyle = chatStyle;
    if (weeklyWrittenGoal != null) profile.weeklyWrittenGoal = weeklyWrittenGoal;
    _commit();
  }

  void saveObstacleProfile(Map<String, String> answers, {bool skipped = false}) {
    obstacleProfile = ObstacleProfile(
      answers: Map<String, String>.from(answers),
      completed: !skipped,
      skipped: skipped,
      updatedAt: DateTime.now(),
    );
    final styleAns = answers['q8_style'];
    if (styleAns != null) {
      profile.chatStyle = ChatStyle.values.firstWhere(
        (e) => e.name == styleAns,
        orElse: () => profile.chatStyle,
      );
    }
    final bestTime = answers['q7_best_time'];
    if (bestTime == 'morning') {
      profile.preferredWorkStart = '08:00';
      profile.preferredWorkEnd = '13:00';
    } else if (bestTime == 'afternoon') {
      profile.preferredWorkStart = '13:00';
      profile.preferredWorkEnd = '19:00';
    } else if (bestTime == 'evening') {
      profile.preferredWorkStart = '18:00';
      profile.preferredWorkEnd = '23:00';
    }
    settings.onboardingCompleted = true;
    _commit();
  }

  void finishOnboarding() {
    settings.onboardingCompleted = true;
    _commit();
  }

  /// FR 1.8: Delete ALL personal data.
  Future<void> deleteAllPersonalData() async {
    await _store.clearAll();
    account = null;
    isSignedIn = false;
    profile = UserProfile(name: 'Student');
    obstacleProfile = ObstacleProfile();
    settings = AppSettings();
    tasks = [];
    exams = [];
    templates = defaultTaskTemplates();
    goals = [];
    lectures = [];
    scheduleBlocks = [];
    focusHistory = [];
    activeFocus = null;
    moods = [];
    postponeLogs = [];
    mistakeLogs = [];
    interventions = [];
    rewards = defaultRewards();
    points = 0;
    achievements = [];
    chatThreads = [];
    undoStack = [];
    _ensureDefaultChatThread();
    notifyListeners();
  }

  // ── Settings (FR 13.1–13.6) ──
  void updateSettings(void Function(AppSettings s) mutator) {
    mutator(settings);
    _commit();
  }

  void setDarkMode(bool dark) {
    settings.isDarkMode = dark;
    _commit();
  }

  void setLanguage(String code) {
    settings.languageCode = code;
    _commit();
  }

  // ── Tasks & Breakdown (FR 6.1–6.11, FR 3.6, FR 7.10, FR 10.3) ──
  String suggestFirstStepFor(String title) {
    final t = title.toLowerCase();
    if (t.contains('read') || t.contains('chapter') || t.contains('study') || t.contains('مذاكرة') || t.contains('فصل')) {
      return settings.languageCode == 'ar'
          ? 'افتح المحتوى واقرأ أول عنوان فقط (دقيقتين).'
          : 'Open your material and read only the first heading (2 min).';
    }
    if (t.contains('write') || t.contains('essay') || t.contains('report') || t.contains('assignment') || t.contains('واجب') || t.contains('تقرير')) {
      return settings.languageCode == 'ar'
          ? 'افتح الملف واكتب سطر العنوان و3 نقاط سريعة.'
          : 'Open the file and write the title plus 3 rough bullet points.';
    }
    return settings.languageCode == 'ar'
        ? 'جهّز أدواتك واشتغل لمدة دقيقتين فقط كبداية.'
        : 'Set up your workspace and try just 2 minutes to start.';
  }

  List<InterimDeadline> suggestInterimDeadlines(DateTime dueDate, String title) {
    final now = DateTime.now();
    final totalDays = dueDate.difference(now).inDays;
    if (totalDays < 4) return [];
    final isAr = settings.languageCode == 'ar';
    return [
      InterimDeadline(
        label: isAr ? 'ملخص أو تقسيم البداية' : 'Outline & starter notes',
        dueDate: now.add(Duration(days: (totalDays * 0.33).round().clamp(1, totalDays - 1))),
      ),
      InterimDeadline(
        label: isAr ? 'نسخة أولية كاملة' : 'Rough complete draft',
        dueDate: now.add(Duration(days: (totalDays * 0.7).round().clamp(2, totalDays - 1))),
      ),
      InterimDeadline(
        label: isAr ? 'مراجعة سريعة "كفاية وحلو"' : '"Good enough" final check',
        dueDate: dueDate.subtract(const Duration(days: 1)),
      ),
    ];
  }

  void addTask(TaskItem task, {bool pushUndo = false, String? undoDesc}) {
    if (task.course.trim().isEmpty) task.course = 'Personal';
    if (task.firstStepSuggestion.isEmpty) {
      task.firstStepSuggestion = suggestFirstStepFor(task.title);
    }
    tasks.insert(0, task);
    if (pushUndo) {
      _pushUndo(UndoRecord(
        description: undoDesc ?? 'Added "${task.title}"',
        actionType: 'task_create',
        snapshot: {'taskId': task.id},
      ));
    }
    if (task.dueDate != null && settings.notifDeadlines) {
      _scheduleTaskReminder(task);
    }
    _commit();
  }

  void updateTask(TaskItem updated, {bool pushUndo = false, String? undoDesc}) {
    final idx = tasks.indexWhere((t) => t.id == updated.id);
    if (idx == -1) return;
    if (pushUndo) {
      _pushUndo(UndoRecord(
        description: undoDesc ?? 'Updated "${tasks[idx].title}"',
        actionType: 'task_update',
        snapshot: {'task': tasks[idx].toJson()},
      ));
    }
    tasks[idx] = updated;
    _commit();
  }

  void deleteTask(String id) {
    final idx = tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final removed = tasks.removeAt(idx);
    _pushUndo(UndoRecord(
      description: 'Deleted "${removed.title}"',
      actionType: 'task_delete',
      snapshot: {'task': removed.toJson(), 'index': idx},
    ));
    _commit();
  }

  void toggleTaskDone(String id) {
    final t = tasks.where((e) => e.id == id).firstOrNull;
    if (t == null) return;
    t.done = !t.done;
    if (t.done) {
      _syncLinkedGoal(t.linkedGoalId, 1);
      awardPoints(10); // FR 10.1
    } else {
      _syncLinkedGoal(t.linkedGoalId, -1);
    }
    _commit();
  }

  /// Returns reward message if step newly completed so UI can show small reward (FR 10.2).
  RewardItem? toggleStepDone(String taskId, String stepId) {
    final t = tasks.where((e) => e.id == taskId).firstOrNull;
    if (t == null) return null;
    final s = t.steps.where((e) => e.id == stepId).firstOrNull;
    if (s == null) return null;
    s.done = !s.done;
    RewardItem? reward;
    if (s.done) {
      awardPoints(5);
      if (settings.featureRewards && rewards.isNotEmpty) {
        reward = rewards[focusHistory.length % rewards.length];
      }
      if (t.steps.every((e) => e.done)) {
        t.done = true;
        _syncLinkedGoal(t.linkedGoalId, 1);
      }
    }
    _commit();
    return reward;
  }

  void reorderTaskSteps(String taskId, int oldIndex, int newIndex) {
    final t = tasks.where((e) => e.id == taskId).firstOrNull;
    if (t == null) return;
    if (newIndex > oldIndex) newIndex--;
    final item = t.steps.removeAt(oldIndex);
    t.steps.insert(newIndex, item);
    _commit();
  }

  void reorderRemainingByPriority() {
    final done = tasks.where((t) => t.done).toList();
    final open = tasks.where((t) => !t.done).toList()
      ..sort((a, b) {
        final p = a.priority.index.compareTo(b.priority.index);
        if (p != 0) return p;
        if (a.dueDate != null && b.dueDate != null) {
          return a.dueDate!.compareTo(b.dueDate!);
        }
        if (a.dueDate != null) return -1;
        if (b.dueDate != null) return 1;
        return 0;
      });
    tasks = [...open, ...done];
    _commit();
  }

  void _syncLinkedGoal(String? goalId, int delta) {
    if (goalId == null) return;
    final g = goals.where((e) => e.id == goalId).firstOrNull;
    if (g != null) {
      g.completedUnits = (g.completedUnits + delta).clamp(0, g.targetUnits * 10);
    }
  }

  void _scheduleTaskReminder(TaskItem task) {
    if (task.dueDate == null) return;
    final remindAt = task.dueDate!.subtract(const Duration(hours: 2));
    if (settings.isQuietNow(remindAt)) return;
    PlatformBridge.scheduleNotification(
      id: task.id.hashCode & 0x7FFFFFFF,
      title: settings.languageCode == 'ar' ? 'تذكير بموعد مهمة' : 'Deadline coming up',
      body: task.title,
      triggerAt: remindAt,
    );
  }

  List<String> get courseNames {
    final set = <String>{'Personal'};
    for (final t in tasks) {
      if (t.course.trim().isNotEmpty) set.add(t.course.trim());
    }
    for (final e in exams) {
      if (e.course.trim().isNotEmpty) set.add(e.course.trim());
    }
    for (final l in lectures) {
      if (l.course.trim().isNotEmpty) set.add(l.course.trim());
    }
    return set.toList();
  }

  // ── Exams (FR 6.4) ──
  void addExam(ExamItem exam) {
    exams.add(exam);
    exams.sort((a, b) => a.date.compareTo(b.date));
    if (settings.notifDeadlines) {
      PlatformBridge.scheduleNotification(
        id: exam.id.hashCode & 0x7FFFFFFF,
        title: settings.languageCode == 'ar' ? 'تذكير بامتحان قريب' : 'Exam coming up',
        body: '${exam.title} (${exam.course})',
        triggerAt: exam.date.subtract(const Duration(days: 1)),
      );
    }
    _commit();
  }

  void deleteExam(String id) {
    exams.removeWhere((e) => e.id == id);
    _commit();
  }

  ExamItem? get nextExam {
    final now = DateTime.now();
    final upcoming = exams.where((e) => e.daysRemaining(now) >= 0).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return upcoming.isEmpty ? null : upcoming.first;
  }

  // ── Templates (FR 6.6) ──
  void saveTemplate(TaskTemplate tpl) {
    final idx = templates.indexWhere((e) => e.id == tpl.id);
    if (idx >= 0) {
      templates[idx] = tpl;
    } else {
      templates.add(tpl);
    }
    _commit();
  }

  void deleteTemplate(String id) {
    templates.removeWhere((e) => e.id == id);
    _commit();
  }

  // ── Goals (FR 7.11, FR 10.4) ──
  void addGoal(PersonalGoal goal) {
    goals.add(goal);
    _commit();
  }

  void updateGoal(PersonalGoal updated) {
    final idx = goals.indexWhere((g) => g.id == updated.id);
    if (idx >= 0) goals[idx] = updated;
    _commit();
  }

  void deleteGoal(String id) {
    goals.removeWhere((g) => g.id == id);
    _commit();
  }

  // ── Lectures & Schedule (FR 7.1–7.9) ──
  void addLecture(RecurringLecture lecture) {
    lectures.add(lecture);
    _commit();
  }

  void deleteLecture(String id) {
    lectures.removeWhere((l) => l.id == id);
    _commit();
  }

  void addScheduleBlock(ScheduleBlock block) {
    scheduleBlocks.add(block);
    _commit();
  }

  void deleteScheduleBlock(String id) {
    scheduleBlocks.removeWhere((b) => b.id == id);
    _commit();
  }

  /// Generates editable weekly schedule from open tasks, lectures & preferred work hours (FR 7.3).
  void generateWeeklySchedule({bool pushUndo = true}) {
    if (pushUndo) {
      _pushUndo(UndoRecord(
        description: settings.languageCode == 'ar' ? 'توليد الجدول الأسبوعي' : 'Generated weekly schedule',
        actionType: 'schedule_replace',
        snapshot: {
          'blocks': scheduleBlocks.map((e) => e.toJson()).toList(),
        },
      ));
    }

    final startHour = int.tryParse(profile.preferredWorkStart.split(':').first) ?? 9;
    final openTasks = tasks.where((t) => !t.done).toList()
      ..sort((a, b) => a.priority.index.compareTo(b.priority.index));
    final generated = <ScheduleBlock>[];
    var day = 1;
    var cursorHour = startHour;
    var cursorMin = 0;

    for (final task in openTasks) {
      // Avoid colliding with recurring lectures; bounded so it can never hang.
      var safety = 0;
      while (safety < 168 &&
          lectures.any((l) => l.weekday == day && l.startHour == cursorHour)) {
        cursorHour += 1;
        if (cursorHour > 20) {
          cursorHour = startHour;
          day = (day % 7) + 1;
        }
        safety += 1;
      }
      final workDur = task.expectedEffortMinutes?.clamp(15, 60) ?? profile.defaultFocusMinutes;
      generated.add(ScheduleBlock(
        title: task.title,
        weekday: day,
        startHour: cursorHour,
        startMinute: cursorMin,
        durationMinutes: workDur,
        linkedTaskId: task.id,
        ifThenNote: task.ifThenPlan.isNotEmpty ? task.ifThenPlan : settings.defaultIfThenPlan,
      ));
      // Distinct break block right after each focus block (FR 7.7)
      final breakStartMin = cursorMin + workDur;
      generated.add(ScheduleBlock(
        title: settings.languageCode == 'ar' ? 'استراحة وحركة خفيفة' : 'Short break & stretch',
        weekday: day,
        startHour: cursorHour + (breakStartMin ~/ 60),
        startMinute: breakStartMin % 60,
        durationMinutes: profile.defaultBreakMinutes,
        isBreak: true,
      ));

      cursorHour += 1;
      if (cursorHour > 20) {
        cursorHour = startHour;
        day = (day % 7) + 1;
      }
    }

    scheduleBlocks = generated;
    _commit();
  }

  /// FR 7.1: Builds an If–Then starter plan tailored to the user's obstacle profile.
  List<ScheduleBlock> buildStarterPlan() {
    final obs = obstacleProfile.topObstacles;
    final startHour = int.tryParse(profile.preferredWorkStart.split(':').first) ?? 9;
    final ifThen = obs.contains('distraction')
        ? 'If I want to open social media, then I will keep my phone out of reach for 15 min.'
        : obs.contains('start')
            ? 'If starting feels hard, then I will read just the first heading for 2 min.'
            : obs.contains('worry')
                ? 'If I feel anxious, then I will breathe 4–6 three times before starting.'
                : 'If I get stuck, then I will do one tiny 5-minute step.';

    final open = tasks.where((t) => !t.done).toList();
    final blocks = <ScheduleBlock>[];
    for (var i = 0; i < 3; i++) {
      final task = i < open.length ? open[i] : null;
      blocks.add(ScheduleBlock(
        title: task?.title ?? (settings.languageCode == 'ar' ? 'جلسة مذاكرة خفيفة' : 'Gentle starter session'),
        weekday: i + 1,
        startHour: startHour + i,
        startMinute: 0,
        durationMinutes: obs.contains('low_energy') ? 15 : profile.defaultFocusMinutes,
        linkedTaskId: task?.id,
        ifThenNote: ifThen,
      ));
      blocks.add(ScheduleBlock(
        title: settings.languageCode == 'ar' ? 'استراحة قصيرة' : 'Rest break',
        weekday: i + 1,
        startHour: startHour + i,
        startMinute: obs.contains('low_energy') ? 15 : profile.defaultFocusMinutes,
        durationMinutes: profile.defaultBreakMinutes,
        isBreak: true,
      ));
    }
    return blocks;
  }

  void applyStarterPlan(List<ScheduleBlock> blocks) {
    _pushUndo(UndoRecord(
      description: 'Applied starter plan',
      actionType: 'schedule_replace',
      snapshot: {'blocks': scheduleBlocks.map((e) => e.toJson()).toList()},
    ));
    scheduleBlocks = blocks;
    _commit();
  }

  // ── Focus Sessions (FR 8.1–8.6) ──
  void startFocusSession({
    required int workMinutes,
    required int breakMinutes,
    TaskItem? task,
    TaskStep? step,
    String moodBefore = '',
    String ifThenPlan = '',
  }) {
    final now = DateTime.now();
    final endAt = now.add(Duration(minutes: workMinutes));
    activeFocus = ActiveFocusState(
      startedAt: now,
      endAt: endAt,
      workMinutes: workMinutes,
      breakMinutes: breakMinutes,
      linkedTaskId: task?.id,
      linkedStepId: step?.id,
      moodBefore: moodBefore,
      ifThenPlan: ifThenPlan.isNotEmpty
          ? ifThenPlan
          : (task?.ifThenPlan.isNotEmpty == true ? task!.ifThenPlan : settings.defaultIfThenPlan),
    );
    if (moodBefore.isNotEmpty) {
      moods.insert(0, MoodEntry(feeling: moodBefore, context: 'pre_focus', taskId: task?.id));
    }
    if (settings.blockingEnabledDuringFocus && settings.featureDistractionControl) {
      PlatformBridge.startFocusBlocking(
        blockedApps: settings.blockedApps,
        blockedWebsites: settings.blockedWebsites,
        muteNotifications: settings.muteNotificationsDuringFocus,
        endAtMs: endAt.millisecondsSinceEpoch,
        ifThenPlan: activeFocus!.ifThenPlan,
      );
    }
    _commit();
  }

  void pauseOrResumeFocus() {
    final f = activeFocus;
    if (f == null) return;
    final now = DateTime.now();
    if (!f.isPaused) {
      f.pausedRemainingSeconds = f.remainingSeconds(now);
      f.isPaused = true;
    } else {
      f.endAt = now.add(Duration(seconds: f.pausedRemainingSeconds));
      f.isPaused = false;
    }
    _commit();
  }

  void switchFocusToBreak() {
    final f = activeFocus;
    if (f == null) return;
    final now = DateTime.now();
    // Log completed work period + award points (FR 10.1)
    if (!f.isBreak) {
      final task = f.linkedTaskId != null
          ? tasks.where((t) => t.id == f.linkedTaskId).firstOrNull
          : null;
      focusHistory.insert(
        0,
        FocusSessionRecord(
          startedAt: f.startedAt,
          endedAt: now,
          plannedMinutes: f.workMinutes,
          actualMinutes: f.workMinutes,
          completed: true,
          linkedTaskId: task?.id,
          linkedTaskTitle: task?.title,
          moodBefore: f.moodBefore,
        ),
      );
      awardPoints(15);
      f.isBreak = true;
      f.isPaused = false;
      f.endAt = now.add(Duration(minutes: f.breakMinutes));
      PlatformBridge.stopFocusBlocking();
      PlatformBridge.showNotification(
        id: 8001,
        title: settings.languageCode == 'ar' ? 'وقت الاستراحة!' : 'Time for a short break!',
        body: settings.languageCode == 'ar'
            ? 'أحسنت! قوم اتحرك واشرب مياه.'
            : 'Nice work! Stretch a little and drink some water.',
      );
    }
    _commit();
  }

  Future<void> finishOrStopFocus({bool completed = false, String earlyEndReason = ''}) async {
    final f = activeFocus;
    if (f == null) return;
    final now = DateTime.now();
    if (!f.isBreak) {
      final elapsed = now.difference(f.startedAt).inMinutes.clamp(0, f.workMinutes);
      final task = f.linkedTaskId != null
          ? tasks.where((t) => t.id == f.linkedTaskId).firstOrNull
          : null;
      focusHistory.insert(
        0,
        FocusSessionRecord(
          startedAt: f.startedAt,
          endedAt: now,
          plannedMinutes: f.workMinutes,
          actualMinutes: completed ? f.workMinutes : elapsed,
          completed: completed,
          linkedTaskId: task?.id,
          linkedTaskTitle: task?.title,
          earlyEndReason: earlyEndReason,
          moodBefore: f.moodBefore,
        ),
      );
      if (completed) awardPoints(15);
    }
    activeFocus = null;
    await PlatformBridge.stopFocusBlocking();
    batchedNotifications = await PlatformBridge.consumeBatchedNotifications();
    _commit();
  }

  // ── Emotional Support Logs (FR 3.1–3.5) ──
  void addMoodEntry(String feeling, String context, {String? taskId}) {
    moods.insert(0, MoodEntry(feeling: feeling, context: context, taskId: taskId));
    _commit();
  }

  void addPostponeLog(PostponeLog log) {
    postponeLogs.insert(0, log);
    _commit();
  }

  void addMistakeLog(MistakeLog log) {
    mistakeLogs.insert(0, log);
    _commit();
  }

  // ── Rewards & Achievements (FR 10.1–10.2, FR 11.1) ──
  void awardPoints(int amount) {
    if (amount <= 0) return; // FR 5.7: NEVER deduct points!
    points += amount;
  }

  void addReward(RewardItem item) {
    rewards.add(item);
    _commit();
  }

  void deleteReward(String id) {
    rewards.removeWhere((r) => r.id == id);
    _commit();
  }

  void claimReward(String id) {
    final r = rewards.where((e) => e.id == id).firstOrNull;
    if (r == null) return;
    r.timesClaimed += 1;
    // Keep points celebratory — never penalize balance below zero or deduct for missed tasks.
    _commit();
  }

  void addAchievement(String text) {
    if (text.trim().isEmpty) return;
    achievements.insert(0, AchievementEntry(text: text.trim()));
    _commit();
  }

  void deleteAchievement(String id) {
    achievements.removeWhere((a) => a.id == id);
    _commit();
  }

  // ── Missed Tasks & Undo (FR 5.1–5.7) ──
  List<TaskItem> get missedTasks {
    if (settings.flexibleDailyMode) return const []; // FR 7.9: no missed alerts in flexible mode
    final now = DateTime.now();
    return tasks.where((t) {
      if (t.done) return false;
      final due = t.scheduledStart ?? t.dueDate;
      return due != null && due.isBefore(now);
    }).toList();
  }

  bool get hasMultiDayMisses {
    final now = DateTime.now();
    final uniqueDays = missedTasks
        .map((t) {
          final d = t.scheduledStart ?? t.dueDate ?? now;
          return '${d.year}-${d.month}-${d.day}';
        })
        .toSet();
    return uniqueDays.length >= 2;
  }

  void rescheduleTaskToNearestSlot(String taskId) {
    final t = tasks.where((e) => e.id == taskId).firstOrNull;
    if (t == null) return;
    _pushUndo(UndoRecord(
      description: settings.languageCode == 'ar'
          ? 'إعادة جدولة "${t.title}"'
          : 'Rescheduled "${t.title}"',
      actionType: 'task_update',
      snapshot: {'task': t.toJson()},
    ));
    final now = DateTime.now();
    final startHour = int.tryParse(profile.preferredWorkStart.split(':').first) ?? 9;
    DateTime slot = DateTime(now.year, now.month, now.day, max(now.hour + 1, startHour));
    if (slot.hour > 21) {
      slot = DateTime(now.year, now.month, now.day + 1, startHour);
    }
    t.scheduledStart = slot;
    if (t.dueDate != null && t.dueDate!.isBefore(slot)) {
      t.dueDate = slot.add(const Duration(hours: 2));
    }
    _commit();
  }

  void makeTaskSmaller(String taskId) {
    final t = tasks.where((e) => e.id == taskId).firstOrNull;
    if (t == null) return;
    _pushUndo(UndoRecord(
      description: 'Broke down "${t.title}"',
      actionType: 'task_update',
      snapshot: {'task': t.toJson()},
    ));
    if (t.steps.isEmpty) {
      t.steps = [
        TaskStep(title: suggestFirstStepFor(t.title), estimatedMinutes: 5),
        TaskStep(title: settings.languageCode == 'ar' ? 'اعمل جزء صغير 10 دقايق' : 'Do one small 10-min piece', estimatedMinutes: 10),
        TaskStep(title: settings.languageCode == 'ar' ? 'راجع خطوة "كفاية وحلو"' : 'Quick "good enough" check', estimatedMinutes: 5),
      ];
    }
    t.dueDate = DateTime.now().add(const Duration(hours: 4));
    _commit();
  }

  void _pushUndo(UndoRecord record) {
    undoStack.insert(0, record);
    if (undoStack.length > 20) undoStack = undoStack.take(20).toList();
  }

  /// FR 5.5: Undo last automatic or chatbot change.
  bool undoLastChange() {
    if (undoStack.isEmpty) return false;
    final rec = undoStack.removeAt(0);
    switch (rec.actionType) {
      case 'task_create':
        tasks.removeWhere((t) => t.id == rec.snapshot['taskId']);
        break;
      case 'task_delete':
        final t = TaskItem.fromJson(rec.snapshot['task'] as Map<String, dynamic>);
        final idx = (rec.snapshot['index'] as int? ?? 0).clamp(0, tasks.length);
        tasks.insert(idx, t);
        break;
      case 'task_update':
        final old = TaskItem.fromJson(rec.snapshot['task'] as Map<String, dynamic>);
        final idx = tasks.indexWhere((t) => t.id == old.id);
        if (idx >= 0) tasks[idx] = old;
        break;
      case 'schedule_replace':
        final blocks = (rec.snapshot['blocks'] as List<dynamic>? ?? [])
            .map((e) => ScheduleBlock.fromJson(e as Map<String, dynamic>))
            .toList();
        scheduleBlocks = blocks;
        break;
    }
    _commit();
    return true;
  }

  // ── Follow-up & Intervention Outcomes (FR 4.1–4.5) ──
  void recordAcceptedIntervention({
    required String problemId,
    required String interventionId,
    required String interventionTitle,
    required String difficultyLabel,
    String? linkedTaskId,
    String? linkedTaskTitle,
  }) {
    final rec = InterventionRecord(
      problemId: problemId,
      interventionId: interventionId,
      interventionTitle: interventionTitle,
      difficultyLabel: difficultyLabel,
      status: InterventionStatus.accepted,
      linkedTaskId: linkedTaskId,
      linkedTaskTitle: linkedTaskTitle,
      followUpDueAt: DateTime.now().add(Duration(hours: settings.followUpDelayHours)),
    );
    interventions.insert(0, rec);
    _commit();
  }

  void updateInterventionOutcome({
    required String recordId,
    required InterventionOutcome outcome,
    String comment = '',
    String blockerReason = '',
    bool keepInRoutine = false,
  }) {
    final r = interventions.where((e) => e.id == recordId).firstOrNull;
    if (r == null) return;
    r.outcome = outcome;
    r.outcomeComment = comment;
    r.blockerReason = blockerReason;
    r.keptInRoutine = keepInRoutine;
    _commit();
  }

  List<InterventionRecord> get pendingFollowUps {
    final now = DateTime.now();
    return interventions
        .where((r) =>
            r.status == InterventionStatus.accepted &&
            r.outcome == InterventionOutcome.pending &&
            (r.followUpDueAt == null || r.followUpDueAt!.isBefore(now)))
        .toList();
  }

  // ── Buddy Chat (FR 2.1–2.16, FR 3.9) ──
  ChatThread startChatThread({
    TaskItem? linkedTask,
    bool isPrivateEmotional = false,
  }) {
    final thread = ChatThread(
      title: isPrivateEmotional
          ? (settings.languageCode == 'ar' ? 'مساحة خاصة للمشاعر' : 'Private emotional space')
          : (linkedTask != null ? linkedTask.title : 'Buddy'),
      linkedTaskId: linkedTask?.id,
      linkedTaskTitle: linkedTask?.title,
      isPrivateEmotional: isPrivateEmotional,
      messages: [
        ChatMessage(
          isUser: false,
          text: isPrivateEmotional
              ? (settings.languageCode == 'ar'
                  ? 'المحادثة دي خاصة تماماً ومش بتظهر في شاشات المهام أو الإشعارات.\nإيه اللي حاسس بيه دلوقتي؟'
                  : 'This chat is private — it will never appear on task screens or notification previews.\nHow are you feeling right now?')
              : linkedTask != null
                  ? (settings.languageCode == 'ar'
                      ? 'أنا جاهز أساعدك في "${linkedTask.title}". إيه أكتر حاجة معطّلاك فيها؟'
                      : 'I am here to help with "${linkedTask.title}". What feels hardest about it right now?')
                  : (settings.languageCode == 'ar'
                      ? 'إيه اللي معطّلك دلوقتي؟'
                      : 'What is getting in your way right now?'),
        ),
      ],
    );
    chatThreads.insert(0, thread);
    _commit();
    return thread;
  }

  Future<void> sendBuddyMessage(
    String threadId,
    String text, {
    bool forceAlternative = false,
  }) async {
    final thread = chatThreads.where((t) => t.id == threadId).firstOrNull;
    if (thread == null || text.trim().isEmpty) return;

    thread.messages.add(ChatMessage(isUser: true, text: text.trim()));
    thread.updatedAt = DateTime.now();
    isBuddyTyping = true;
    notifyListeners();

    final reply = await BuddyEngine.respond(
      userText: text.trim(),
      thread: thread,
      profile: profile,
      obstacleProfile: obstacleProfile,
      tasks: tasks,
      focusHistory: focusHistory,
      missedTasks: missedTasks,
      interventionHistory: interventions,
      settings: settings,
      isAr: settings.languageCode == 'ar',
      forceAlternative: forceAlternative,
    );

    if (reply.detectedProblemId != null) {
      thread.lastProblemId = reply.detectedProblemId;
    }
    if (reply.isDistressAlert) {
      thread.distressStopped = true;
    }
    thread.messages.add(
      ChatMessage(
        isUser: false,
        text: reply.text,
        quickReplies: reply.quickReplies,
        proposal: reply.proposal,
        isDistressAlert: reply.isDistressAlert,
      ),
    );
    isBuddyTyping = false;
    _commit();
  }

  /// Applies a confirmed proposal from Buddy's confirmation card (FR 2.7, FR 2.8, FR 2.13).
  void confirmChatProposal(String threadId, ChatProposal proposal) {
    final thread = chatThreads.where((t) => t.id == threadId).firstOrNull;
    proposal.status = InterventionStatus.accepted;
    switch (proposal.type) {
      case 'intervention':
        recordAcceptedIntervention(
          problemId: proposal.problemId,
          interventionId: proposal.interventionId,
          interventionTitle: proposal.title,
          difficultyLabel: proposal.difficultyLabel,
          linkedTaskId: proposal.payload['linkedTaskId'] as String?,
          linkedTaskTitle: proposal.payload['linkedTaskTitle'] as String?,
        );
        break;
      case 'create_task':
        final title = proposal.payload['title'] as String? ?? proposal.title;
        final course = proposal.payload['course'] as String? ?? 'Personal';
        addTask(
          TaskItem(title: title, course: course),
          pushUndo: true,
          undoDesc: 'Buddy added "$title"',
        );
        break;
      case 'reschedule_task':
        final taskId = proposal.payload['taskId'] as String?;
        if (taskId != null) rescheduleTaskToNearestSlot(taskId);
        break;
    }
    if (thread != null) {
      thread.messages.add(
        ChatMessage(
          isUser: false,
          text: settings.languageCode == 'ar'
              ? 'تمام! اتنفذ "${proposal.title}". تقدر تراجعه أو تتراجع عنه في أي وقت.'
              : 'Done! Applied "${proposal.title}". You can review or undo it anytime.',
        ),
      );
    }
    _commit();
  }

  void postponeChatProposal(ChatProposal proposal) {
    proposal.status = InterventionStatus.postponed;
    _commit();
  }

  Future<void> rejectChatProposal(String threadId, ChatProposal proposal) async {
    final thread = chatThreads.where((t) => t.id == threadId).firstOrNull;
    proposal.status = InterventionStatus.rejected;
    if (thread != null && proposal.interventionId.isNotEmpty) {
      thread.rejectedInterventionIds.add(proposal.interventionId);
    }
    _commit();
    if (thread != null && proposal.type == 'intervention') {
      await sendBuddyMessage(
        threadId,
        settings.languageCode == 'ar'
            ? 'مش مناسب دلوقتي، عايز بديل تاني'
            : 'Not a good fit right now, can we try an alternative?',
        forceAlternative: true,
      );
    }
  }

  // ── Rest & Sleep (FR 12.1–12.2) ──
  void markStudyBreakTaken() {
    lastStudyBreakReminder = DateTime.now();
    awardPoints(2);
    _commit();
  }

  // ── Weekly Review Stats (FR 11.2–11.3) ──
  Map<String, dynamic> buildWeeklyReview() {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    final completedTasks = tasks.where((t) => t.done).length;
    final sessions = focusHistory.where((s) => s.startedAt.isAfter(cutoff)).toList();
    final completedSessions = sessions.where((s) => s.completed).length;
    final totalFocusMinutes =
        sessions.fold<int>(0, (sum, s) => sum + s.actualMinutes);
    final helped = interventions
        .where((r) =>
            r.outcome == InterventionOutcome.helped ||
            r.outcome == InterventionOutcome.partiallyHelped)
        .toList();
    final unhelpful = interventions
        .where((r) => r.outcome == InterventionOutcome.didNotHelp)
        .toList();
    return {
      'completedTasks': completedTasks,
      'completedSessions': completedSessions,
      'totalFocusMinutes': totalFocusMinutes,
      'helped': helped,
      'unhelpful': unhelpful,
    };
  }
}
