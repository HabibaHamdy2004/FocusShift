import 'package:flutter/material.dart';

import '../../core/constants/interventions_data.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/models/app_models.dart';
import '../../core/services/app_controller.dart';
import '../../shared/widgets/common_widgets.dart';

/// Add/Edit task sheet (FR 6.1–6.11, FR 3.1, FR 3.6, FR 7.10, FR 9.6).
/// Supports creating a task with name only; all other details are optional.
Future<void> showTaskEditorSheet(
  BuildContext context,
  AppController controller, {
  TaskItem? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _TaskEditorSheet(controller: controller, existing: existing),
  );
}

class _TaskEditorSheet extends StatefulWidget {
  const _TaskEditorSheet({required this.controller, this.existing});

  final AppController controller;
  final TaskItem? existing;

  @override
  State<_TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends State<_TaskEditorSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _courseCtrl;
  late final TextEditingController _effortCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _whyCtrl;
  late final TextEditingController _goodEnoughCtrl;
  late final TextEditingController _maxTimeCtrl;
  late final TextEditingController _firstStepCtrl;
  late final TextEditingController _ifThenCtrl;
  late final TextEditingController _woopWishCtrl;
  late final TextEditingController _woopOutcomeCtrl;
  late final TextEditingController _woopObstacleCtrl;
  late final TextEditingController _woopPlanCtrl;
  late final TextEditingController _newStepCtrl;

  DateTime? _dueDate;
  EnergyLevel? _energy;
  TaskPriority _priority = TaskPriority.medium;
  String? _linkedGoalId;
  String _feeling = '';
  List<TaskStep> _steps = [];
  List<InterimDeadline> _interimDeadlines = [];
  bool _showMore = false;

  @override
  void initState() {
    super.initState();
    final t = widget.existing;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _courseCtrl = TextEditingController(text: t?.course ?? 'Personal');
    _effortCtrl = TextEditingController(
      text: t?.expectedEffortMinutes?.toString() ?? '',
    );
    _locationCtrl = TextEditingController(text: t?.workLocation ?? '');
    _whyCtrl = TextEditingController(text: t?.whyThisTask ?? '');
    _goodEnoughCtrl = TextEditingController(text: t?.goodEnoughDefinition ?? '');
    _maxTimeCtrl = TextEditingController(
      text: t?.maxTimeLimitMinutes?.toString() ?? '',
    );
    _firstStepCtrl = TextEditingController(text: t?.firstStepSuggestion ?? '');
    _ifThenCtrl = TextEditingController(text: t?.ifThenPlan ?? '');
    _woopWishCtrl = TextEditingController(text: t?.woop.wish ?? '');
    _woopOutcomeCtrl = TextEditingController(text: t?.woop.outcome ?? '');
    _woopObstacleCtrl = TextEditingController(text: t?.woop.obstacle ?? '');
    _woopPlanCtrl = TextEditingController(text: t?.woop.plan ?? '');
    _newStepCtrl = TextEditingController();

    _dueDate = t?.dueDate;
    _energy = t?.energyLevel;
    _priority = t?.priority ?? TaskPriority.medium;
    _linkedGoalId = t?.linkedGoalId;
    _feeling = t?.feeling ?? '';
    _steps = t != null
        ? t.steps.map((e) => TaskStep.fromJson(e.toJson())).toList()
        : [];
    _interimDeadlines = t != null
        ? t.interimDeadlines.map((e) => InterimDeadline.fromJson(e.toJson())).toList()
        : [];
    _showMore = t != null;
  }

  @override
  void dispose() {
    for (final c in [
      _titleCtrl,
      _courseCtrl,
      _effortCtrl,
      _locationCtrl,
      _whyCtrl,
      _goodEnoughCtrl,
      _maxTimeCtrl,
      _firstStepCtrl,
      _ifThenCtrl,
      _woopWishCtrl,
      _woopOutcomeCtrl,
      _woopObstacleCtrl,
      _woopPlanCtrl,
      _newStepCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _applyTemplate(TaskTemplate tpl) {
    setState(() {
      if (_titleCtrl.text.trim().isEmpty) _titleCtrl.text = tpl.name;
      if (_courseCtrl.text.trim().isEmpty || _courseCtrl.text == 'Personal') {
        _courseCtrl.text = tpl.course;
      }
      _steps = tpl.steps
          .map((s) => TaskStep(title: s.title, estimatedMinutes: s.estimatedMinutes))
          .toList();
    });
  }

  void _save() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;

    final c = widget.controller;
    final course = _courseCtrl.text.trim().isEmpty ? 'Personal' : _courseCtrl.text.trim();
    final effort = int.tryParse(_effortCtrl.text.trim());
    final maxTime = int.tryParse(_maxTimeCtrl.text.trim());
    final firstStep = _firstStepCtrl.text.trim().isEmpty
        ? c.suggestFirstStepFor(title)
        : _firstStepCtrl.text.trim();

    final woop = WoopPlan(
      wish: _woopWishCtrl.text.trim(),
      outcome: _woopOutcomeCtrl.text.trim(),
      obstacle: _woopObstacleCtrl.text.trim(),
      plan: _woopPlanCtrl.text.trim(),
    );

    if (widget.existing != null) {
      final updated = widget.existing!.clone()
        ..title = title
        ..course = course
        ..dueDate = _dueDate
        ..expectedEffortMinutes = effort
        ..energyLevel = _energy
        ..priority = _priority
        ..workLocation = _locationCtrl.text.trim()
        ..whyThisTask = _whyCtrl.text.trim()
        ..goodEnoughDefinition = _goodEnoughCtrl.text.trim()
        ..maxTimeLimitMinutes = maxTime
        ..linkedGoalId = _linkedGoalId
        ..feeling = _feeling
        ..firstStepSuggestion = firstStep
        ..ifThenPlan = _ifThenCtrl.text.trim()
        ..steps = _steps
        ..woop = woop
        ..interimDeadlines = _interimDeadlines;
      c.updateTask(updated, pushUndo: true, undoDesc: 'Edited "$title"');
    } else {
      final task = TaskItem(
        title: title,
        course: course,
        dueDate: _dueDate,
        expectedEffortMinutes: effort,
        energyLevel: _energy,
        priority: _priority,
        workLocation: _locationCtrl.text.trim(),
        whyThisTask: _whyCtrl.text.trim(),
        goodEnoughDefinition: _goodEnoughCtrl.text.trim(),
        maxTimeLimitMinutes: maxTime,
        linkedGoalId: _linkedGoalId,
        feeling: _feeling,
        firstStepSuggestion: firstStep,
        ifThenPlan: _ifThenCtrl.text.trim(),
        steps: _steps,
        woop: woop,
        interimDeadlines: _interimDeadlines,
      );
      c.addTask(task, pushUndo: true);
      if (_feeling.isNotEmpty) {
        c.addMoodEntry(_feeling, 'add_task', taskId: task.id);
      }
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = widget.controller;
    final cs = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.existing == null
                        ? s.tr('New task', 'مهمة جديدة')
                        : s.tr('Edit task', 'تعديل المهمة'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // FR 6.2: Name is the ONLY required field.
            TextField(
              controller: _titleCtrl,
              autofocus: widget.existing == null,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: s.tr('Task name', 'اسم المهمة'),
                hintText: s.tr('e.g. Read Chapter 4', 'مثال: قراءة الفصل الرابع'),
              ),
              onChanged: (val) {
                if (widget.existing == null && _firstStepCtrl.text.isEmpty && val.length > 4) {
                  setState(() {});
                }
              },
            ),
            if (_titleCtrl.text.trim().length > 3 && widget.existing == null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb_outline, size: 18, color: cs.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${s.tr("Small first step:", "أول خطوة صغيرة:")} ${c.suggestFirstStepFor(_titleCtrl.text)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => setState(() => _showMore = !_showMore),
                  icon: Icon(_showMore ? Icons.expand_less : Icons.tune),
                  label: Text(
                    _showMore
                        ? s.tr('Hide optional details', 'إخفاء التفاصيل الاختيارية')
                        : s.tr('More options (optional)', 'تفاصيل إضافية (اختياري)'),
                  ),
                ),
                const Spacer(),
                if (c.templates.isNotEmpty)
                  PopupMenuButton<TaskTemplate>(
                    onSelected: _applyTemplate,
                    itemBuilder: (_) => c.templates
                        .map((t) => PopupMenuItem(value: t, child: Text(t.name)))
                        .toList(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Row(
                        children: [
                          Icon(Icons.description_outlined, size: 16, color: cs.primary),
                          const SizedBox(width: 4),
                          Text(
                            s.tr('Template', 'قالب'),
                            style: TextStyle(color: cs.primary, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            if (_showMore) ...[
              const SizedBox(height: 8),
              // Course & Priority
              TextField(
                controller: _courseCtrl,
                decoration: InputDecoration(
                  labelText: s.tr('Course / Category (optional)', 'المادة / القسم (اختياري)'),
                  hintText: 'Personal',
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<TaskPriority>(
                initialValue: _priority,
                decoration: InputDecoration(labelText: s.tr('Priority', 'الأولوية')),
                items: [
                  DropdownMenuItem(value: TaskPriority.high, child: Text(s.tr('High', 'عالية'))),
                  DropdownMenuItem(value: TaskPriority.medium, child: Text(s.tr('Medium', 'متوسطة'))),
                  DropdownMenuItem(value: TaskPriority.low, child: Text(s.tr('Low', 'هادئة'))),
                ],
                onChanged: (v) => setState(() => _priority = v ?? TaskPriority.medium),
              ),
              const SizedBox(height: 10),
              // Due date + interim deadline suggestion (FR 6.11)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.event),
                      label: Text(_dueDate == null
                          ? s.tr('Set due date', 'تحديد ميعاد تسليم')
                          : formatShortDate(_dueDate!)),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 1)),
                          firstDate: DateTime(2026),
                          lastDate: DateTime(2032),
                        );
                        if (picked != null) {
                          setState(() {
                            _dueDate = DateTime(picked.year, picked.month, picked.day, 20, 0);
                          });
                        }
                      },
                    ),
                  ),
                  if (_dueDate != null) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: s.tr('Suggest interim deadlines', 'اقتراح مواعيد مرحلية'),
                      icon: const Icon(Icons.timeline),
                      onPressed: () {
                        final suggestions =
                            c.suggestInterimDeadlines(_dueDate!, _titleCtrl.text);
                        setState(() => _interimDeadlines = suggestions);
                      },
                    ),
                  ],
                ],
              ),
              if (_interimDeadlines.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  s.tr('Interim checkpoints (FR 6.11):', 'مواعيد مرحلية مقترحة:'),
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                for (var i = 0; i < _interimDeadlines.length; i++)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.flag_outlined, size: 18),
                    title: Text(_interimDeadlines[i].label),
                    subtitle: Text(formatShortDate(_interimDeadlines[i].dueDate)),
                    trailing: IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => setState(() => _interimDeadlines.removeAt(i)),
                    ),
                  ),
              ],
              const SizedBox(height: 10),
              // Effort & Energy
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _effortCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: s.tr('Effort (min)', 'الوقت المتوقع (د)'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<EnergyLevel?>(
                      initialValue: _energy,
                      decoration: InputDecoration(labelText: s.tr('Energy', 'الطاقة')),
                      items: [
                        DropdownMenuItem(value: null, child: Text(s.tr('Any', 'أي مستوى'))),
                        DropdownMenuItem(value: EnergyLevel.low, child: Text(s.tr('Low', 'خفيفة'))),
                        DropdownMenuItem(value: EnergyLevel.medium, child: Text(s.tr('Medium', 'متوسطة'))),
                        DropdownMenuItem(value: EnergyLevel.high, child: Text(s.tr('High', 'عالية'))),
                      ],
                      onChanged: (v) => setState(() => _energy = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Work location (FR 7.10) & Goal link (FR 6.10)
              TextField(
                controller: _locationCtrl,
                decoration: InputDecoration(
                  labelText: s.tr('Work location (optional)', 'مكان المذاكرة (اختياري)'),
                  hintText: s.tr('e.g. Library, desk', 'مثال: المكتبة، المكتب'),
                ),
              ),
              if (c.goals.isNotEmpty) ...[
                const SizedBox(height: 10),
                DropdownButtonFormField<String?>(
                  initialValue: _linkedGoalId,
                  decoration: InputDecoration(
                    labelText: s.tr('Link to personal goal', 'ربط بهدف شخصي'),
                  ),
                  items: [
                    DropdownMenuItem(value: null, child: Text(s.tr('None', 'بدون'))),
                    ...c.goals.map((g) => DropdownMenuItem(value: g.id, child: Text(g.title))),
                  ],
                  onChanged: (v) => setState(() => _linkedGoalId = v),
                ),
              ],
              const SizedBox(height: 10),
              // FR 6.9: Why this task?
              TextField(
                controller: _whyCtrl,
                decoration: InputDecoration(
                  labelText: s.tr('Why this task? (practical value)', 'ليه المهمة دي مهمة؟'),
                ),
              ),
              const SizedBox(height: 10),
              // FR 3.6: Good enough & max time
              TextField(
                controller: _goodEnoughCtrl,
                decoration: InputDecoration(
                  labelText: s.tr('"Good enough" level', 'مستوى "كفاية وحلو"'),
                  hintText: s.tr('What counts as finished?', 'إمتى تعتبر خلصت؟'),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _maxTimeCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: s.tr('Max time limit (min)', 'الحد الأقصى للوقت (د)'),
                ),
              ),
              const SizedBox(height: 10),
              // FR 6.5 & FR 9.6
              TextField(
                controller: _firstStepCtrl,
                decoration: InputDecoration(
                  labelText: s.tr('Small first step', 'أول خطوة صغيرة'),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _ifThenCtrl,
                decoration: InputDecoration(
                  labelText: s.tr(
                    'If a distraction arises, I will...',
                    'لو ظهر مشتت، هعمل...',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // FR 3.1: Mood check-in when adding a task
              if (c.settings.featureEmotionalSupport) ...[
                Text(
                  s.tr('How do you feel about this task?', 'إيه شعورك تجاه المهمة دي؟'),
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: kFeelingOptions.map((f) {
                    final selected = _feeling == f.$1;
                    return ChoiceChip(
                      label: Text(s.isAr ? f.$3 : f.$2),
                      selected: selected,
                      onSelected: (v) => setState(() => _feeling = v ? f.$1 : ''),
                    );
                  }).toList(),
                ),
              ],
              // FR 6.8: WOOP prompts
              if (c.settings.featureWoop) ...[
                const SizedBox(height: 12),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(s.tr('WOOP planning prompts', 'أسئلة WOOP للتخطيط')),
                  children: [
                    TextField(
                      controller: _woopWishCtrl,
                      decoration: InputDecoration(labelText: s.tr('Wish', 'الأمنية (Wish)')),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _woopOutcomeCtrl,
                      decoration: InputDecoration(labelText: s.tr('Outcome', 'النتيجة (Outcome)')),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _woopObstacleCtrl,
                      decoration: InputDecoration(labelText: s.tr('Obstacle', 'العائق (Obstacle)')),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _woopPlanCtrl,
                      decoration: InputDecoration(labelText: s.tr('Plan (If–Then)', 'الخطة (لو–يبقى)')),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ],
              // FR 6.7: Add, edit, reorder steps
              const SizedBox(height: 8),
              Text(
                s.tr('Task steps', 'خطوات المهمة'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _newStepCtrl,
                      decoration: InputDecoration(
                        hintText: s.tr('Add a small step...', 'أضف خطوة صغيرة...'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    icon: const Icon(Icons.add),
                    onPressed: () {
                      final text = _newStepCtrl.text.trim();
                      if (text.isEmpty) return;
                      setState(() {
                        _steps.add(TaskStep(title: text, estimatedMinutes: 10));
                        _newStepCtrl.clear();
                      });
                    },
                  ),
                ],
              ),
              if (_steps.isNotEmpty) ...[
                const SizedBox(height: 6),
                ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _steps.length,
                  onReorderItem: (oldIdx, newIdx) {
                    setState(() {
                      final item = _steps.removeAt(oldIdx);
                      _steps.insert(newIdx, item);
                    });
                  },
                  itemBuilder: (_, i) {
                    final step = _steps[i];
                    return ListTile(
                      key: ValueKey(step.id),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.drag_handle, size: 18),
                      title: Text(step.title),
                      subtitle: Text('${step.estimatedMinutes} ${s.minutes}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18),
                        onPressed: () => setState(() => _steps.removeAt(i)),
                      ),
                    );
                  },
                ),
              ],
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _save,
              child: Text(widget.existing == null ? s.tr('Add task', 'إضافة المهمة') : s.save),
            ),
          ],
        ),
      ),
    );
  }
}
