import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/models/app_models.dart';
import '../../core/services/app_controller.dart';
import '../../shared/widgets/common_widgets.dart';
import '../buddy/buddy_screen.dart';

/// FR 4.1–4.5: Track accepted interventions, verify outcomes, customize timing.
class FollowUpScreen extends StatelessWidget {
  const FollowUpScreen({super.key, required this.controller});

  final AppController controller;

  Future<void> _recordOutcome(
    BuildContext context,
    InterventionRecord record,
    InterventionOutcome outcome,
  ) async {
    final s = S.of(context);
    final commentCtrl = TextEditingController();
    final blockerCtrl = TextEditingController();
    bool keepInRoutine = outcome == InterventionOutcome.helped;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(record.interventionTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (outcome == InterventionOutcome.didNotHelp) ...[
                  TextField(
                    controller: blockerCtrl,
                    decoration: InputDecoration(
                      labelText: s.tr('What got in the way?', 'إيه اللي منعها تنفع؟'),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                TextField(
                  controller: commentCtrl,
                  decoration: InputDecoration(
                    labelText: s.tr('Optional comment', 'ملاحظة اختيارية'),
                  ),
                ),
                if (outcome == InterventionOutcome.helped) ...[
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: keepInRoutine,
                    onChanged: (v) => setLocal(() => keepInRoutine = v ?? false),
                    title: Text(
                      s.tr('Keep this in my regular study routine', 'ثبّتها في روتيني اليومي'),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.save)),
          ],
        ),
      ),
    );

    if (confirmed != true) return;
    controller.updateInterventionOutcome(
      recordId: record.id,
      outcome: outcome,
      comment: commentCtrl.text.trim(),
      blockerReason: blockerCtrl.text.trim(),
      keepInRoutine: keepInRoutine,
    );

    // FR 4.4 -> FR 2.9: On "Did not help", ask Buddy for an alternative!
    if (outcome == InterventionOutcome.didNotHelp && context.mounted) {
      final thread = controller.startChatThread();
      await controller.sendBuddyMessage(
        thread.id,
        '${record.difficultyLabel}. ${blockerCtrl.text.trim()}',
        forceAlternative: true,
      );
      if (!context.mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: Text(s.tr('Try an alternative', 'جرّب بديل تاني'))),
            body: BuddyScreen(controller: controller, initialThreadId: thread.id),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.tr('Interventions & Follow-Up', 'متابعة التدخلات'))),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.tr('Follow-up timing (FR 4.3)', 'توقيت وتكرار المتابعة'),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 6),
                    Text('${s.tr("Check in after", "اسألني بعد")} ${controller.settings.followUpDelayHours} h'),
                    Slider(
                      value: controller.settings.followUpDelayHours.toDouble(),
                      min: 1,
                      max: 72,
                      divisions: 12,
                      onChanged: (v) => controller.updateSettings(
                        (st) => st.followUpDelayHours = v.round(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SectionHeader(s.tr('Recorded interventions', 'التدخلات المسجلة')),
            if (controller.interventions.isEmpty)
              EmptyStateCard(
                icon: Icons.fact_check_outlined,
                title: s.tr('No accepted interventions yet', 'مفيش تدخلات متسجلة لسه'),
                subtitle: s.tr(
                  'When you accept a suggestion in Buddy, it shows up here for check-in.',
                  'لما تقبل أي اقتراح من بادي هيظهر هنا عشان نتابع معاك هل نفع ولا لأ.',
                ),
              )
            else
              for (final r in controller.interventions)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                r.interventionTitle,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ),
                            if (r.keptInRoutine)
                              Chip(label: Text(s.tr('In routine', 'في الروتين'))),
                          ],
                        ),
                        Text(
                          '${r.difficultyLabel} • ${formatShortDate(r.acceptedAt)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (r.outcomeComment.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(r.outcomeComment),
                          ),
                        const SizedBox(height: 10),
                        if (r.outcome == InterventionOutcome.pending)
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              FilledButton.tonal(
                                onPressed: () =>
                                    _recordOutcome(context, r, InterventionOutcome.helped),
                                child: Text(s.tr('Helped', 'نفع')),
                              ),
                              OutlinedButton(
                                onPressed: () => _recordOutcome(
                                    context, r, InterventionOutcome.partiallyHelped),
                                child: Text(s.tr('Partially helped', 'نفع شوية')),
                              ),
                              TextButton(
                                onPressed: () =>
                                    _recordOutcome(context, r, InterventionOutcome.didNotHelp),
                                child: Text(s.tr('Did not help', 'منفعش')),
                              ),
                            ],
                          )
                        else
                          Text(
                            r.outcome == InterventionOutcome.helped
                                ? s.tr('Outcome: Helped', 'النتيجة: نفع')
                                : (r.outcome == InterventionOutcome.partiallyHelped
                                    ? s.tr('Outcome: Partially helped', 'النتيجة: نفع شوية')
                                    : s.tr('Outcome: Did not help', 'النتيجة: منفعش')),
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
