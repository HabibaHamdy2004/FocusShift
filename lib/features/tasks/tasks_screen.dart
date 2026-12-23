import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/models/app_models.dart';
import '../../core/services/app_controller.dart';
import '../../shared/widgets/common_widgets.dart';
import '../buddy/buddy_screen.dart';
import '../focus/focus_screen.dart';
import 'exams_screen.dart';
import 'task_editor_sheet.dart';
import 'templates_screen.dart';

/// FR 6.1–6.11, FR 10.3: Tasks organized by course + Personal, with progress bars & steps.
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String _selectedCourse = 'ALL';

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = widget.controller;

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final courses = ['ALL', ...c.courseNames];
        final filtered = _selectedCourse == 'ALL'
            ? c.tasks
            : c.tasks.where((t) => t.course == _selectedCourse).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.navTasks,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                IconButton(
                  tooltip: s.tr('Exams & Deadlines', 'الامتحانات'),
                  icon: const Icon(Icons.school_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ExamsScreen(controller: c)),
                  ),
                ),
                IconButton(
                  tooltip: s.tr('Templates', 'القوالب'),
                  icon: const Icon(Icons.description_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => TemplatesScreen(controller: c)),
                  ),
                ),
                IconButton(
                  tooltip: s.tr('Add task', 'إضافة مهمة'),
                  icon: const Icon(Icons.add),
                  onPressed: () => showTaskEditorSheet(context, c),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: courses.map((course) {
                  final label = course == 'ALL'
                      ? s.tr('All', 'الكل')
                      : (course == 'Personal' ? s.personal : course);
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: _selectedCourse == course,
                      onSelected: (_) => setState(() => _selectedCourse = course),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),
            if (filtered.isEmpty)
              EmptyStateCard(
                icon: Icons.checklist_outlined,
                title: s.tr('No tasks here yet', 'مفيش مهام هنا لسه'),
                subtitle: s.tr(
                  'Tap + to add a task with just a name.',
                  'اضغط + لإضافة مهمة باسمها بس.',
                ),
                action: FilledButton.icon(
                  onPressed: () => showTaskEditorSheet(context, c),
                  icon: const Icon(Icons.add),
                  label: Text(s.tr('Add task', 'إضافة مهمة')),
                ),
              )
            else
              for (final task in filtered) _TaskCard(controller: c, task: task),
          ],
        );
      },
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.controller, required this.task});

  final AppController controller;
  final TaskItem task;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;

    return Card(
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: Checkbox(
          value: task.done,
          onChanged: (_) => controller.toggleTaskDone(task.id),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.done ? TextDecoration.lineThrough : null,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 2,
              children: [
                Text(
                  task.course == 'Personal' ? s.personal : task.course,
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
                ),
                if (task.dueDate != null)
                  Text(
                    '• ${formatShortDate(task.dueDate!)}',
                    style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
                  ),
                if (task.workLocation.isNotEmpty)
                  Text(
                    '• ${task.workLocation}',
                    style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            // FR 10.3: Progress bar & completion percentage
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(value: task.progress, minHeight: 5),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${task.progressPercent}%',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ],
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          if (task.firstStepSuggestion.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Icon(Icons.flag_outlined, size: 16, color: cs.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${s.tr("First step:", "أول خطوة:")} ${task.firstStepSuggestion}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          if (task.goodEnoughDefinition.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Icon(Icons.check_circle_outline, size: 16, color: cs.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${s.tr("Good enough:", "كفاية وحلو:")} ${task.goodEnoughDefinition}'
                      '${task.maxTimeLimitMinutes != null ? " (${task.maxTimeLimitMinutes} ${s.minutes})" : ""}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          if (task.whyThisTask.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '${s.tr("Why:", "ليه:")} ${task.whyThisTask}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
              ),
            ),
          if (task.steps.isNotEmpty)
            for (final step in task.steps)
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: step.done,
                onChanged: (_) {
                  final reward = controller.toggleStepDone(task.id, step.id);
                  if (reward != null && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          s.tr(
                            'Nice step! Small reward idea: ${reward.title}',
                            'خطوة حلوة! مكافأة صغيرة: ${reward.title}',
                          ),
                        ),
                      ),
                    );
                  }
                },
                title: Text(
                  step.title,
                  style: TextStyle(
                    decoration: step.done ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: Text('${step.estimatedMinutes} ${s.minutes}'),
              ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              FilledButton.tonalIcon(
                icon: const Icon(Icons.play_arrow, size: 18),
                label: Text(s.tr('Focus', 'تركيز')),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FocusScreen(controller: controller, initialTask: task),
                  ),
                ),
              ),
              if (controller.settings.featureBuddy)
                OutlinedButton.icon(
                  icon: const Icon(Icons.chat_bubble_outline, size: 16),
                  label: Text(s.tr('Ask Buddy', 'اسأل بادي')),
                  onPressed: () {
                    final thread = controller.startChatThread(linkedTask: task);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => Scaffold(
                          appBar: AppBar(title: Text(task.title)),
                          body: BuddyScreen(controller: controller, initialThreadId: thread.id),
                        ),
                      ),
                    );
                  },
                ),
              IconButton(
                tooltip: s.edit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => showTaskEditorSheet(context, controller, existing: task),
              ),
              IconButton(
                tooltip: s.delete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  controller.deleteTask(task.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(s.tr('Task removed', 'اتمسحت المهمة')),
                      action: SnackBarAction(
                        label: s.undo,
                        onPressed: () => controller.undoLastChange(),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
