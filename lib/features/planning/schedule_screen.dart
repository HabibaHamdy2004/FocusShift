import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/models/app_models.dart';
import '../../core/services/app_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common_widgets.dart';
import 'goals_screen.dart';

/// FR 7.1–7.9, FR 7.11, FR 10.4: Weekly schedule, recurring lectures,
/// distinct focus/break blocks, flexible template & starter plan.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  int _selectedDay = DateTime.now().weekday;

  Future<void> _addLecture() async {
    final s = S.of(context);
    final titleCtrl = TextEditingController();
    final courseCtrl = TextEditingController();
    int weekday = _selectedDay;
    int hour = 10;
    int duration = 60;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(s.tr('Add recurring lecture', 'إضافة محاضرة أسبوعية')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(labelText: s.tr('Lecture name', 'اسم المحاضرة')),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: courseCtrl,
                  decoration: InputDecoration(labelText: s.tr('Course', 'المادة')),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  initialValue: weekday,
                  decoration: InputDecoration(labelText: s.tr('Day', 'اليوم')),
                  items: List.generate(
                    7,
                    (i) => DropdownMenuItem(value: i + 1, child: Text(weekdayLabel(i + 1, s.isAr))),
                  ),
                  onChanged: (v) => setLocal(() => weekday = v ?? 1),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: hour,
                        decoration: InputDecoration(labelText: s.tr('Hour', 'الساعة')),
                        items: List.generate(
                          15,
                          (i) => DropdownMenuItem(value: i + 7, child: Text('${i + 7}:00')),
                        ),
                        onChanged: (v) => setLocal(() => hour = v ?? 10),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: duration,
                        decoration: InputDecoration(labelText: s.tr('Duration', 'المدة')),
                        items: [45, 60, 90, 120]
                            .map((m) => DropdownMenuItem(value: m, child: Text('$m ${s.minutes}')))
                            .toList(),
                        onChanged: (v) => setLocal(() => duration = v ?? 60),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.cancel)),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                widget.controller.addLecture(RecurringLecture(
                  title: titleCtrl.text.trim(),
                  course: courseCtrl.text.trim().isEmpty ? 'Personal' : courseCtrl.text.trim(),
                  weekday: weekday,
                  startHour: hour,
                  startMinute: 0,
                  durationMinutes: duration,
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

  Future<void> _showStarterPlan() async {
    final s = S.of(context);
    final c = widget.controller;
    final proposed = c.buildStarterPlan();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.tr('Starter Plan (If–Then)', 'خطة بداية مقترحة (لو–يبقى)'),
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              s.tr(
                'Built from your obstacle profile. Accept, modify later, or reject.',
                'متصممة حسب ملف العوائق بتاعك. تقدر تقبلها أو تعدلها أو ترفضها.',
              ),
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            for (final b in proposed)
              ListTile(
                dense: true,
                leading: Icon(b.isBreak ? Icons.coffee_outlined : Icons.center_focus_strong),
                title: Text('${weekdayLabel(b.weekday, s.isAr)} ${formatTimeHm(b.startHour, b.startMinute)} — ${b.title}'),
                subtitle: b.ifThenNote.isNotEmpty ? Text(b.ifThenNote) : null,
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(s.reject),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      c.applyStarterPlan(proposed);
                      Navigator.pop(ctx);
                    },
                    child: Text(s.accept),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = widget.controller;
    final cs = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final dayBlocks = c.scheduleBlocks.where((b) => b.weekday == _selectedDay).toList()
          ..sort((a, b) => (a.startHour * 60 + a.startMinute).compareTo(b.startHour * 60 + b.startMinute));
        final dayLectures = c.lectures.where((l) => l.weekday == _selectedDay).toList()
          ..sort((a, b) => (a.startHour * 60 + a.startMinute).compareTo(b.startHour * 60 + b.startMinute));

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.navPlan,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.track_changes_outlined, size: 18),
                  label: Text(s.tr('Goals', 'الأهداف')),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => GoalsScreen(controller: c)),
                  ),
                ),
              ],
            ),
            // Actions row
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.auto_awesome, size: 18),
                  label: Text(s.tr('Generate weekly plan', 'توليد خطة الأسبوع')),
                  onPressed: () => c.generateWeeklySchedule(),
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.play_lesson_outlined, size: 18),
                  label: Text(s.tr('Starter plan', 'خطة البداية')),
                  onPressed: _showStarterPlan,
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.class_outlined, size: 18),
                  label: Text(s.tr('Add lecture', 'محاضرة')),
                  onPressed: _addLecture,
                ),
                if (c.undoStack.isNotEmpty)
                  TextButton.icon(
                    icon: const Icon(Icons.undo, size: 18),
                    label: Text(s.undo),
                    onPressed: () => c.undoLastChange(),
                  ),
              ],
            ),
            // FR 7.9: Flexible daily template toggle
            Card(
              child: SwitchListTile(
                secondary: const Icon(Icons.waves_outlined),
                title: Text(s.tr('Flexible daily template', 'وضع اليوم المرن')),
                subtitle: Text(
                  s.tr(
                    'Adjustable periods with no alerts for missed slots.',
                    'فترات مرنة بدون أي تنبيهات على الأوقات اللي فاتت.',
                  ),
                ),
                value: c.settings.flexibleDailyMode,
                onChanged: (v) => c.updateSettings((st) => st.flexibleDailyMode = v),
              ),
            ),
            // Day picker
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(7, (i) {
                  final d = i + 1;
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: ChoiceChip(
                      label: Text(weekdayLabel(d, s.isAr)),
                      selected: _selectedDay == d,
                      onSelected: (_) => setState(() => _selectedDay = d),
                    ),
                  );
                }),
              ),
            ),
            if (dayLectures.isNotEmpty) ...[
              SectionHeader(s.tr('Recurring lectures', 'المحاضرات الأسبوعية')),
              for (final l in dayLectures)
                Card(
                  color: cs.secondaryContainer.withValues(alpha: 0.45),
                  child: ListTile(
                    leading: const Icon(Icons.class_outlined),
                    title: Text(l.title),
                    subtitle: Text(
                      '${formatTimeHm(l.startHour, l.startMinute)} • ${l.durationMinutes} ${s.minutes} • ${l.course}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => c.deleteLecture(l.id),
                    ),
                  ),
                ),
            ],
            SectionHeader(s.tr('Study blocks & breaks', 'فترات التركيز والراحة')),
            if (dayBlocks.isEmpty)
              EmptyStateCard(
                icon: Icons.calendar_today_outlined,
                title: s.tr('No blocks scheduled for this day', 'مفيش فترات متجدولة لليوم ده'),
                subtitle: s.tr(
                  'Tap "Generate weekly plan" or "Starter plan" to build one.',
                  'اضغط "توليد خطة الأسبوع" أو "خطة البداية" لتجهيز خطتك.',
                ),
              )
            else
              for (final b in dayBlocks)
                Card(
                  color: b.isBreak
                      ? AppColors.breakContainer(brightness)
                      : cs.primaryContainer.withValues(alpha: 0.55),
                  child: ListTile(
                    leading: Icon(
                      b.isBreak ? Icons.coffee_outlined : Icons.center_focus_strong,
                      color: b.isBreak
                          ? AppColors.breakAccent(brightness)
                          : AppColors.focusAccent(brightness),
                    ),
                    title: Text(b.title),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${formatTimeHm(b.startHour, b.startMinute)} • ${b.durationMinutes} ${s.minutes} • '
                          '${b.isBreak ? s.tr("Break", "راحة") : s.tr("Focus", "تركيز")}',
                        ),
                        if (b.ifThenNote.isNotEmpty)
                          Text(
                            b.ifThenNote,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => c.deleteScheduleBlock(b.id),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}
