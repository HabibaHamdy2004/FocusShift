import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/models/app_models.dart';
import '../../core/services/app_controller.dart';

/// FR 6.6: Editable task templates with predefined steps and durations.
class TemplatesScreen extends StatelessWidget {
  const TemplatesScreen({super.key, required this.controller});

  final AppController controller;

  Future<void> _editTemplate(BuildContext context, {TaskTemplate? existing}) async {
    final s = S.of(context);
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final courseCtrl = TextEditingController(text: existing?.course ?? 'Personal');
    final stepCtrl = TextEditingController();
    final minCtrl = TextEditingController(text: '15');
    final steps = existing != null
        ? existing.steps.map((e) => TaskStep.fromJson(e.toJson())).toList()
        : <TaskStep>[];

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null
              ? s.tr('New template', 'قالب جديد')
              : s.tr('Edit template', 'تعديل القالب')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(labelText: s.tr('Template name', 'اسم القالب')),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: courseCtrl,
                  decoration: InputDecoration(labelText: s.tr('Default course', 'المادة الافتراضية')),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: stepCtrl,
                        decoration: InputDecoration(hintText: s.tr('Step title', 'اسم الخطوة')),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        controller: minCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(hintText: s.minutes),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () {
                        if (stepCtrl.text.trim().isEmpty) return;
                        setLocal(() {
                          steps.add(TaskStep(
                            title: stepCtrl.text.trim(),
                            estimatedMinutes: int.tryParse(minCtrl.text) ?? 15,
                          ));
                          stepCtrl.clear();
                        });
                      },
                    ),
                  ],
                ),
                for (var i = 0; i < steps.length; i++)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(steps[i].title),
                    subtitle: Text('${steps[i].estimatedMinutes} ${s.minutes}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => setLocal(() => steps.removeAt(i)),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.cancel)),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                controller.saveTemplate(TaskTemplate(
                  id: existing?.id,
                  name: nameCtrl.text.trim(),
                  course: courseCtrl.text.trim().isEmpty ? 'Personal' : courseCtrl.text.trim(),
                  steps: steps,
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

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.tr('Task Templates', 'قوالب المهام'))),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _editTemplate(context),
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.templates.length,
          itemBuilder: (_, i) {
            final tpl = controller.templates[i];
            final totalMin = tpl.steps.fold<int>(0, (sum, e) => sum + e.estimatedMinutes);
            return Card(
              child: ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(tpl.name),
                subtitle: Text('${tpl.steps.length} ${s.tr("steps", "خطوات")} • $totalMin ${s.minutes}'),
                onTap: () => _editTemplate(context, existing: tpl),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => controller.deleteTemplate(tpl.id),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
