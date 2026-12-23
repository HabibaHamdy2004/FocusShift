import 'dart:convert';
import 'dart:io';

import '../constants/interventions_data.dart';
import '../models/app_models.dart';

class BuddyReply {
  const BuddyReply({
    required this.text,
    this.quickReplies = const [],
    this.proposal,
    this.detectedProblemId,
    this.isDistressAlert = false,
  });

  final String text;
  final List<String> quickReplies;
  final ChatProposal? proposal;
  final String? detectedProblemId;
  final bool isDistressAlert;
}

/// Real context-aware Buddy study assistant (FR 2.1–2.16, FR 3.9).
/// Works 100% offline using the student's context, obstacle profile, and history.
/// Optionally connects to a user-hosted backend endpoint (never puts API keys in app).
class BuddyEngine {
  BuddyEngine._();

  static bool detectsSevereDistress(String input) {
    final lower = input.toLowerCase();
    return kSevereDistressKeywords.any((kw) => lower.contains(kw.toLowerCase()));
  }

  static Future<BuddyReply> respond({
    required String userText,
    required ChatThread thread,
    required UserProfile profile,
    required ObstacleProfile obstacleProfile,
    required List<TaskItem> tasks,
    required List<FocusSessionRecord> focusHistory,
    required List<TaskItem> missedTasks,
    required List<InterventionRecord> interventionHistory,
    required AppSettings settings,
    required bool isAr,
    bool forceAlternative = false,
  }) async {
    // FR 3.9: Severe distress safety rule ALWAYS runs first.
    if (detectsSevereDistress(userText)) {
      return BuddyReply(
        isDistressAlert: true,
        text: isAr
            ? 'أنا حاسس إنك بتمر بوقت صعب أوي، ومش لازم تشيل ده لوحدك.\nأنا أداة دعم ذاتي للمذاكرة بس ومقدرش أكون بديل عن مختص.\nمن فضلك كلم شخص بتثق فيه (أهلك أو صديق قريب) أو مختص/خط دعم نفسي دلوقتي.\nهوقف اقتراحات المذاكرة في المحادثة دي عشان سلامتك أهم حاجة.'
            : 'It sounds like you are carrying something really heavy right now, and you do not have to face it alone.\nI am a self-help study tool and cannot replace professional care.\nPlease consider reaching out to a trusted person or a qualified professional right away.\nI will pause study suggestions in this chat so your wellbeing comes first.',
      );
    }

    if (thread.distressStopped) {
      return BuddyReply(
        isDistressAlert: true,
        text: isAr
            ? 'أنا لسه هنا عشان أسمعك، ومش هضغط عليك بأي خطط مذاكرة.\nلو حبيت تكلم شخص بتثق فيه أو مختص، دي خطوة مهمة وشجاعة.'
            : 'I am still here to listen without pushing any study plans.\nReaching out to a trusted person or a professional is a caring step to take.',
      );
    }

    // Optional remote backend (user hosts small backend; NO API key inside app!)
    if (settings.aiBackendUrl.trim().isNotEmpty && settings.aiDataConsentGiven) {
      final remote = await _tryRemoteBackend(
        url: settings.aiBackendUrl.trim(),
        userText: userText,
        thread: thread,
        profile: profile,
        obstacleProfile: obstacleProfile,
        tasks: tasks,
        focusHistory: focusHistory,
        missedTasks: missedTasks,
        interventionHistory: interventionHistory,
        isAr: isAr,
      );
      if (remote != null) return remote;
    }

    return _respondLocally(
      userText: userText,
      thread: thread,
      profile: profile,
      obstacleProfile: obstacleProfile,
      tasks: tasks,
      focusHistory: focusHistory,
      missedTasks: missedTasks,
      interventionHistory: interventionHistory,
      isAr: isAr,
      forceAlternative: forceAlternative,
    );
  }

  static Future<BuddyReply?> _tryRemoteBackend({
    required String url,
    required String userText,
    required ChatThread thread,
    required UserProfile profile,
    required ObstacleProfile obstacleProfile,
    required List<TaskItem> tasks,
    required List<FocusSessionRecord> focusHistory,
    required List<TaskItem> missedTasks,
    required List<InterventionRecord> interventionHistory,
    required bool isAr,
  }) async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
      final req = await client.postUrl(Uri.parse(url));
      req.headers.contentType = ContentType.json;
      final payload = {
        'message': userText,
        'language': isAr ? 'ar' : 'en',
        'style': profile.chatStyle.name,
        'name': profile.name,
        'obstacleProfile': obstacleProfile.answers,
        'linkedTask': thread.linkedTaskTitle,
        'tasks': tasks
            .where((t) => !t.done)
            .take(10)
            .map((t) => {'title': t.title, 'course': t.course, 'dueDate': t.dueDate?.toIso8601String()})
            .toList(),
        'missedTasks': missedTasks.take(5).map((t) => t.title).toList(),
        'recentFocusSessions': focusHistory.length,
        'interventionsHistory': interventionHistory
            .take(10)
            .map((r) => {'title': r.interventionTitle, 'outcome': r.outcome.name})
            .toList(),
        'history': thread.messages
            .take(10)
            .map((m) => {'role': m.isUser ? 'user' : 'assistant', 'text': m.text})
            .toList(),
      };
      req.write(jsonEncode(payload));
      final res = await req.close().timeout(const Duration(seconds: 12));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final body = await res.transform(utf8.decoder).join();
        final decoded = jsonDecode(body);
        if (decoded is Map<String, dynamic> && decoded['reply'] is String) {
          return BuddyReply(
            text: decoded['reply'] as String,
            quickReplies: (decoded['quickReplies'] as List<dynamic>?)
                    ?.map((e) => e.toString())
                    .toList() ??
                const [],
          );
        }
      }
      client.close();
    } catch (_) {
      // Fallback silently to offline engine so Buddy always works.
    }
    return null;
  }

  static BuddyReply _respondLocally({
    required String userText,
    required ChatThread thread,
    required UserProfile profile,
    required ObstacleProfile obstacleProfile,
    required List<TaskItem> tasks,
    required List<FocusSessionRecord> focusHistory,
    required List<TaskItem> missedTasks,
    required List<InterventionRecord> interventionHistory,
    required bool isAr,
    required bool forceAlternative,
  }) {
    final lower = userText.toLowerCase();
    final style = profile.chatStyle;
    final linkedTask = thread.linkedTaskId != null
        ? tasks.where((t) => t.id == thread.linkedTaskId).firstOrNull
        : null;

    // Task creation intent (FR 2.13) -> ALWAYS returns confirmation card first!
    if (lower.startsWith('add task:') ||
        lower.startsWith('new task:') ||
        lower.contains('أضف مهمة') ||
        lower.contains('ضيف مهمة')) {
      final clean = userText
          .replaceAll(RegExp(r'^(add task:|new task:|أضف مهمة[:\s]*|ضيف مهمة[:\s]*)', caseSensitive: false), '')
          .trim();
      final title = clean.isEmpty ? (isAr ? 'مهمة مذاكرة جديدة' : 'New study task') : clean;
      return BuddyReply(
        text: isAr
            ? 'أكيد! جهّزتلك كارت تأكيد قبل ما أضيف المهمة.\nتحب أضيفها دلوقتي؟'
            : 'Sure! I prepared a confirmation card before adding anything.\nWould you like me to create this task?',
        proposal: ChatProposal(
          type: 'create_task',
          title: isAr ? 'إضافة مهمة: $title' : 'Add task: $title',
          explanation: isAr
              ? 'هتتضاف لقائمة المهام تحت "شخصي" وتقدر تعدلها أو تتراجع عنها.'
              : 'This will add the task under Personal. You can edit or undo anytime.',
          difficultyLabel: isAr ? 'تنظيم المهام' : 'Task planning',
          payload: {'title': title, 'course': 'Personal'},
        ),
      );
    }

    // Reschedule intent (FR 2.13)
    if ((lower.contains('reschedule') || lower.contains('أأجل') || lower.contains('غيّر معاد') || lower.contains('ميعاد تاني')) &&
        (linkedTask != null || missedTasks.isNotEmpty)) {
      final target = linkedTask ?? missedTasks.first;
      return BuddyReply(
        text: isAr
            ? 'تمام، نقدر ننقل "${target.title}" لأقرب وقت فاضي.\nتأكد الأول من الكارت ده قبل ما أغيّر الجدول.'
            : 'We can move "${target.title}" to your nearest open slot.\nPlease confirm on the card before I update your schedule.',
        proposal: ChatProposal(
          type: 'reschedule_task',
          title: isAr ? 'إعادة جدولة: ${target.title}' : 'Reschedule: ${target.title}',
          explanation: isAr
              ? 'هينقل المهمة لأقرب وقت مناسب حسب ساعات شغلك، وتقدر تعمل Undo.'
              : 'Moves the task to the next open slot in your working hours. You can undo anytime.',
          difficultyLabel: isAr ? 'تأجيل أو فوات ميعاد' : 'Missed or delayed task',
          payload: {'taskId': target.id},
        ),
      );
    }

    // Detect matching problem from user message (FR 2.1, FR 2.3)
    ProblemEntry? matched;
    for (final p in InterventionsCatalog.problems) {
      if (p.keywords.any((k) => lower.contains(k.toLowerCase()))) {
        matched = p;
        break;
      }
    }

    // If rejecting/asking alternative, stick to thread's last problem
    if (matched == null && forceAlternative && thread.lastProblemId != null) {
      matched = InterventionsCatalog.findProblem(thread.lastProblemId!);
    }

    // Avoid repeating unsuccessful interventions (FR 2.2, FR 2.9, FR 2.10)
    final failedIds = interventionHistory
        .where((r) => r.outcome == InterventionOutcome.didNotHelp)
        .map((r) => r.interventionId)
        .toSet();
    final blockedIds = {...thread.rejectedInterventionIds, ...failedIds};

    if (matched != null) {
      final candidates = matched.interventions
          .where((i) => !blockedIds.contains(i.id))
          .toList();
      final chosen = candidates.isNotEmpty ? candidates.first : matched.interventions.first;
      final label = isAr ? matched.labelAr : matched.labelEn;
      final iTitle = isAr ? chosen.titleAr : chosen.titleEn;
      final iExp = isAr ? chosen.explanationAr : chosen.explanationEn;
      final iHint = isAr ? chosen.actionHintAr : chosen.actionHintEn;
      final taskRef = linkedTask != null
          ? (isAr ? ' في "${linkedTask.title}"' : ' on "${linkedTask.title}"')
          : '';

      String reply;
      if (style == ChatStyle.directSteps) {
        reply = isAr
            ? 'فهمت إن اللي واقف في طريقك دلوقتي هو "$label"$taskRef.\nجرّب الخطوة دي: $iHint\nاختر قبول أو تأجيل أو رفض من الكارت تحت.'
            : 'I hear that "$label" is getting in the way$taskRef.\nTry this: $iHint\nYou can accept, postpone, or reject it on the card below.';
      } else if (style == ChatStyle.quickQuestions) {
        reply = isAr
            ? 'يبدو إن العائق دلوقتي هو "$label"$taskRef.\nتناسبك خطوة "$iTitle" (${chosen.durationMinutes} د) ولا نجرّب حاجة أخف؟'
            : 'It sounds like "$label" is in the way$taskRef.\nDoes "$iTitle" (${chosen.durationMinutes} min) feel doable right now?';
      } else {
        reply = isAr
            ? 'شكراً إنك شاركتني بصراحة. "$label" إحساس طبيعي جداً وأنا جنبك.\nممكن نجرب "$iTitle" — $iExp\nتحب تجربها ولا نختار بديل تاني؟'
            : 'Thanks for sharing that honestly — "$label" happens to so many students.\nOne gentle option is "$iTitle": $iExp\nWould you like to try it, postpone, or pick another?';
      }

      return BuddyReply(
        detectedProblemId: matched.id,
        text: reply,
        proposal: ChatProposal(
          type: 'intervention',
          problemId: matched.id,
          interventionId: chosen.id,
          title: iTitle,
          explanation: '$iExp\n${isAr ? "الخطوة:" : "Step:"} $iHint',
          difficultyLabel: label,
          payload: {
            'durationMinutes': chosen.durationMinutes,
            'actionHint': iHint,
            'linkedTaskId': linkedTask?.id,
            'linkedTaskTitle': linkedTask?.title,
          },
        ),
        quickReplies: isAr
            ? ['إزاي أعملها؟', 'عايز بديل تاني']
            : ['How do I do it?', 'Try something else'],
      );
    }

    // No obstacle matched yet -> ask ONE gentle clarifying question (using context!)
    final contextHint = _buildContextLine(
      profile: profile,
      obstacleProfile: obstacleProfile,
      tasks: tasks,
      focusHistory: focusHistory,
      missedTasks: missedTasks,
      linkedTask: linkedTask,
      isAr: isAr,
    );

    final q = style == ChatStyle.directSteps
        ? (isAr
            ? '$contextHint\nقولي بسرعة: إيه أكتر حاجة معطّلاك دلوقتي؟'
            : '$contextHint\nTell me briefly: what is slowing you down most right now?')
        : (isAr
            ? '$contextHint\nتحب تحكيلي أكتر إيه اللي مضايقك في المهمة دي دلوقتي؟'
            : '$contextHint\nWhat feels hardest about studying right now?');

    return BuddyReply(
      text: q,
      quickReplies: isAr
          ? [
              'مش عارف أبدأ منين',
              'المهمة كبيرة أوي',
              'متوتر أو قلقان',
              'الموبايل بيشتّتني',
              'عايز كل حاجة مثالية',
              'طاقتي قليلة',
            ]
          : [
              "I don't know where to start",
              'Task feels too big',
              'Feeling worried',
              'Phone distraction',
              'Perfectionism',
              'Low energy',
            ],
    );
  }

  static String _buildContextLine({
    required UserProfile profile,
    required ObstacleProfile obstacleProfile,
    required List<TaskItem> tasks,
    required List<FocusSessionRecord> focusHistory,
    required List<TaskItem> missedTasks,
    required TaskItem? linkedTask,
    required bool isAr,
  }) {
    if (linkedTask != null) {
      return isAr
          ? 'تمام، بنتكلم عن "${linkedTask.title}".'
          : 'Got it — we are looking at "${linkedTask.title}".';
    }
    if (missedTasks.isNotEmpty) {
      return isAr
          ? 'أهلاً يا ${profile.name}. لاحظت إن "${missedTasks.first.title}" عدّى معادها — وده عادي خالص.'
          : 'Hi ${profile.name}. I noticed "${missedTasks.first.title}" passed its scheduled time — totally okay.';
    }
    final openCount = tasks.where((t) => !t.done).length;
    if (obstacleProfile.topObstacles.isNotEmpty) {
      final first = InterventionsCatalog.findProblem(obstacleProfile.topObstacles.first);
      if (first != null) {
        return isAr
            ? 'أهلاً يا ${profile.name}. عندك $openCount مهام مفتوحة (ومعاك إن "${first.labelAr}" ساعات بتظهر).'
            : 'Hi ${profile.name}. You have $openCount open tasks (keeping "${first.labelEn}" in mind).';
      }
    }
    final doneSessions = focusHistory.where((s) => s.completed).length;
    return isAr
        ? 'أهلاً يا ${profile.name}. خلّصت $doneSessions جلسات تركيز وعندك $openCount مهام مفتوحة.'
        : 'Hi ${profile.name}. You have completed $doneSessions focus sessions with $openCount open tasks.';
  }
}
