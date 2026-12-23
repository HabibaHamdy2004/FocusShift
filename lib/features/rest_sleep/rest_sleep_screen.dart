import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/services/app_controller.dart';
import '../../core/services/platform_bridge.dart';
import '../../shared/widgets/common_widgets.dart';

/// FR 12.1–12.2: Independent bedtime reminders, nighttime alerts,
/// and prolonged study break reminders outside focus sessions.
class RestSleepScreen extends StatelessWidget {
  const RestSleepScreen({super.key, required this.controller});

  final AppController controller;

  Future<void> _scheduleDaily(String title, String body, int id, int hour, int minute) async {
    final now = DateTime.now();
    var target = DateTime(now.year, now.month, now.day, hour, minute);
    if (target.isBefore(now)) target = target.add(const Duration(days: 1));
    await PlatformBridge.scheduleNotification(
      id: id,
      title: title,
      body: body,
      triggerAt: target,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = controller;

    return Scaffold(
      appBar: AppBar(title: Text(s.tr('Rest & Sleep', 'الراحة والنوم'))),
      body: ListenableBuilder(
        listenable: c,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.bedtime_outlined),
                    title: Text(s.tr('Bedtime reminder', 'تذكير وقت النوم')),
                    subtitle: Text(formatTimeHm(c.settings.bedtimeHour, c.settings.bedtimeMinute)),
                    value: c.settings.notifBedtime,
                    onChanged: (v) async {
                      c.updateSettings((st) => st.notifBedtime = v);
                      if (v) {
                        await _scheduleDaily(
                          s.tr('Time to wind down', 'وقت تهدأ وتستعد للنوم'),
                          s.tr('Resting helps memory stick.', 'الراحة بتثبّت المذاكرة.'),
                          9101,
                          c.settings.bedtimeHour,
                          c.settings.bedtimeMinute,
                        );
                      } else {
                        await PlatformBridge.cancelNotification(9101);
                      }
                    },
                  ),
                  ListTile(
                    title: Text(s.tr('Choose bedtime', 'اختيار معاد النوم')),
                    trailing: const Icon(Icons.access_time),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(
                          hour: c.settings.bedtimeHour,
                          minute: c.settings.bedtimeMinute,
                        ),
                      );
                      if (picked != null) {
                        c.updateSettings((st) {
                          st.bedtimeHour = picked.hour;
                          st.bedtimeMinute = picked.minute;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.nights_stay_outlined),
                    title: Text(s.tr('Late nighttime alert', 'تنبيه السهر المتأخر')),
                    subtitle: Text(
                      formatTimeHm(c.settings.nighttimeAlertHour, c.settings.nighttimeAlertMinute),
                    ),
                    value: c.settings.notifNighttimeAlert,
                    onChanged: (v) async {
                      c.updateSettings((st) => st.notifNighttimeAlert = v);
                      if (v) {
                        await _scheduleDaily(
                          s.tr('Gentle night check-in', 'تنبيه ليلي هادي'),
                          s.tr('It is getting late — tomorrow is fresh.', 'الوقت اتأخر — بكرة يوم جديد.'),
                          9102,
                          c.settings.nighttimeAlertHour,
                          c.settings.nighttimeAlertMinute,
                        );
                      } else {
                        await PlatformBridge.cancelNotification(9102);
                      }
                    },
                  ),
                  ListTile(
                    title: Text(s.tr('Choose nighttime alert time', 'اختيار وقت التنبيه الليلي')),
                    trailing: const Icon(Icons.access_time),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(
                          hour: c.settings.nighttimeAlertHour,
                          minute: c.settings.nighttimeAlertMinute,
                        ),
                      );
                      if (picked != null) {
                        c.updateSettings((st) {
                          st.nighttimeAlertHour = picked.hour;
                          st.nighttimeAlertMinute = picked.minute;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
            // FR 12.2: Break reminders after prolonged study outside focus sessions
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.coffee_outlined),
                    title: Text(s.tr('Study break reminders', 'تذكير بالاستراحة بعد مذاكرة طويلة')),
                    subtitle: Text(
                      '${s.tr("Every", "كل")} ${c.settings.studyBreakIntervalMinutes} ${s.minutes}',
                    ),
                    value: c.settings.notifStudyBreaks,
                    onChanged: (v) => c.updateSettings((st) => st.notifStudyBreaks = v),
                  ),
                  Slider(
                    value: c.settings.studyBreakIntervalMinutes.toDouble(),
                    min: 30,
                    max: 120,
                    divisions: 6,
                    onChanged: (v) =>
                        c.updateSettings((st) => st.studyBreakIntervalMinutes = v.round()),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.check),
                      label: Text(s.tr('I just took a short break', 'أخدت استراحة قصيرة دلوقتي')),
                      onPressed: () {
                        c.markStudyBreakTaken();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(s.tr('Nice job resting!', 'أحسنت إنك ريّحت نفسك!'))),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
