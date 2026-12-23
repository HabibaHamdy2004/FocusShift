import 'dart:async';
import 'package:flutter/material.dart';

import '../../core/constants/interventions_data.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/models/app_models.dart';
import '../../core/services/app_controller.dart';
import '../../shared/widgets/common_widgets.dart';

/// FR 3.1–3.5, FR 3.7–3.8: Emotional support tools (non-judgmental, self-help only).
class EmotionalSupportScreen extends StatelessWidget {
  const EmotionalSupportScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.tr('Emotional Support', 'الدعم العاطفي'))),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SelfHelpDisclaimerBanner(),
            // FR 3.1: Mood check-in
            SectionHeader(s.tr('How are you feeling right now?', 'حاسس بإيه دلوقتي؟')),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kFeelingOptions.map((f) {
                return ActionChip(
                  label: Text(s.isAr ? f.$3 : f.$2),
                  onPressed: () {
                    controller.addMoodEntry(f.$1, 'support');
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          s.tr(
                            'Checked in as "${f.$2}". Thanks for pausing to notice.',
                            'تم تسجيل شعورك "${f.$3}". شكراً إنك خدت لحظة لنفسك.',
                          ),
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            // FR 3.2: Guided breathing exercise
            Card(
              child: ListTile(
                leading: const Icon(Icons.air_outlined),
                title: Text(s.tr('Short breathing exercise (4–6)', 'تمرين تنفس قصير (4–6)')),
                subtitle: Text(
                  s.tr(
                    'Calm tension in under 1 minute before studying.',
                    'هدّي التوتر في أقل من دقيقة قبل المذاكرة.',
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showBreathingSheet(context),
              ),
            ),
            // FR 3.3: Acceptance exercise
            Card(
              child: ListTile(
                leading: const Icon(Icons.spa_outlined),
                title: Text(s.tr('Short acceptance exercise', 'تمرين تقبّل قصير')),
                subtitle: Text(
                  s.tr(
                    'Make room for difficult feelings without judgment.',
                    'تقبّل المشاعر الصعبة بلطف من غير ما تلوم نفسك.',
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showAcceptanceSheet(context),
              ),
            ),
            // FR 3.4: Postponement log
            Card(
              child: ListTile(
                leading: const Icon(Icons.pause_circle_outline),
                title: Text(s.tr('Postponement reflection log', 'سجل التأجيل اللطيف')),
                subtitle: Text(
                  s.tr(
                    'Record situation, thoughts, feelings + pick an alternative.',
                    'سجّل الموقف والأفكار والمشاعر واختار بديل هادي.',
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showPostponeLogSheet(context),
              ),
            ),
            // FR 3.5: Small mistakes log
            Card(
              child: ListTile(
                leading: const Icon(Icons.edit_note_outlined),
                title: Text(s.tr('Small mistakes log', 'سجل الأخطاء الصغيرة')),
                subtitle: Text(
                  s.tr(
                    'Practice kindness toward tiny mistakes while studying.',
                    'درّب نفسك تتعامل مع الغلطات الصغيرة بلطف كجزء من التعلم.',
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showMistakeLogSheet(context),
              ),
            ),
            if (controller.postponeLogs.isNotEmpty) ...[
              SectionHeader(s.tr('Recent postponement logs', 'آخر سجلات التأجيل')),
              for (final p in controller.postponeLogs.take(5))
                Card(
                  child: ListTile(
                    title: Text(p.situation),
                    subtitle: Text(
                      '${s.tr("Alternative:", "البديل:")} ${p.alternativeActivity}',
                    ),
                  ),
                ),
            ],
            if (controller.mistakeLogs.isNotEmpty) ...[
              SectionHeader(s.tr('Small mistakes logged', 'الأخطاء الصغيرة المسجلة')),
              for (final m in controller.mistakeLogs.take(5))
                Card(
                  child: ListTile(
                    title: Text(m.note),
                    subtitle: m.kindReframe.isNotEmpty ? Text(m.kindReframe) : null,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showPostponeLogSheet(BuildContext context) async {
    final s = S.of(context);
    final taskCtrl = TextEditingController();
    final sitCtrl = TextEditingController();
    final thoughtsCtrl = TextEditingController();
    final feelingsCtrl = TextEditingController();
    String alt = s.isAr ? kAlternativeActivities.first.$2 : kAlternativeActivities.first.$1;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Padding(
          padding: EdgeInsets.fromLTRB(
            16, 16, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(s.tr('Postponement reflection', 'تأمل سريع بعد التأجيل'),
                    style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 10),
                TextField(
                  controller: taskCtrl,
                  decoration: InputDecoration(labelText: s.tr('Task (optional)', 'المهمة (اختياري)')),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: sitCtrl,
                  decoration: InputDecoration(labelText: s.tr('What happened?', 'إيه الموقف؟')),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: thoughtsCtrl,
                  decoration: InputDecoration(labelText: s.tr('What went through your mind?', 'كنت بتفكر في إيه؟')),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: feelingsCtrl,
                  decoration: InputDecoration(labelText: s.tr('How did it feel?', 'حسّيت بإيه؟')),
                ),
                const SizedBox(height: 10),
                Text(s.tr('Suggested gentle alternative:', 'بديل هادي مقترح:')),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: kAlternativeActivities.map((a) {
                    final label = s.isAr ? a.$2 : a.$1;
                    return ChoiceChip(
                      label: Text(label),
                      selected: alt == label,
                      onSelected: (_) => setLocal(() => alt = label),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () {
                    if (sitCtrl.text.trim().isEmpty) return;
                    controller.addPostponeLog(PostponeLog(
                      taskTitle: taskCtrl.text.trim(),
                      situation: sitCtrl.text.trim(),
                      thoughts: thoughtsCtrl.text.trim(),
                      feelings: feelingsCtrl.text.trim(),
                      alternativeActivity: alt,
                    ));
                    Navigator.pop(ctx);
                  },
                  child: Text(s.save),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showMistakeLogSheet(BuildContext context) async {
    final s = S.of(context);
    final noteCtrl = TextEditingController();
    final reframeCtrl = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          16, 16, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.tr('Log a small mistake', 'سجّل خطأ صغير بلطف'),
                style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              s.tr(
                'Small mistakes are normal proof that you are trying.',
                'الغلطات الصغيرة دليل طبيعي إنك بتحاول وبتتعلم.',
              ),
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noteCtrl,
              decoration: InputDecoration(labelText: s.tr('What happened?', 'إيه الغلط الصغير؟')),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: reframeCtrl,
              decoration: InputDecoration(labelText: s.tr('One kind takeaway (optional)', 'رسالة لطيفة لنفسك (اختياري)')),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () {
                if (noteCtrl.text.trim().isEmpty) return;
                controller.addMistakeLog(MistakeLog(
                  note: noteCtrl.text.trim(),
                  kindReframe: reframeCtrl.text.trim(),
                ));
                Navigator.pop(ctx);
              },
              child: Text(s.save),
            ),
          ],
        ),
      ),
    );
  }
}

/// FR 3.2: Reusable guided 4–6 breathing sheet (also called before focus sessions).
Future<void> showBreathingSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (_) => const _BreathingSheet(),
  );
}

class _BreathingSheet extends StatefulWidget {
  const _BreathingSheet();

  @override
  State<_BreathingSheet> createState() => _BreathingSheetState();
}

class _BreathingSheetState extends State<_BreathingSheet> {
  Timer? _timer;
  bool _running = false;
  bool _inhale = true;
  int _sec = 4;
  int _cycles = 0;

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() {
      _running = true;
      _inhale = true;
      _sec = 4;
      _cycles = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        _sec--;
        if (_sec <= 0) {
          if (_inhale) {
            _inhale = false;
            _sec = 6;
          } else {
            _cycles++;
            if (_cycles >= 3) {
              t.cancel();
              _running = false;
            } else {
              _inhale = true;
              _sec = 4;
            }
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final phaseText = _cycles >= 3
        ? s.tr('Nice and steady. Ready when you are.', 'بهدوء وراحة. جاهز لما تحب.')
        : (_inhale
            ? s.tr('Breathe in slowly...', 'خد نفس ببطء...')
            : s.tr('Breathe out gently...', 'طلّع النفس بهدوء...'));

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(s.tr('4–6 Breathing Reset', 'تمرين تنفس 4–6'),
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 20),
          AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            width: _running && _inhale ? 132 : 96,
            height: _running && _inhale ? 132 : 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: cs.primaryContainer,
              border: Border.all(color: cs.primary, width: 2),
            ),
            alignment: Alignment.center,
            child: Text(
              _cycles >= 3 ? '✓' : '$_sec',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: cs.onPrimaryContainer,
                  ),
            ),
          ),
          const SizedBox(height: 16),
          Text(phaseText, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text('${s.tr("Round", "الدورة")} ${(_cycles + (_cycles < 3 ? 1 : 0))}/3'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _toggle,
            child: Text(_running ? s.pause : s.start),
          ),
        ],
      ),
    );
  }
}

/// FR 3.3: Short acceptance exercise sheet.
Future<void> showAcceptanceSheet(BuildContext context) {
  final s = S.of(context);
  return showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.tr('Short Acceptance Exercise', 'تمرين تقبّل قصير'),
              style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: 12),
          Text(s.tr(
            '1. Notice the feeling in your body without trying to push it away.',
            '1. لاحظ الشعور في جسمك من غير ما تحاول تطرده بالقوة.',
          )),
          const SizedBox(height: 8),
          Text(s.tr(
            '2. Name it gently: "I am noticing worry" or "This feels heavy right now."',
            '2. سمّيه بلطف: "أنا ملاحظ إني قلقان" أو "الموضوع تقيل شوية دلوقتي."',
          )),
          const SizedBox(height: 8),
          Text(s.tr(
            '3. Remind yourself: uncomfortable feelings pass like weather, and I can still take one tiny step.',
            '3. فكّر نفسك: المشاعر الصعبة بتعدي زي الطقس، وأنا لسه أقدر آخد خطوة واحدة صغيرة.',
          )),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.done),
          ),
        ],
      ),
    ),
  );
}
