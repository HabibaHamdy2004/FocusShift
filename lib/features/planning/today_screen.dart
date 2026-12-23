import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/services/app_controller.dart';
import '../../shared/widgets/common_widgets.dart';
import '../emotional_support/emotional_support_screen.dart';
import '../focus/focus_screen.dart';
import '../follow_up/follow_up_screen.dart';
import '../missed_tasks/missed_tasks_sheet.dart';
import '../progress/progress_screen.dart';
import '../rewards/rewards_screen.dart';
import '../tasks/task_editor_sheet.dart';

/// FR 7.4, FR 7.5, FR 7.8, FR 7.12, FR 8.6: Daily summary, next exam countdown,
/// priority tasks with daily cap, reorder button, and gentle missed-task notice.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = controller;
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final open = c.tasks.where((t) => !t.done).toList();
        final capped = open.take(c.settings.maxDailyTasks).toList();
        final nextTask = open.isNotEmpty ? open.first : null;
        final nextExam = c.nextExam;
        final missed = c.missedTasks;
        final followUps = c.pendingFollowUps;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.hi(c.profile.name),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                if (c.settings.featureRewards)
                  ActionChip(
                    avatar: Icon(Icons.stars_outlined, size: 16, color: cs.primary),
                    label: Text('${c.points}'),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => RewardsScreen(controller: c)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            // FR 8.6: Active focus session resume card
            if (c.activeFocus != null)
              Card(
                color: cs.secondaryContainer,
                child: ListTile(
                  leading: const Icon(Icons.restore),
                  title: Text(s.tr('Focus session running', 'في جلسة تركيز شغالة')),
                  subtitle: Text(
                    s.tr('Tap to return to where you left off.', 'اضغط عشان ترجع من مكان ما وقفت.'),
                  ),
                  trailing: FilledButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => FocusScreen(controller: c)),
                    ),
                    child: Text(s.resume),
                  ),
                ),
              ),
            // FR 7.4: Daily summary card
            Card(
              color: cs.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      nextTask == null
                          ? s.tr('All clear for today', 'مخلص كل حاجة النهاردة')
                          : '${s.tr("Up next:", "الخطوة الجاية:")} ${nextTask.title}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: cs.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    if (nextTask?.nextStep != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        nextTask!.nextStep!.title,
                        style: TextStyle(color: cs.onPrimaryContainer.withValues(alpha: 0.85)),
                      ),
                    ],
                    if (nextTask != null) ...[
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: LinearProgressIndicator(
                          value: nextTask.progress,
                          minHeight: 6,
                          backgroundColor: cs.onPrimaryContainer.withValues(alpha: 0.15),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      icon: const Icon(Icons.play_arrow),
                      label: Text(s.tr('Start a focus session', 'ابدأ جلسة تركيز')),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FocusScreen(controller: c, initialTask: nextTask),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // FR 7.5: Days until next exam
            if (nextExam != null)
              Card(
                child: ListTile(
                  leading: Icon(Icons.school_outlined, color: cs.primary),
                  title: Text(nextExam.title),
                  subtitle: Text(nextExam.course),
                  trailing: Chip(
                    label: Text(
                      '${nextExam.daysRemaining(DateTime.now())} ${s.daysLeft}',
                    ),
                  ),
                ),
              ),
            // FR 5.2 & FR 5.6: Gentle missed task prompt (never punitive!)
            if (missed.isNotEmpty)
              Card(
                color: cs.secondaryContainer.withValues(alpha: 0.6),
                child: ListTile(
                  leading: const Icon(Icons.event_repeat),
                  title: Text(
                    c.hasMultiDayMisses
                        ? s.tr(
                            'Want to gently reorganize this week?',
                            'تحب نعيد ترتيب الأسبوع بهدوء؟',
                          )
                        : s.tr(
                            '"${missed.first.title}" passed its time',
                            '"${missed.first.title}" عدّى معادها',
                          ),
                  ),
                  subtitle: Text(
                    s.tr('No penalties — pick an easy next step.', 'مفيش أي خصومات — اختار أسهل خطوة.'),
                  ),
                  trailing: TextButton(
                    onPressed: () {
                      if (c.hasMultiDayMisses) {
                        c.generateWeeklySchedule();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(s.tr('Reorganized your weekly plan.', 'تم إعادة تنظيم خطة الأسبوع.')),
                            action: SnackBarAction(
                              label: s.undo,
                              onPressed: () => c.undoLastChange(),
                            ),
                          ),
                        );
                      } else {
                        showMissedTaskOptionsSheet(context, c, missed.first);
                      }
                    },
                    child: Text(s.tr('Options', 'خيارات')),
                  ),
                ),
              ),
            // FR 4.2: Pending intervention follow-up check
            if (followUps.isNotEmpty)
              Card(
                child: ListTile(
                  leading: Icon(Icons.fact_check_outlined, color: cs.primary),
                  title: Text(
                    s.tr(
                      '${followUps.length} quick follow-up check(s)',
                      '${followUps.length} متابعة سريعة لتدخل جربته',
                    ),
                  ),
                  trailing: TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => FollowUpScreen(controller: c)),
                    ),
                    child: Text(s.tr('Check', 'مراجعة')),
                  ),
                ),
              ),
            // Quick shortcuts row
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (c.settings.featureEmotionalSupport)
                  ActionChip(
                    avatar: const Icon(Icons.spa_outlined, size: 16),
                    label: Text(s.tr('Support', 'دعم')),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => EmotionalSupportScreen(controller: c)),
                    ),
                  ),
                if (c.settings.featureWeeklyReview)
                  ActionChip(
                    avatar: const Icon(Icons.insights_outlined, size: 16),
                    label: Text(s.tr('Review', 'مراجعة')),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ProgressScreen(controller: c)),
                    ),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add, size: 16),
                  label: Text(s.tr('Quick task', 'مهمة سريعة')),
                  onPressed: () => showTaskEditorSheet(context, c),
                ),
              ],
            ),
            // FR 7.5, FR 7.8, FR 7.12: Priority tasks capped at maxDailyTasks
            SectionHeader(
              s.tr('Your priorities (${capped.length}/${c.settings.maxDailyTasks})', 'أولوياتك (${capped.length}/${c.settings.maxDailyTasks})'),
              trailing: TextButton.icon(
                icon: const Icon(Icons.sort, size: 16),
                label: Text(s.tr('Reorder', 'ترتيب')),
                onPressed: c.reorderRemainingByPriority,
              ),
            ),
            if (capped.isEmpty)
              EmptyStateCard(
                icon: Icons.check_circle_outline,
                title: s.tr('Nothing left in your top list', 'مفيش حاجة فاضلة في قائمتك'),
              )
            else
              for (final t in capped)
                Card(
                  child: CheckboxListTile(
                    controlAffinity: ListTileControlAffinity.leading,
                    value: t.done,
                    onChanged: (_) => c.toggleTaskDone(t.id),
                    title: Text(t.title),
                    subtitle: Text(
                      '${t.course == 'Personal' ? s.personal : t.course} • ${t.progressPercent}%',
                    ),
                    secondary: IconButton(
                      icon: const Icon(Icons.play_arrow_outlined),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FocusScreen(controller: c, initialTask: t),
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}
