import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/models/app_models.dart';
import '../../core/services/app_controller.dart';
import '../../shared/widgets/common_widgets.dart';

/// FR 6.4: Add exams and deadlines and see days remaining.
class ExamsScreen extends StatelessWidget {
  const ExamsScreen({super.key, required this.controller});

  final AppController controller;

  Future<void> _addExam(BuildContext context) async {
    final s = S.of(context);
    final titleCtrl = TextEditingController();
    final courseCtrl = TextEditingController();
    DateTime pickedDate = DateTime.now().add(const Duration(days: 7));

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(s.tr('Add exam / deadline', 'إضافة امتحان أو معاد')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(labelText: s.tr('Title', 'العنوان')),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: courseCtrl,
                decoration: InputDecoration(labelText: s.tr('Course', 'المادة')),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                icon: const Icon(Icons.event),
                label: Text(formatShortDate(pickedDate)),
                onPressed: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: pickedDate,
                    firstDate: DateTime(2026),
                    lastDate: DateTime(2032),
                  );
                  if (d != null) setLocal(() => pickedDate = d);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.cancel)),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                controller.addExam(ExamItem(
                  title: titleCtrl.text.trim(),
                  course: courseCtrl.text.trim().isEmpty ? 'Personal' : courseCtrl.text.trim(),
                  date: pickedDate,
                ));
                Navigator.pop(ctx);
              },
              child: Text(s.add),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: Text(s.tr('Exams & Deadlines', 'الامتحانات والمواعيد')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addExam(context),
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          if (controller.exams.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: EmptyStateCard(
                icon: Icons.event_available_outlined,
                title: s.tr('No exams added yet', 'لسه مفيش امتحانات مضافة'),
                subtitle: s.tr(
                  'Add upcoming exams to track days remaining.',
                  'أضف امتحاناتك الجاية عشان تتابع الأيام المتبقية.',
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.exams.length,
            itemBuilder: (_, i) {
              final e = controller.exams[i];
              final days = e.daysRemaining(now);
              final label = days > 0
                  ? '$days ${s.daysLeft}'
                  : (days == 0 ? s.today : s.overdue);
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.school_outlined),
                  title: Text(e.title),
                  subtitle: Text('${e.course} • ${formatShortDate(e.date)}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Chip(label: Text(label)),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => controller.deleteExam(e.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
