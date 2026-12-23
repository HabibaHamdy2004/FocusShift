import 'package:flutter/foundation.dart';

/// Generates a lightweight unique ID without extra dependencies.
int _idCounter = 0;
String newId(String prefix) {
  _idCounter++;
  return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
}

enum ChatStyle { directSteps, quickQuestions, openConversation }

enum MissedTaskPolicy { askFirst, autoReschedule, openBuddy }

enum InterventionOutcome { pending, helped, partiallyHelped, didNotHelp }

enum InterventionStatus { suggested, accepted, postponed, rejected }

enum EnergyLevel { low, medium, high }

enum TaskPriority { high, medium, low }

/// FR 1.1: Offline-first account record (salted SHA-256 hash; Firebase-ready).
class UserAccount {
  UserAccount({
    required this.id,
    required this.email,
    required this.salt,
    required this.passwordHash,
    required this.createdAt,
    this.isFirebaseBacked = false,
  });

  final String id;
  final String email;
  final String salt;
  final String passwordHash;
  final DateTime createdAt;
  final bool isFirebaseBacked;

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'salt': salt,
        'passwordHash': passwordHash,
        'createdAt': createdAt.toIso8601String(),
        'isFirebaseBacked': isFirebaseBacked,
      };

  factory UserAccount.fromJson(Map<String, dynamic> j) => UserAccount(
        id: j['id'] as String,
        email: j['email'] as String,
        salt: j['salt'] as String,
        passwordHash: j['passwordHash'] as String,
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
        isFirebaseBacked: j['isFirebaseBacked'] as bool? ?? false,
      );
}

/// FR 1.2: User profile.
class UserProfile {
  UserProfile({
    this.name = 'Habiba',
    this.classScheduleSummary = '',
    this.preferredWorkStart = '09:00',
    this.preferredWorkEnd = '18:00',
    this.defaultFocusMinutes = 25,
    this.defaultBreakMinutes = 5,
    this.chatStyle = ChatStyle.directSteps,
    this.weeklyWrittenGoal = '',
  });

  String name;
  String classScheduleSummary;
  String preferredWorkStart; // HH:mm
  String preferredWorkEnd; // HH:mm
  int defaultFocusMinutes;
  int defaultBreakMinutes;
  ChatStyle chatStyle;
  String weeklyWrittenGoal;

  Map<String, dynamic> toJson() => {
        'name': name,
        'classScheduleSummary': classScheduleSummary,
        'preferredWorkStart': preferredWorkStart,
        'preferredWorkEnd': preferredWorkEnd,
        'defaultFocusMinutes': defaultFocusMinutes,
        'defaultBreakMinutes': defaultBreakMinutes,
        'chatStyle': chatStyle.name,
        'weeklyWrittenGoal': weeklyWrittenGoal,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        name: j['name'] as String? ?? 'Habiba',
        classScheduleSummary: j['classScheduleSummary'] as String? ?? '',
        preferredWorkStart: j['preferredWorkStart'] as String? ?? '09:00',
        preferredWorkEnd: j['preferredWorkEnd'] as String? ?? '18:00',
        defaultFocusMinutes: j['defaultFocusMinutes'] as int? ?? 25,
        defaultBreakMinutes: j['defaultBreakMinutes'] as int? ?? 5,
        chatStyle: ChatStyle.values.firstWhere(
          (e) => e.name == j['chatStyle'],
          orElse: () => ChatStyle.directSteps,
        ),
        weeklyWrittenGoal: j['weeklyWrittenGoal'] as String? ?? '',
      );
}

/// FR 1.3–1.7: Non-medical obstacle profile stored from optional <= 8 questionnaire.
class ObstacleProfile {
  ObstacleProfile({
    Map<String, String>? answers,
    this.completed = false,
    this.skipped = false,
    DateTime? updatedAt,
  })  : answers = answers ?? {},
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, String> answers;
  bool completed;
  bool skipped;
  DateTime updatedAt;

  List<String> get topObstacles {
    final out = <String>[];
    final start = answers['q1_start'];
    final size = answers['q2_size'];
    final worry = answers['q3_worry'];
    final perfect = answers['q4_perfect'];
    final phone = answers['q5_phone'];
    final energy = answers['q6_energy'];
    if (start == 'often' || start == 'sometimes') out.add('start');
    if (size == 'often' || size == 'sometimes') out.add('too_big');
    if (worry == 'often' || worry == 'sometimes') out.add('worry');
    if (perfect == 'often' || perfect == 'sometimes') out.add('perfectionism');
    if (phone == 'often' || phone == 'sometimes') out.add('distraction');
    if (energy == 'often' || energy == 'sometimes') out.add('low_energy');
    return out;
  }

  Map<String, dynamic> toJson() => {
        'answers': answers,
        'completed': completed,
        'skipped': skipped,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ObstacleProfile.fromJson(Map<String, dynamic> j) => ObstacleProfile(
        answers: (j['answers'] as Map<String, dynamic>?)
                ?.map((k, v) => MapEntry(k, v.toString())) ??
            {},
        completed: j['completed'] as bool? ?? false,
        skipped: j['skipped'] as bool? ?? false,
        updatedAt: DateTime.tryParse(j['updatedAt'] as String? ?? '') ?? DateTime.now(),
      );
}

/// FR 6.7: Individual task step with estimated minutes.
class TaskStep {
  TaskStep({
    String? id,
    required this.title,
    this.estimatedMinutes = 10,
    this.done = false,
  }) : id = id ?? newId('step');

  final String id;
  String title;
  int estimatedMinutes;
  bool done;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'estimatedMinutes': estimatedMinutes,
        'done': done,
      };

  factory TaskStep.fromJson(Map<String, dynamic> j) => TaskStep(
        id: j['id'] as String?,
        title: j['title'] as String? ?? '',
        estimatedMinutes: j['estimatedMinutes'] as int? ?? 10,
        done: j['done'] as bool? ?? false,
      );
}

/// FR 6.8: WOOP prompts (Wish, Outcome, Obstacle, Plan).
class WoopPlan {
  WoopPlan({this.wish = '', this.outcome = '', this.obstacle = '', this.plan = ''});

  String wish;
  String outcome;
  String obstacle;
  String plan;

  bool get isNotEmpty =>
      wish.isNotEmpty || outcome.isNotEmpty || obstacle.isNotEmpty || plan.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'wish': wish,
        'outcome': outcome,
        'obstacle': obstacle,
        'plan': plan,
      };

  factory WoopPlan.fromJson(Map<String, dynamic> j) => WoopPlan(
        wish: j['wish'] as String? ?? '',
        outcome: j['outcome'] as String? ?? '',
        obstacle: j['obstacle'] as String? ?? '',
        plan: j['plan'] as String? ?? '',
      );
}

/// FR 6.11: Suggested interim deadline for long tasks.
class InterimDeadline {
  InterimDeadline({
    String? id,
    required this.label,
    required this.dueDate,
    this.accepted = true,
  }) : id = id ?? newId('mid');

  final String id;
  String label;
  DateTime dueDate;
  bool accepted;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'dueDate': dueDate.toIso8601String(),
        'accepted': accepted,
      };

  factory InterimDeadline.fromJson(Map<String, dynamic> j) => InterimDeadline(
        id: j['id'] as String?,
        label: j['label'] as String? ?? '',
        dueDate: DateTime.tryParse(j['dueDate'] as String? ?? '') ?? DateTime.now(),
        accepted: j['accepted'] as bool? ?? true,
      );
}

/// FR 6.1–6.11, FR 3.6, FR 7.10, FR 10.3: Complete Task model.
class TaskItem {
  TaskItem({
    String? id,
    required this.title,
    this.course = 'Personal',
    this.done = false,
    this.dueDate,
    this.scheduledStart,
    this.scheduledDurationMinutes,
    this.expectedEffortMinutes,
    this.energyLevel,
    this.priority = TaskPriority.medium,
    this.workLocation = '',
    this.firstStepSuggestion = '',
    this.whyThisTask = '',
    this.goodEnoughDefinition = '',
    this.maxTimeLimitMinutes,
    this.linkedGoalId,
    this.feeling = '',
    this.ifThenPlan = '',
    List<TaskStep>? steps,
    WoopPlan? woop,
    List<InterimDeadline>? interimDeadlines,
    this.missedNotified = false,
    DateTime? createdAt,
  })  : id = id ?? newId('task'),
        steps = steps ?? [],
        woop = woop ?? WoopPlan(),
        interimDeadlines = interimDeadlines ?? [],
        createdAt = createdAt ?? DateTime.now();

  final String id;
  String title;
  String course;
  bool done;
  DateTime? dueDate;
  DateTime? scheduledStart;
  int? scheduledDurationMinutes;
  int? expectedEffortMinutes;
  EnergyLevel? energyLevel;
  TaskPriority priority;
  String workLocation;
  String firstStepSuggestion;
  String whyThisTask;
  String goodEnoughDefinition;
  int? maxTimeLimitMinutes;
  String? linkedGoalId;
  String feeling;
  String ifThenPlan;
  List<TaskStep> steps;
  WoopPlan woop;
  List<InterimDeadline> interimDeadlines;
  bool missedNotified;
  DateTime createdAt;

  double get progress {
    if (done) return 1.0;
    if (steps.isEmpty) return 0.0;
    final completed = steps.where((s) => s.done).length;
    return completed / steps.length;
  }

  int get progressPercent => (progress * 100).round();

  TaskStep? get nextStep {
    for (final s in steps) {
      if (!s.done) return s;
    }
    return null;
  }

  TaskItem clone() => TaskItem.fromJson(toJson());

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'course': course,
        'done': done,
        'dueDate': dueDate?.toIso8601String(),
        'scheduledStart': scheduledStart?.toIso8601String(),
        'scheduledDurationMinutes': scheduledDurationMinutes,
        'expectedEffortMinutes': expectedEffortMinutes,
        'energyLevel': energyLevel?.name,
        'priority': priority.name,
        'workLocation': workLocation,
        'firstStepSuggestion': firstStepSuggestion,
        'whyThisTask': whyThisTask,
        'goodEnoughDefinition': goodEnoughDefinition,
        'maxTimeLimitMinutes': maxTimeLimitMinutes,
        'linkedGoalId': linkedGoalId,
        'feeling': feeling,
        'ifThenPlan': ifThenPlan,
        'steps': steps.map((e) => e.toJson()).toList(),
        'woop': woop.toJson(),
        'interimDeadlines': interimDeadlines.map((e) => e.toJson()).toList(),
        'missedNotified': missedNotified,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TaskItem.fromJson(Map<String, dynamic> j) => TaskItem(
        id: j['id'] as String?,
        title: j['title'] as String? ?? '',
        course: j['course'] as String? ?? 'Personal',
        done: j['done'] as bool? ?? false,
        dueDate: j['dueDate'] != null ? DateTime.tryParse(j['dueDate'] as String) : null,
        scheduledStart: j['scheduledStart'] != null
            ? DateTime.tryParse(j['scheduledStart'] as String)
            : null,
        scheduledDurationMinutes: j['scheduledDurationMinutes'] as int?,
        expectedEffortMinutes: j['expectedEffortMinutes'] as int?,
        energyLevel: j['energyLevel'] != null
            ? EnergyLevel.values.firstWhere(
                (e) => e.name == j['energyLevel'],
                orElse: () => EnergyLevel.medium,
              )
            : null,
        priority: TaskPriority.values.firstWhere(
          (e) => e.name == j['priority'],
          orElse: () => TaskPriority.medium,
        ),
        workLocation: j['workLocation'] as String? ?? '',
        firstStepSuggestion: j['firstStepSuggestion'] as String? ?? '',
        whyThisTask: j['whyThisTask'] as String? ?? '',
        goodEnoughDefinition: j['goodEnoughDefinition'] as String? ?? '',
        maxTimeLimitMinutes: j['maxTimeLimitMinutes'] as int?,
        linkedGoalId: j['linkedGoalId'] as String?,
        feeling: j['feeling'] as String? ?? '',
        ifThenPlan: j['ifThenPlan'] as String? ?? '',
        steps: (j['steps'] as List<dynamic>?)
                ?.map((e) => TaskStep.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        woop: j['woop'] is Map<String, dynamic>
            ? WoopPlan.fromJson(j['woop'] as Map<String, dynamic>)
            : WoopPlan(),
        interimDeadlines: (j['interimDeadlines'] as List<dynamic>?)
                ?.map((e) => InterimDeadline.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        missedNotified: j['missedNotified'] as bool? ?? false,
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

/// FR 6.4: Exams and deadlines.
class ExamItem {
  ExamItem({
    String? id,
    required this.title,
    required this.course,
    required this.date,
    this.notes = '',
  }) : id = id ?? newId('exam');

  final String id;
  String title;
  String course;
  DateTime date;
  String notes;

  int daysRemaining(DateTime now) {
    final start = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    return target.difference(start).inDays;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'course': course,
        'date': date.toIso8601String(),
        'notes': notes,
      };

  factory ExamItem.fromJson(Map<String, dynamic> j) => ExamItem(
        id: j['id'] as String?,
        title: j['title'] as String? ?? '',
        course: j['course'] as String? ?? 'Personal',
        date: DateTime.tryParse(j['date'] as String? ?? '') ?? DateTime.now(),
        notes: j['notes'] as String? ?? '',
      );
}

/// FR 6.6: Editable task template with steps & durations.
class TaskTemplate {
  TaskTemplate({
    String? id,
    required this.name,
    required this.course,
    List<TaskStep>? steps,
  })  : id = id ?? newId('tpl'),
        steps = steps ?? [];

  final String id;
  String name;
  String course;
  List<TaskStep> steps;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'course': course,
        'steps': steps.map((e) => e.toJson()).toList(),
      };

  factory TaskTemplate.fromJson(Map<String, dynamic> j) => TaskTemplate(
        id: j['id'] as String?,
        name: j['name'] as String? ?? '',
        course: j['course'] as String? ?? 'Personal',
        steps: (j['steps'] as List<dynamic>?)
                ?.map((e) => TaskStep.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );
}

/// FR 7.11 & FR 10.4: Personal goal.
class PersonalGoal {
  PersonalGoal({
    String? id,
    required this.title,
    this.description = '',
    this.targetUnits = 5,
    this.completedUnits = 0,
  }) : id = id ?? newId('goal');

  final String id;
  String title;
  String description;
  int targetUnits;
  int completedUnits;

  double get progress =>
      targetUnits <= 0 ? 0.0 : (completedUnits / targetUnits).clamp(0.0, 1.0);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'targetUnits': targetUnits,
        'completedUnits': completedUnits,
      };

  factory PersonalGoal.fromJson(Map<String, dynamic> j) => PersonalGoal(
        id: j['id'] as String?,
        title: j['title'] as String? ?? '',
        description: j['description'] as String? ?? '',
        targetUnits: j['targetUnits'] as int? ?? 5,
        completedUnits: j['completedUnits'] as int? ?? 0,
      );
}

/// FR 7.6: Recurring lecture in weekly schedule.
class RecurringLecture {
  RecurringLecture({
    String? id,
    required this.title,
    required this.course,
    required this.weekday, // 1 = Mon .. 7 = Sun
    required this.startHour,
    required this.startMinute,
    required this.durationMinutes,
    this.location = '',
  }) : id = id ?? newId('lec');

  final String id;
  String title;
  String course;
  int weekday;
  int startHour;
  int startMinute;
  int durationMinutes;
  String location;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'course': course,
        'weekday': weekday,
        'startHour': startHour,
        'startMinute': startMinute,
        'durationMinutes': durationMinutes,
        'location': location,
      };

  factory RecurringLecture.fromJson(Map<String, dynamic> j) => RecurringLecture(
        id: j['id'] as String?,
        title: j['title'] as String? ?? '',
        course: j['course'] as String? ?? '',
        weekday: j['weekday'] as int? ?? 1,
        startHour: j['startHour'] as int? ?? 9,
        startMinute: j['startMinute'] as int? ?? 0,
        durationMinutes: j['durationMinutes'] as int? ?? 60,
        location: j['location'] as String? ?? '',
      );
}

/// FR 7.3 & FR 7.7: Schedule block (focus period vs break).
class ScheduleBlock {
  ScheduleBlock({
    String? id,
    required this.title,
    required this.weekday,
    required this.startHour,
    required this.startMinute,
    required this.durationMinutes,
    this.isBreak = false,
    this.linkedTaskId,
    this.ifThenNote = '',
  }) : id = id ?? newId('blk');

  final String id;
  String title;
  int weekday; // 1..7
  int startHour;
  int startMinute;
  int durationMinutes;
  bool isBreak;
  String? linkedTaskId;
  String ifThenNote;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'weekday': weekday,
        'startHour': startHour,
        'startMinute': startMinute,
        'durationMinutes': durationMinutes,
        'isBreak': isBreak,
        'linkedTaskId': linkedTaskId,
        'ifThenNote': ifThenNote,
      };

  factory ScheduleBlock.fromJson(Map<String, dynamic> j) => ScheduleBlock(
        id: j['id'] as String?,
        title: j['title'] as String? ?? '',
        weekday: j['weekday'] as int? ?? 1,
        startHour: j['startHour'] as int? ?? 10,
        startMinute: j['startMinute'] as int? ?? 0,
        durationMinutes: j['durationMinutes'] as int? ?? 25,
        isBreak: j['isBreak'] as bool? ?? false,
        linkedTaskId: j['linkedTaskId'] as String?,
        ifThenNote: j['ifThenNote'] as String? ?? '',
      );
}

/// FR 8.1–8.6: Completed / ended focus session record.
class FocusSessionRecord {
  FocusSessionRecord({
    String? id,
    required this.startedAt,
    required this.endedAt,
    required this.plannedMinutes,
    required this.actualMinutes,
    required this.completed,
    this.linkedTaskId,
    this.linkedTaskTitle,
    this.earlyEndReason = '',
    this.moodBefore = '',
  }) : id = id ?? newId('fs');

  final String id;
  DateTime startedAt;
  DateTime endedAt;
  int plannedMinutes;
  int actualMinutes;
  bool completed;
  String? linkedTaskId;
  String? linkedTaskTitle;
  String earlyEndReason;
  String moodBefore;

  Map<String, dynamic> toJson() => {
        'id': id,
        'startedAt': startedAt.toIso8601String(),
        'endedAt': endedAt.toIso8601String(),
        'plannedMinutes': plannedMinutes,
        'actualMinutes': actualMinutes,
        'completed': completed,
        'linkedTaskId': linkedTaskId,
        'linkedTaskTitle': linkedTaskTitle,
        'earlyEndReason': earlyEndReason,
        'moodBefore': moodBefore,
      };

  factory FocusSessionRecord.fromJson(Map<String, dynamic> j) => FocusSessionRecord(
        id: j['id'] as String?,
        startedAt: DateTime.tryParse(j['startedAt'] as String? ?? '') ?? DateTime.now(),
        endedAt: DateTime.tryParse(j['endedAt'] as String? ?? '') ?? DateTime.now(),
        plannedMinutes: j['plannedMinutes'] as int? ?? 25,
        actualMinutes: j['actualMinutes'] as int? ?? 0,
        completed: j['completed'] as bool? ?? false,
        linkedTaskId: j['linkedTaskId'] as String?,
        linkedTaskTitle: j['linkedTaskTitle'] as String?,
        earlyEndReason: j['earlyEndReason'] as String? ?? '',
        moodBefore: j['moodBefore'] as String? ?? '',
      );
}

/// FR 8.6: Running focus session state persisted so timer survives backgrounding/restart.
class ActiveFocusState {
  ActiveFocusState({
    required this.startedAt,
    required this.endAt,
    required this.workMinutes,
    required this.breakMinutes,
    this.isBreak = false,
    this.isPaused = false,
    this.pausedRemainingSeconds = 0,
    this.linkedTaskId,
    this.linkedStepId,
    this.moodBefore = '',
    this.ifThenPlan = '',
  });

  DateTime startedAt;
  DateTime endAt;
  int workMinutes;
  int breakMinutes;
  bool isBreak;
  bool isPaused;
  int pausedRemainingSeconds;
  String? linkedTaskId;
  String? linkedStepId;
  String moodBefore;
  String ifThenPlan;

  int remainingSeconds(DateTime now) {
    if (isPaused) return pausedRemainingSeconds.clamp(0, 999999);
    return endAt.difference(now).inSeconds.clamp(0, 999999);
  }

  Map<String, dynamic> toJson() => {
        'startedAt': startedAt.toIso8601String(),
        'endAt': endAt.toIso8601String(),
        'workMinutes': workMinutes,
        'breakMinutes': breakMinutes,
        'isBreak': isBreak,
        'isPaused': isPaused,
        'pausedRemainingSeconds': pausedRemainingSeconds,
        'linkedTaskId': linkedTaskId,
        'linkedStepId': linkedStepId,
        'moodBefore': moodBefore,
        'ifThenPlan': ifThenPlan,
      };

  factory ActiveFocusState.fromJson(Map<String, dynamic> j) => ActiveFocusState(
        startedAt: DateTime.tryParse(j['startedAt'] as String? ?? '') ?? DateTime.now(),
        endAt: DateTime.tryParse(j['endAt'] as String? ?? '') ?? DateTime.now(),
        workMinutes: j['workMinutes'] as int? ?? 25,
        breakMinutes: j['breakMinutes'] as int? ?? 5,
        isBreak: j['isBreak'] as bool? ?? false,
        isPaused: j['isPaused'] as bool? ?? false,
        pausedRemainingSeconds: j['pausedRemainingSeconds'] as int? ?? 0,
        linkedTaskId: j['linkedTaskId'] as String?,
        linkedStepId: j['linkedStepId'] as String?,
        moodBefore: j['moodBefore'] as String? ?? '',
        ifThenPlan: j['ifThenPlan'] as String? ?? '',
      );
}

/// FR 3.1: Mood check-in entry.
class MoodEntry {
  MoodEntry({
    String? id,
    required this.feeling,
    required this.context,
    this.taskId,
    DateTime? createdAt,
  })  : id = id ?? newId('mood'),
        createdAt = createdAt ?? DateTime.now();

  final String id;
  String feeling;
  String context; // chat | add_task | pre_focus | support
  String? taskId;
  DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'feeling': feeling,
        'context': context,
        'taskId': taskId,
        'createdAt': createdAt.toIso8601String(),
      };

  factory MoodEntry.fromJson(Map<String, dynamic> j) => MoodEntry(
        id: j['id'] as String?,
        feeling: j['feeling'] as String? ?? '',
        context: j['context'] as String? ?? 'support',
        taskId: j['taskId'] as String?,
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

/// FR 3.4: Postponement log.
class PostponeLog {
  PostponeLog({
    String? id,
    this.taskTitle = '',
    required this.situation,
    required this.thoughts,
    required this.feelings,
    required this.alternativeActivity,
    DateTime? createdAt,
  })  : id = id ?? newId('post'),
        createdAt = createdAt ?? DateTime.now();

  final String id;
  String taskTitle;
  String situation;
  String thoughts;
  String feelings;
  String alternativeActivity;
  DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'taskTitle': taskTitle,
        'situation': situation,
        'thoughts': thoughts,
        'feelings': feelings,
        'alternativeActivity': alternativeActivity,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PostponeLog.fromJson(Map<String, dynamic> j) => PostponeLog(
        id: j['id'] as String?,
        taskTitle: j['taskTitle'] as String? ?? '',
        situation: j['situation'] as String? ?? '',
        thoughts: j['thoughts'] as String? ?? '',
        feelings: j['feelings'] as String? ?? '',
        alternativeActivity: j['alternativeActivity'] as String? ?? '',
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

/// FR 3.5: Small mistakes log.
class MistakeLog {
  MistakeLog({
    String? id,
    required this.note,
    this.taskTitle = '',
    this.kindReframe = '',
    DateTime? createdAt,
  })  : id = id ?? newId('mst'),
        createdAt = createdAt ?? DateTime.now();

  final String id;
  String note;
  String taskTitle;
  String kindReframe;
  DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'note': note,
        'taskTitle': taskTitle,
        'kindReframe': kindReframe,
        'createdAt': createdAt.toIso8601String(),
      };

  factory MistakeLog.fromJson(Map<String, dynamic> j) => MistakeLog(
        id: j['id'] as String?,
        note: j['note'] as String? ?? '',
        taskTitle: j['taskTitle'] as String? ?? '',
        kindReframe: j['kindReframe'] as String? ?? '',
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

/// FR 4.1–4.5: Recorded intervention & outcome verification.
class InterventionRecord {
  InterventionRecord({
    String? id,
    required this.problemId,
    required this.interventionId,
    required this.interventionTitle,
    required this.difficultyLabel,
    this.status = InterventionStatus.accepted,
    this.outcome = InterventionOutcome.pending,
    this.outcomeComment = '',
    this.blockerReason = '',
    this.keptInRoutine = false,
    this.linkedTaskId,
    this.linkedTaskTitle,
    DateTime? acceptedAt,
    this.followUpDueAt,
  })  : id = id ?? newId('intv'),
        acceptedAt = acceptedAt ?? DateTime.now();

  final String id;
  String problemId;
  String interventionId;
  String interventionTitle;
  String difficultyLabel;
  InterventionStatus status;
  InterventionOutcome outcome;
  String outcomeComment;
  String blockerReason;
  bool keptInRoutine;
  String? linkedTaskId;
  String? linkedTaskTitle;
  DateTime acceptedAt;
  DateTime? followUpDueAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'problemId': problemId,
        'interventionId': interventionId,
        'interventionTitle': interventionTitle,
        'difficultyLabel': difficultyLabel,
        'status': status.name,
        'outcome': outcome.name,
        'outcomeComment': outcomeComment,
        'blockerReason': blockerReason,
        'keptInRoutine': keptInRoutine,
        'linkedTaskId': linkedTaskId,
        'linkedTaskTitle': linkedTaskTitle,
        'acceptedAt': acceptedAt.toIso8601String(),
        'followUpDueAt': followUpDueAt?.toIso8601String(),
      };

  factory InterventionRecord.fromJson(Map<String, dynamic> j) =>
      InterventionRecord(
        id: j['id'] as String?,
        problemId: j['problemId'] as String? ?? '',
        interventionId: j['interventionId'] as String? ?? '',
        interventionTitle: j['interventionTitle'] as String? ?? '',
        difficultyLabel: j['difficultyLabel'] as String? ?? '',
        status: InterventionStatus.values.firstWhere(
          (e) => e.name == j['status'],
          orElse: () => InterventionStatus.accepted,
        ),
        outcome: InterventionOutcome.values.firstWhere(
          (e) => e.name == j['outcome'],
          orElse: () => InterventionOutcome.pending,
        ),
        outcomeComment: j['outcomeComment'] as String? ?? '',
        blockerReason: j['blockerReason'] as String? ?? '',
        keptInRoutine: j['keptInRoutine'] as bool? ?? false,
        linkedTaskId: j['linkedTaskId'] as String?,
        linkedTaskTitle: j['linkedTaskTitle'] as String?,
        acceptedAt: DateTime.tryParse(j['acceptedAt'] as String? ?? '') ?? DateTime.now(),
        followUpDueAt: j['followUpDueAt'] != null
            ? DateTime.tryParse(j['followUpDueAt'] as String)
            : null,
      );
}

/// FR 10.2: Small user-chosen reward.
class RewardItem {
  RewardItem({
    String? id,
    required this.title,
    this.costPoints = 10,
    this.timesClaimed = 0,
  }) : id = id ?? newId('rwd');

  final String id;
  String title;
  int costPoints;
  int timesClaimed;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'costPoints': costPoints,
        'timesClaimed': timesClaimed,
      };

  factory RewardItem.fromJson(Map<String, dynamic> j) => RewardItem(
        id: j['id'] as String?,
        title: j['title'] as String? ?? '',
        costPoints: j['costPoints'] as int? ?? 10,
        timesClaimed: j['timesClaimed'] as int? ?? 0,
      );
}

/// FR 11.1: Manual achievements log entry.
class AchievementEntry {
  AchievementEntry({
    String? id,
    required this.text,
    DateTime? createdAt,
  })  : id = id ?? newId('ach'),
        createdAt = createdAt ?? DateTime.now();

  final String id;
  String text;
  DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AchievementEntry.fromJson(Map<String, dynamic> j) => AchievementEntry(
        id: j['id'] as String?,
        text: j['text'] as String? ?? '',
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

/// FR 2.1–2.16: Buddy chat message with optional proposal/confirmation card.
class ChatProposal {
  ChatProposal({
    required this.type, // intervention | create_task | edit_task | reschedule_task | weekly_reorg
    required this.title,
    required this.explanation,
    required this.difficultyLabel,
    this.problemId = '',
    this.interventionId = '',
    this.payload = const {},
    this.status = InterventionStatus.suggested,
  });

  final String type;
  final String title;
  final String explanation;
  final String difficultyLabel;
  final String problemId;
  final String interventionId;
  final Map<String, dynamic> payload;
  InterventionStatus status;

  Map<String, dynamic> toJson() => {
        'type': type,
        'title': title,
        'explanation': explanation,
        'difficultyLabel': difficultyLabel,
        'problemId': problemId,
        'interventionId': interventionId,
        'payload': payload,
        'status': status.name,
      };

  factory ChatProposal.fromJson(Map<String, dynamic> j) => ChatProposal(
        type: j['type'] as String? ?? 'intervention',
        title: j['title'] as String? ?? '',
        explanation: j['explanation'] as String? ?? '',
        difficultyLabel: j['difficultyLabel'] as String? ?? '',
        problemId: j['problemId'] as String? ?? '',
        interventionId: j['interventionId'] as String? ?? '',
        payload: (j['payload'] as Map<String, dynamic>?) ?? const {},
        status: InterventionStatus.values.firstWhere(
          (e) => e.name == j['status'],
          orElse: () => InterventionStatus.suggested,
        ),
      );
}

class ChatMessage {
  ChatMessage({
    String? id,
    required this.isUser,
    required this.text,
    DateTime? createdAt,
    this.quickReplies = const [],
    this.proposal,
    this.isDistressAlert = false,
  })  : id = id ?? newId('msg'),
        createdAt = createdAt ?? DateTime.now();

  final String id;
  final bool isUser;
  final String text;
  final DateTime createdAt;
  final List<String> quickReplies;
  final ChatProposal? proposal;
  final bool isDistressAlert;

  Map<String, dynamic> toJson() => {
        'id': id,
        'isUser': isUser,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
        'quickReplies': quickReplies,
        'proposal': proposal?.toJson(),
        'isDistressAlert': isDistressAlert,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        id: j['id'] as String?,
        isUser: j['isUser'] as bool? ?? false,
        text: j['text'] as String? ?? '',
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
        quickReplies: (j['quickReplies'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        proposal: j['proposal'] is Map<String, dynamic>
            ? ChatProposal.fromJson(j['proposal'] as Map<String, dynamic>)
            : null,
        isDistressAlert: j['isDistressAlert'] as bool? ?? false,
      );
}

class ChatThread {
  ChatThread({
    String? id,
    required this.title,
    this.linkedTaskId,
    this.linkedTaskTitle,
    this.isPrivateEmotional = false,
    this.distressStopped = false,
    this.lastProblemId,
    List<String>? rejectedInterventionIds,
    List<ChatMessage>? messages,
    DateTime? updatedAt,
  })  : id = id ?? newId('thr'),
        rejectedInterventionIds = rejectedInterventionIds ?? [],
        messages = messages ?? [],
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  String title;
  String? linkedTaskId;
  String? linkedTaskTitle;
  bool isPrivateEmotional; // FR 2.14
  bool distressStopped; // FR 3.9
  String? lastProblemId;
  List<String> rejectedInterventionIds;
  List<ChatMessage> messages;
  DateTime updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'linkedTaskId': linkedTaskId,
        'linkedTaskTitle': linkedTaskTitle,
        'isPrivateEmotional': isPrivateEmotional,
        'distressStopped': distressStopped,
        'lastProblemId': lastProblemId,
        'rejectedInterventionIds': rejectedInterventionIds,
        'messages': messages.map((e) => e.toJson()).toList(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ChatThread.fromJson(Map<String, dynamic> j) => ChatThread(
        id: j['id'] as String?,
        title: j['title'] as String? ?? 'Buddy',
        linkedTaskId: j['linkedTaskId'] as String?,
        linkedTaskTitle: j['linkedTaskTitle'] as String?,
        isPrivateEmotional: j['isPrivateEmotional'] as bool? ?? false,
        distressStopped: j['distressStopped'] as bool? ?? false,
        lastProblemId: j['lastProblemId'] as String?,
        rejectedInterventionIds: (j['rejectedInterventionIds'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        messages: (j['messages'] as List<dynamic>?)
                ?.map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        updatedAt: DateTime.tryParse(j['updatedAt'] as String? ?? '') ?? DateTime.now(),
      );
}

/// FR 5.5: Undoable automatic or chatbot action.
class UndoRecord {
  UndoRecord({
    String? id,
    required this.description,
    required this.actionType, // task_update | task_delete | task_create | schedule_replace
    required this.snapshot,
    DateTime? createdAt,
  })  : id = id ?? newId('undo'),
        createdAt = createdAt ?? DateTime.now();

  final String id;
  final String description;
  final String actionType;
  final Map<String, dynamic> snapshot;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'description': description,
        'actionType': actionType,
        'snapshot': snapshot,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UndoRecord.fromJson(Map<String, dynamic> j) => UndoRecord(
        id: j['id'] as String?,
        description: j['description'] as String? ?? '',
        actionType: j['actionType'] as String? ?? '',
        snapshot: (j['snapshot'] as Map<String, dynamic>?) ?? {},
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

/// FR 13.1–13.6, FR 4.3, FR 5.3, FR 7.12, FR 9.x, FR 12.x: All app settings.
class AppSettings {
  AppSettings({
    this.isDarkMode = true, // Dark Mode default as requested!
    this.languageCode = 'en',
    this.onboardingCompleted = false,
    this.aiDataConsentGiven = false,
    this.aiBackendUrl = '',
    this.maxDailyTasks = 5,
    this.flexibleDailyMode = false,
    this.missedTaskPolicy = MissedTaskPolicy.askFirst,
    this.followUpDelayHours = 24,
    this.followUpFrequencyDays = 3,
    this.maxBuddyFollowUpsPerDay = 2,
    this.buddyFollowUpsSentToday = 0,
    this.buddyFollowUpsDate = '',
    // Notification type toggles (FR 13.1, 13.2, 12.1, 12.2)
    this.notifDeadlines = true,
    this.notifStartAlerts = true,
    this.notifMissedTasks = true,
    this.notifFollowUps = true,
    this.notifBedtime = false,
    this.bedtimeHour = 23,
    this.bedtimeMinute = 0,
    this.notifNighttimeAlert = false,
    this.nighttimeAlertHour = 0,
    this.nighttimeAlertMinute = 30,
    this.notifStudyBreaks = true,
    this.studyBreakIntervalMinutes = 60,
    // Quiet hours (FR 13.3)
    this.quietHoursEnabled = false,
    this.quietStartHour = 23,
    this.quietEndHour = 7,
    // Distraction control (FR 9.1–9.6)
    this.blockingEnabledDuringFocus = false,
    this.muteNotificationsDuringFocus = true,
    this.disableWaitSeconds = 30,
    this.defaultIfThenPlan = 'If I feel the urge to check my phone, I will put it face down and finish one tiny step.',
    List<String>? blockedApps,
    List<String>? blockedWebsites,
    // Feature toggles (FR 13.6)
    this.featureRewards = true,
    this.featureEmotionalSupport = true,
    this.featureBuddy = true,
    this.featureDistractionControl = true,
    this.featureRestSleep = true,
    this.featureWeeklyReview = true,
    this.featureWoop = true,
  })  : blockedApps = blockedApps ??
            [
              'com.zhiliaoapp.musically', // TikTok
              'com.instagram.android',
              'com.facebook.katana',
              'com.twitter.android',
              'com.google.android.youtube',
            ],
        blockedWebsites = blockedWebsites ??
            ['youtube.com', 'instagram.com', 'tiktok.com', 'reddit.com'];

  bool isDarkMode;
  String languageCode;
  bool onboardingCompleted;
  bool aiDataConsentGiven;
  String aiBackendUrl;
  int maxDailyTasks;
  bool flexibleDailyMode;
  MissedTaskPolicy missedTaskPolicy;
  int followUpDelayHours;
  int followUpFrequencyDays;
  int maxBuddyFollowUpsPerDay;
  int buddyFollowUpsSentToday;
  String buddyFollowUpsDate;
  bool notifDeadlines;
  bool notifStartAlerts;
  bool notifMissedTasks;
  bool notifFollowUps;
  bool notifBedtime;
  int bedtimeHour;
  int bedtimeMinute;
  bool notifNighttimeAlert;
  int nighttimeAlertHour;
  int nighttimeAlertMinute;
  bool notifStudyBreaks;
  int studyBreakIntervalMinutes;
  bool quietHoursEnabled;
  int quietStartHour;
  int quietEndHour;
  bool blockingEnabledDuringFocus;
  bool muteNotificationsDuringFocus;
  int disableWaitSeconds;
  String defaultIfThenPlan;
  List<String> blockedApps;
  List<String> blockedWebsites;
  bool featureRewards;
  bool featureEmotionalSupport;
  bool featureBuddy;
  bool featureDistractionControl;
  bool featureRestSleep;
  bool featureWeeklyReview;
  bool featureWoop;

  bool isQuietNow(DateTime now) {
    if (!quietHoursEnabled) return false;
    final h = now.hour;
    if (quietStartHour < quietEndHour) {
      return h >= quietStartHour && h < quietEndHour;
    }
    return h >= quietStartHour || h < quietEndHour;
  }

  Map<String, dynamic> toJson() => {
        'isDarkMode': isDarkMode,
        'languageCode': languageCode,
        'onboardingCompleted': onboardingCompleted,
        'aiDataConsentGiven': aiDataConsentGiven,
        'aiBackendUrl': aiBackendUrl,
        'maxDailyTasks': maxDailyTasks,
        'flexibleDailyMode': flexibleDailyMode,
        'missedTaskPolicy': missedTaskPolicy.name,
        'followUpDelayHours': followUpDelayHours,
        'followUpFrequencyDays': followUpFrequencyDays,
        'maxBuddyFollowUpsPerDay': maxBuddyFollowUpsPerDay,
        'buddyFollowUpsSentToday': buddyFollowUpsSentToday,
        'buddyFollowUpsDate': buddyFollowUpsDate,
        'notifDeadlines': notifDeadlines,
        'notifStartAlerts': notifStartAlerts,
        'notifMissedTasks': notifMissedTasks,
        'notifFollowUps': notifFollowUps,
        'notifBedtime': notifBedtime,
        'bedtimeHour': bedtimeHour,
        'bedtimeMinute': bedtimeMinute,
        'notifNighttimeAlert': notifNighttimeAlert,
        'nighttimeAlertHour': nighttimeAlertHour,
        'nighttimeAlertMinute': nighttimeAlertMinute,
        'notifStudyBreaks': notifStudyBreaks,
        'studyBreakIntervalMinutes': studyBreakIntervalMinutes,
        'quietHoursEnabled': quietHoursEnabled,
        'quietStartHour': quietStartHour,
        'quietEndHour': quietEndHour,
        'blockingEnabledDuringFocus': blockingEnabledDuringFocus,
        'muteNotificationsDuringFocus': muteNotificationsDuringFocus,
        'disableWaitSeconds': disableWaitSeconds,
        'defaultIfThenPlan': defaultIfThenPlan,
        'blockedApps': blockedApps,
        'blockedWebsites': blockedWebsites,
        'featureRewards': featureRewards,
        'featureEmotionalSupport': featureEmotionalSupport,
        'featureBuddy': featureBuddy,
        'featureDistractionControl': featureDistractionControl,
        'featureRestSleep': featureRestSleep,
        'featureWeeklyReview': featureWeeklyReview,
        'featureWoop': featureWoop,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
        isDarkMode: j['isDarkMode'] as bool? ?? true,
        languageCode: j['languageCode'] as String? ?? 'en',
        onboardingCompleted: j['onboardingCompleted'] as bool? ?? false,
        aiDataConsentGiven: j['aiDataConsentGiven'] as bool? ?? false,
        aiBackendUrl: j['aiBackendUrl'] as String? ?? '',
        maxDailyTasks: j['maxDailyTasks'] as int? ?? 5,
        flexibleDailyMode: j['flexibleDailyMode'] as bool? ?? false,
        missedTaskPolicy: MissedTaskPolicy.values.firstWhere(
          (e) => e.name == j['missedTaskPolicy'],
          orElse: () => MissedTaskPolicy.askFirst,
        ),
        followUpDelayHours: j['followUpDelayHours'] as int? ?? 24,
        followUpFrequencyDays: j['followUpFrequencyDays'] as int? ?? 3,
        maxBuddyFollowUpsPerDay: j['maxBuddyFollowUpsPerDay'] as int? ?? 2,
        buddyFollowUpsSentToday: j['buddyFollowUpsSentToday'] as int? ?? 0,
        buddyFollowUpsDate: j['buddyFollowUpsDate'] as String? ?? '',
        notifDeadlines: j['notifDeadlines'] as bool? ?? true,
        notifStartAlerts: j['notifStartAlerts'] as bool? ?? true,
        notifMissedTasks: j['notifMissedTasks'] as bool? ?? true,
        notifFollowUps: j['notifFollowUps'] as bool? ?? true,
        notifBedtime: j['notifBedtime'] as bool? ?? false,
        bedtimeHour: j['bedtimeHour'] as int? ?? 23,
        bedtimeMinute: j['bedtimeMinute'] as int? ?? 0,
        notifNighttimeAlert: j['notifNighttimeAlert'] as bool? ?? false,
        nighttimeAlertHour: j['nighttimeAlertHour'] as int? ?? 0,
        nighttimeAlertMinute: j['nighttimeAlertMinute'] as int? ?? 30,
        notifStudyBreaks: j['notifStudyBreaks'] as bool? ?? true,
        studyBreakIntervalMinutes: j['studyBreakIntervalMinutes'] as int? ?? 60,
        quietHoursEnabled: j['quietHoursEnabled'] as bool? ?? false,
        quietStartHour: j['quietStartHour'] as int? ?? 23,
        quietEndHour: j['quietEndHour'] as int? ?? 7,
        blockingEnabledDuringFocus: j['blockingEnabledDuringFocus'] as bool? ?? false,
        muteNotificationsDuringFocus: j['muteNotificationsDuringFocus'] as bool? ?? true,
        disableWaitSeconds: j['disableWaitSeconds'] as int? ?? 30,
        defaultIfThenPlan: j['defaultIfThenPlan'] as String? ??
            'If I feel the urge to check my phone, I will put it face down and finish one tiny step.',
        blockedApps: (j['blockedApps'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList(),
        blockedWebsites: (j['blockedWebsites'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList(),
        featureRewards: j['featureRewards'] as bool? ?? true,
        featureEmotionalSupport: j['featureEmotionalSupport'] as bool? ?? true,
        featureBuddy: j['featureBuddy'] as bool? ?? true,
        featureDistractionControl: j['featureDistractionControl'] as bool? ?? true,
        featureRestSleep: j['featureRestSleep'] as bool? ?? true,
        featureWeeklyReview: j['featureWeeklyReview'] as bool? ?? true,
        featureWoop: j['featureWoop'] as bool? ?? true,
      );
}

@immutable
class MutedNotificationItem {
  const MutedNotificationItem({
    required this.appName,
    required this.title,
    required this.text,
    required this.timestampMs,
  });

  final String appName;
  final String title;
  final String text;
  final int timestampMs;
}
