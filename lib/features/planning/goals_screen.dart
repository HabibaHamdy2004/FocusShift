import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/models/app_models.dart';
import '../../core/services/app_controller.dart';
import '../../shared/widgets/common_widgets.dart';

/// FR 7.11 & FR 10.4: Personal goals + one written weekly goal + progress bars.
class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  late final TextEditingController _weeklyGoalCtrl;

  @override
  void initState() {
    super.initState();
    _weeklyGoalCtrl = TextEditingController(text: widget.controller.profile.weeklyWrittenGoal);
  }

  @override
  void dispose() {
    _weeklyGoalCtrl.dispose();
    super.dispose();
  }

  Future<void> _addGoal() async {
    final s = S.of(context);
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '5');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.tr('New personal goal', 'هدف شخصي جديد')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: InputDecoration(labelText: s.tr('Goal title', 'عنوان الهدف')),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: targetCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: s.tr('Target steps/tasks', 'عدد الخطوات المطلوبة')),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.cancel)),
          FilledButton(
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              widget.controller.addGoal(PersonalGoal(
                title: titleCtrl.text.trim(),
                targetUnits: int.tryParse(targetCtrl.text) ?? 5,
              ));
              Navigator.pop(ctx);
            },
            child: Text(s.add),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = widget.controller;

    return Scaffold(
      appBar: AppBar(title: Text(s.tr('Personal & Weekly Goals', 'الأهداف الشخصية والأسبوعية'))),
      floatingActionButton: FloatingActionButton(
        onPressed: _addGoal,
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: c,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      s.tr('One written goal for this week', 'هدف مكتوب واحد للأسبوع ده'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _weeklyGoalCtrl,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: s.tr(
                          'e.g. Finish Calculus Chapter 3 without rushing',
                          'مثال: أخلص الفصل الثالث من غير استعجال',
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: FilledButton(
                        onPressed: () {
                          c.updateProfile(weeklyWrittenGoal: _weeklyGoalCtrl.text.trim());
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(s.tr('Weekly goal saved', 'تم حفظ هدف الأسبوع'))),
                          );
                        },
                        child: Text(s.save),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SectionHeader(s.tr('Personal Goals', 'أهدافك الشخصية')),
            if (c.goals.isEmpty)
              EmptyStateCard(
                icon: Icons.track_changes_outlined,
                title: s.tr('No personal goals yet', 'مفيش أهداف شخصية لسه'),
                subtitle: s.tr(
                  'Link tasks to goals to watch your progress gently grow.',
                  'اربط مهامك بأهدافك وشوف تقدمك بيكبر بهدوء.',
                ),
              )
            else
              for (final g in c.goals)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(g.title, style: Theme.of(context).textTheme.titleSmall),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () {
                                g.completedUnits += 1;
                                c.updateGoal(g);
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => c.deleteGoal(g.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: LinearProgressIndicator(value: g.progress, minHeight: 7),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${g.completedUnits} / ${g.targetUnits} (${(g.progress * 100).round()}%)',
                          style: Theme.of(context).textTheme.bodySmall,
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
