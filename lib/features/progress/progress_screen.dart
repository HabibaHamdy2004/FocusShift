import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/models/app_models.dart';
import '../../core/services/app_controller.dart';
import '../../shared/widgets/common_widgets.dart';

/// FR 11.1–11.3: Manual achievements log + weekly review & recommendations.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.controller});

  final AppController controller;

  Future<void> _addAchievement(BuildContext context) async {
    final s = S.of(context);
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.tr('Log a small win', 'سجّل إنجاز صغير')),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(
            hintText: s.tr('e.g. Opened my notes even when tired', 'مثال: فتحت المذكرة رغم إني تعبان'),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.cancel)),
          FilledButton(
            onPressed: () {
              controller.addAchievement(ctrl.text);
              Navigator.pop(ctx);
            },
            child: Text(s.save),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.tr('Progress & Weekly Review', 'الإنجازات والمراجعة'))),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addAchievement(context),
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final review = controller.buildWeeklyReview();
          final helped = review['helped'] as List<InterventionRecord>;
          final unhelpful = review['unhelpful'] as List<InterventionRecord>;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // FR 11.2: Weekly review summary (non-judgmental, no grades!)
              SectionHeader(s.tr('This week at a glance', 'ملخص الأسبوع')),
              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      context,
                      '${review['completedTasks']}',
                      s.tr('Tasks done', 'مهام منجزة'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _statCard(
                      context,
                      '${review['completedSessions']}',
                      s.tr('Focus sessions', 'جلسات تركيز'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _statCard(
                      context,
                      '${review['totalFocusMinutes']}${s.minutes}',
                      s.tr('Focus time', 'وقت تركيز'),
                    ),
                  ),
                ],
              ),
              // FR 11.3: Recommendations based on review
              SectionHeader(s.tr('Recommendations', 'اقتراحات بناءً على تجربتك')),
              if (helped.isNotEmpty)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.thumb_up_outlined),
                    title: Text(s.tr('Keep what helped you', 'كمّل على اللي نفع معاك')),
                    subtitle: Text(helped.map((e) => e.interventionTitle).join(' • ')),
                  ),
                ),
              if (unhelpful.isNotEmpty)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.swap_horiz),
                    title: Text(s.tr('Try gentler alternatives for:', 'جرّب بدايل أهدى لـ:')),
                    subtitle: Text(unhelpful.map((e) => e.interventionTitle).join(' • ')),
                  ),
                ),
              if (helped.isEmpty && unhelpful.isEmpty)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.lightbulb_outline),
                    title: Text(s.tr(
                      'No intervention feedback yet — check in after trying a suggestion in Buddy.',
                      'لسه مفيش تقييم لتدخلات — راجعها بعد ما تجرب اقتراح مع بادي.',
                    )),
                  ),
                ),
              // FR 11.1: Manual achievements log
              SectionHeader(s.tr('Achievements Log', 'سجل إنجازاتك')),
              if (controller.achievements.isEmpty)
                EmptyStateCard(
                  icon: Icons.emoji_events_outlined,
                  title: s.tr('No entries yet', 'لسه مفيش إنجازات مسجلة'),
                  subtitle: s.tr(
                    'Even tiny steps count. Tap + to write one down.',
                    'حتى الخطوات الصغيرة تستاهل تتكتب. اضغط + وسجل واحدة.',
                  ),
                )
              else
                for (final a in controller.achievements)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.check_circle_outline),
                      title: Text(a.text),
                      subtitle: Text(formatShortDate(a.createdAt)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => controller.deleteAchievement(a.id),
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }

  Widget _statCard(BuildContext context, String value, String label) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 2),
            Text(label, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
