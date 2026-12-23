import 'dart:async';
import 'package:flutter/material.dart';

import '../../core/constants/interventions_data.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/models/app_models.dart';
import '../../core/services/app_controller.dart';
import '../../core/theme/app_theme.dart';
import '../emotional_support/emotional_support_screen.dart';

/// FR 8.1–8.6, FR 3.1–3.2, FR 9.4, FR 9.6:
/// Full focus session timer with adjustable work/break, task & step linking,
/// auto-break + movement suggestion, background resume, early end reason,
/// pre-session mood & breathing, and If–Then distraction plan.
class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key, required this.controller, this.initialTask});

  final AppController controller;
  final TaskItem? initialTask;

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  Timer? _ticker;
  int _workMinutes = 25;
  int _breakMinutes = 5;
  TaskItem? _selectedTask;
  String _moodBefore = '';
  bool _returningBanner = false;

  @override
  void initState() {
    super.initState();
    _workMinutes = widget.controller.profile.defaultFocusMinutes;
    _breakMinutes = widget.controller.profile.defaultBreakMinutes;
    _selectedTask = widget.initialTask;

    if (widget.controller.activeFocus != null) {
      _returningBanner = true;
      final tid = widget.controller.activeFocus!.linkedTaskId;
      if (tid != null) {
        _selectedTask =
            widget.controller.tasks.where((t) => t.id == tid).firstOrNull;
      }
    }

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final f = widget.controller.activeFocus;
      if (f == null || !mounted) return;
      final rem = f.remainingSeconds(DateTime.now());
      if (rem <= 0 && !f.isPaused) {
        if (!f.isBreak) {
          widget.controller.switchFocusToBreak();
        } else {
          widget.controller.finishOrStopFocus(completed: true);
        }
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _endEarly() async {
    final s = S.of(context);
    final reasonCtrl = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.tr('End session early?', 'إنهاء الجلسة بدري؟')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(s.tr(
              'No problem at all. Want to note what got in the way?',
              'مفيش أي مشكلة. تحب تكتب إيه اللي حصل؟',
            )),
            const SizedBox(height: 10),
            TextField(
              controller: reasonCtrl,
              decoration: InputDecoration(
                labelText: s.tr('Reason (optional)', 'السبب (اختياري)'),
                hintText: s.tr('e.g. Felt tired, urgent call', 'مثال: تعبت، مكالمة مهمة'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.tr('End', 'إنهاء'))),
        ],
      ),
    );
    if (confirm == true) {
      await widget.controller.finishOrStopFocus(
        completed: false,
        earlyEndReason: reasonCtrl.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = widget.controller;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return Scaffold(
      appBar: AppBar(title: Text(s.tr('Focus session', 'جلسة تركيز'))),
      body: ListenableBuilder(
        listenable: c,
        builder: (context, _) {
          final active = c.activeFocus;
          if (active == null) {
            return _buildSetupView(context, s, c, cs);
          }

          final rem = active.remainingSeconds(DateTime.now());
          final mins = rem ~/ 60;
          final secs = rem % 60;
          final linkedTask = active.linkedTaskId != null
              ? c.tasks.where((t) => t.id == active.linkedTaskId).firstOrNull
              : null;
          final currentStep = linkedTask?.nextStep;
          final movement = kMovementBreaks[c.focusHistory.length % kMovementBreaks.length];

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // FR 8.6: Return to where you left off banner
              if (_returningBanner)
                Card(
                  color: cs.secondaryContainer,
                  child: ListTile(
                    leading: const Icon(Icons.restore),
                    title: Text(s.tr('Welcome back!', 'أهلاً برجوعك!')),
                    subtitle: Text(
                      s.tr(
                        'Return to where you left off — your timer kept running calmly.',
                        'ارجع من مكان ما وقفت — التايمر كان شغال في الخلفية.',
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _returningBanner = false),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              // Phase badge (focus vs break distinct visual style)
              Center(
                child: Chip(
                  backgroundColor: active.isBreak
                      ? AppColors.breakContainer(brightness)
                      : cs.primaryContainer,
                  avatar: Icon(
                    active.isBreak ? Icons.coffee_outlined : Icons.center_focus_strong,
                    size: 18,
                    color: active.isBreak
                        ? AppColors.breakAccent(brightness)
                        : AppColors.focusAccent(brightness),
                  ),
                  label: Text(
                    active.isBreak
                        ? s.tr('Rest Break', 'استراحة قصيرة')
                        : s.tr('Focus Time', 'وقت التركيز'),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: Text(
                  '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                        letterSpacing: 2,
                      ),
                ),
              ),
              const SizedBox(height: 20),
              // FR 8.3: Light physical movement suggestion during break
              if (active.isBreak)
                Card(
                  color: AppColors.breakContainer(brightness),
                  child: ListTile(
                    leading: Icon(Icons.directions_walk, color: AppColors.breakAccent(brightness)),
                    title: Text(s.tr('Light movement idea', 'حركة خفيفة مقترحة')),
                    subtitle: Text(s.isAr ? movement.$2 : movement.$1),
                  ),
                ),
              // FR 9.6: If-Then distraction plan visible during focus
              if (!active.isBreak && active.ifThenPlan.isNotEmpty)
                Card(
                  child: ListTile(
                    leading: Icon(Icons.shield_outlined, color: cs.primary),
                    title: Text(s.tr('Your distraction backup plan', 'خطة الطوارئ للتشتت')),
                    subtitle: Text(active.ifThenPlan),
                  ),
                ),
              // Linked task + mark current step complete (FR 8.1, FR 8.4)
              if (linkedTask != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(linkedTask.title, style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(value: linkedTask.progress),
                        if (currentStep != null) ...[
                          const SizedBox(height: 10),
                          CheckboxListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            value: currentStep.done,
                            title: Text(currentStep.title),
                            subtitle: Text(s.tr('Current step', 'الخطوة الحالية')),
                            onChanged: (_) {
                              final r = c.toggleStepDone(linkedTask.id, currentStep.id);
                              if (r != null && mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      s.tr('Step done! Reward idea: ${r.title}',
                                          'أحسنت! مكافأة صغيرة: ${r.title}'),
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilledButton.icon(
                    icon: Icon(active.isPaused ? Icons.play_arrow : Icons.pause),
                    label: Text(active.isPaused ? s.resume : s.pause),
                    onPressed: c.pauseOrResumeFocus,
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.stop_outlined),
                    label: Text(s.tr('End early', 'إنهاء بدري')),
                    onPressed: _endEarly,
                  ),
                ],
              ),
              if (!active.isBreak) ...[
                const SizedBox(height: 12),
                TextButton(
                  onPressed: c.switchFocusToBreak,
                  child: Text(s.tr('Finish work & start break now', 'خلصت، ابدأ الاستراحة')),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildSetupView(BuildContext context, S s, AppController c, ColorScheme cs) {
    final openTasks = c.tasks.where((t) => !t.done).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(s.tr('Focus duration', 'مدة التركيز'),
                    style: Theme.of(context).textTheme.titleSmall),
                Slider(
                  value: _workMinutes.toDouble(),
                  min: 5,
                  max: 90,
                  divisions: 17,
                  label: '$_workMinutes ${s.minutes}',
                  onChanged: (v) => setState(() => _workMinutes = v.round()),
                ),
                Text('$_workMinutes ${s.minutes}', textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Text(s.tr('Break duration', 'مدة الاستراحة'),
                    style: Theme.of(context).textTheme.titleSmall),
                Slider(
                  value: _breakMinutes.toDouble(),
                  min: 2,
                  max: 20,
                  divisions: 18,
                  label: '$_breakMinutes ${s.minutes}',
                  onChanged: (v) => setState(() => _breakMinutes = v.round()),
                ),
                Text('$_breakMinutes ${s.minutes}', textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        // FR 8.4: Link to task
        if (openTasks.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: DropdownButtonFormField<TaskItem?>(
                initialValue: openTasks.any((t) => t.id == _selectedTask?.id)
                    ? openTasks.firstWhere((t) => t.id == _selectedTask?.id)
                    : null,
                decoration: InputDecoration(
                  labelText: s.tr('Link to a task (optional)', 'ربط بمهمة (اختياري)'),
                ),
                items: [
                  DropdownMenuItem(value: null, child: Text(s.tr('No linked task', 'بدون مهمة'))),
                  ...openTasks.map((t) => DropdownMenuItem(value: t, child: Text(t.title))),
                ],
                onChanged: (v) => setState(() => _selectedTask = v),
              ),
            ),
          ),
        // FR 3.1: Pre-session mood check-in
        if (c.settings.featureEmotionalSupport) ...[
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.tr('Quick check-in before starting', 'شعورك قبل ما تبدأ'),
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: kFeelingOptions.map((f) {
                      return ChoiceChip(
                        label: Text(s.isAr ? f.$3 : f.$2),
                        selected: _moodBefore == f.$1,
                        onSelected: (v) => setState(() => _moodBefore = v ? f.$1 : ''),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  // FR 3.2: Offer short breathing exercise before focus session
                  OutlinedButton.icon(
                    icon: const Icon(Icons.air_outlined, size: 18),
                    label: Text(s.tr('Take a 4–6 breath first', 'خد نفس 4–6 الأول')),
                    onPressed: () => showBreathingSheet(context),
                  ),
                ],
              ),
            ),
          ),
        ],
        // FR 9.1: Distraction control quick switch
        if (c.settings.featureDistractionControl)
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.phonelink_lock_outlined),
              title: Text(s.tr('Enable distraction control', 'تشغيل التحكم في التشتت')),
              subtitle: Text(
                s.tr(
                  'Block distracting apps & mute notifications during session.',
                  'حظر التطبيقات المشتّتة وكتم الإشعارات أثناء الجلسة.',
                ),
              ),
              value: c.settings.blockingEnabledDuringFocus,
              onChanged: (v) => c.updateSettings((st) => st.blockingEnabledDuringFocus = v),
            ),
          ),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: const Icon(Icons.play_arrow),
          label: Text(s.tr('Start focus session', 'ابدأ جلسة التركيز')),
          onPressed: () {
            c.updateProfile(
              defaultFocusMinutes: _workMinutes,
              defaultBreakMinutes: _breakMinutes,
            );
            c.startFocusSession(
              workMinutes: _workMinutes,
              breakMinutes: _breakMinutes,
              task: _selectedTask,
              moodBefore: _moodBefore,
            );
          },
        ),
        if (c.batchedNotifications.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            color: cs.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.tr('Delivered notifications from your last focus', 'إشعارات متجمّعة من جلستك الأخيرة'),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 6),
                  for (final n in c.batchedNotifications.take(5))
                    Text('• ${n.appName}: ${n.title} ${n.text}'),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
