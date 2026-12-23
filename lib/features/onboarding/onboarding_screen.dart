import 'package:flutter/material.dart';

import '../../core/constants/interventions_data.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/services/app_controller.dart';
import '../../core/services/platform_bridge.dart';
import '../../shared/widgets/common_widgets.dart';

/// FR 1.3–1.7, FR 1.9, FR 7.1–7.2:
/// Short first-use guide explaining features, data privacy, AI usage,
/// optional <= 8 non-medical questionnaire (skippable wholly or per question),
/// permissions explainer, and If–Then starter plan preview.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.controller, this.onFinished});

  final AppController controller;
  final VoidCallback? onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0; // 0 = intro/privacy, 1 = optional questionnaire, 2 = permissions, 3 = starter plan
  final Map<String, String> _answers = {};

  void _complete({bool skippedQuestionnaire = false}) {
    if (skippedQuestionnaire && _answers.isEmpty) {
      widget.controller.saveObstacleProfile({}, skipped: true);
    } else {
      widget.controller.saveObstacleProfile(_answers, skipped: false);
    }
    if (widget.onFinished != null) {
      widget.onFinished!();
    } else if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.tr('Welcome to FocusShift', 'أهلاً بك في FocusShift')),
        actions: [
          TextButton(
            onPressed: () => _complete(skippedQuestionnaire: true),
            child: Text(s.skip),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _step == 0
            ? _buildIntroStep(s, cs)
            : _step == 1
                ? _buildQuestionnaireStep(s)
                : _step == 2
                    ? _buildPermissionsStep(s)
                    : _buildStarterPlanStep(s),
      ),
    );
  }

  Widget _buildIntroStep(S s, ColorScheme cs) => ListView(
        children: [
          const SelfHelpDisclaimerBanner(),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.tr('How FocusShift helps', 'إزاي FocusShift بيساعدك'),
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(s.tr(
                    '• Break big tasks into calm, tiny steps.\n'
                    '• Run gentle focus timers with breaks.\n'
                    '• Chat with Buddy for non-judgmental study support.\n'
                    '• Use the "I\'m stuck" button anytime for a quick reset.',
                    '• تقسيم المهام الكبيرة لخطوات صغيرة وهادية.\n'
                    '• تايمر تركيز مرن مع استراحات.\n'
                    '• دردشة مع "بادي" لدعم مذاكرة بدون لوم أو تقييم.\n'
                    '• زرار "I\'m stuck" في أي وقت لوقفة سريعة.',
                  )),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.tr('Your data & privacy', 'بياناتك وخصوصيتك'),
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(s.tr(
                    '• The optional 8-question check-in helps Buddy personalize suggestions.\n'
                    '• It never asks medical or diagnostic questions.\n'
                    '• All core data is stored locally on your device.\n'
                    '• If you connect an AI backend later, only relevant study context you consent to is sent.\n'
                    '• You can view, edit, or delete all your data from Settings anytime.',
                    '• الاستبيان الاختياري (8 أسئلة بس) بيساعد "بادي" يخصص اقتراحاته ليك.\n'
                    '• مفيهوش أي أسئلة طبية أو تشخيصية.\n'
                    '• كل بياناتك الأساسية بتتحفظ محلياً على جهازك.\n'
                    '• لو فعّلت سيرفر AI بعدين، بيتبعت بس ملخص المذاكرة اللي توافق عليه.\n'
                    '• تقدر تشوف أو تعدّل أو تمسح كل بياناتك من الإعدادات في أي وقت.',
                  )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => setState(() => _step = 1),
            child: Text(s.tr('Continue to optional questions', 'متابعة للاستبيان الاختياري')),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => setState(() => _step = 2),
            child: Text(s.tr('Skip questionnaire', 'تخطي الاستبيان')),
          ),
        ],
      );

  Widget _buildQuestionnaireStep(S s) => ListView(
        children: [
          Text(
            s.tr(
              'Optional Obstacle Check-In (8 short questions — skip any)',
              'أسئلة اختيارية عن عوائق المذاكرة (8 أسئلة — تقدر تتخطى أي سؤال)',
            ),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          for (final q in kOnboardingQuestions)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.isAr ? q.questionAr : q.questionEn,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            )),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: q.options.map((opt) {
                        final selected = _answers[q.id] == opt.$1;
                        return ChoiceChip(
                          label: Text(s.isAr ? opt.$3 : opt.$2),
                          selected: selected,
                          onSelected: (v) => setState(() {
                            if (v) {
                              _answers[q.id] = opt.$1;
                            } else {
                              _answers.remove(q.id);
                            }
                          }),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () {
              widget.controller.saveObstacleProfile(_answers, skipped: _answers.isEmpty);
              setState(() => _step = 2);
            },
            child: Text(s.next),
          ),
        ],
      );

  Widget _buildPermissionsStep(S s) => ListView(
        children: [
          Text(s.tr('Permissions (Optional)', 'الصلاحيات (اختيارية)'),
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(s.tr(
            'You control these and can turn them on or off anytime.',
            'إنت المتحكم فيها وتقدر تشغلها أو تقفلها في أي وقت.',
          )),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: Text(s.tr('Notifications', 'الإشعارات')),
              subtitle: Text(s.tr(
                'Used for gentle deadlines, start alerts, and break reminders.',
                'لتذكيرك بالمواعيد، بداية الجلسات، والاستراحات بهدوء.',
              )),
              trailing: OutlinedButton(
                onPressed: () => PlatformBridge.openPermissionSettings('notifications'),
                child: Text(s.tr('Allow', 'سماح')),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.phonelink_lock_outlined),
              title: Text(s.tr('Usage access & Overlay (App blocking)', 'صلاحية الاستخدام والطبقة (حظر التطبيقات)')),
              subtitle: Text(s.tr(
                'Used only during active focus sessions to pause distracting apps.',
                'تُستخدم فقط أثناء جلسات التركيز لإيقاف التطبيقات المشتّتة.',
              )),
              trailing: OutlinedButton(
                onPressed: () => PlatformBridge.openPermissionSettings('usageStats'),
                child: Text(s.tr('Open', 'فتح')),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => setState(() => _step = 3),
            child: Text(s.next),
          ),
        ],
      );

  Widget _buildStarterPlanStep(S s) {
    final plan = widget.controller.buildStarterPlan();
    return ListView(
      children: [
        Text(s.tr('Your Starter Plan (If–Then)', 'خطة البداية المقترحة'),
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(s.tr(
          'Based on your answers. Accept it, adjust it later, or skip.',
          'متصممة حسب إجاباتك. تقدر تقبلها أو تعدلها بعدين أو تتخطاها.',
        )),
        const SizedBox(height: 12),
        for (final b in plan)
          Card(
            child: ListTile(
              leading: Icon(b.isBreak ? Icons.coffee_outlined : Icons.center_focus_strong),
              title: Text('${weekdayLabel(b.weekday, s.isAr)} ${formatTimeHm(b.startHour, b.startMinute)} — ${b.title}'),
              subtitle: b.ifThenNote.isNotEmpty ? Text(b.ifThenNote) : null,
            ),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () {
            widget.controller.applyStarterPlan(plan);
            _complete();
          },
          child: Text(s.tr('Accept starter plan & start', 'قبول الخطة والبدء')),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => _complete(),
          child: Text(s.tr('Skip plan for now', 'تخطي الخطة مؤقتاً')),
        ),
      ],
    );
  }
}
