import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/models/app_models.dart';
import '../../core/services/app_controller.dart';
import '../../core/services/platform_bridge.dart';
import '../../shared/widgets/common_widgets.dart';

/// FR 13.1–13.6, FR 1.8, FR 4.3, FR 5.3, FR 7.12:
/// Theme (Dark default / Light), immediate AR/EN + RTL switch, feature toggles,
/// notifications, quiet hours, missed-task default, max chat follow-ups,
/// AI backend consent & URL, and view/delete personal data.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = controller;

    return Scaffold(
      appBar: AppBar(title: Text(s.settings)),
      body: ListenableBuilder(
        listenable: c,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SectionHeader(s.tr('Appearance & Language', 'المظهر واللغة')),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.dark_mode_outlined),
                    title: Text(s.tr('Dark Mode', 'الوضع الداكن')),
                    value: c.settings.isDarkMode,
                    onChanged: c.setDarkMode,
                  ),
                  ListTile(
                    leading: const Icon(Icons.language),
                    title: Text(s.tr('Language (RTL instant)', 'اللغة (تحويل فوري)')),
                    trailing: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'en', label: Text('EN')),
                        ButtonSegment(value: 'ar', label: Text('عربي')),
                      ],
                      selected: {c.settings.languageCode},
                      onSelectionChanged: (sel) => c.setLanguage(sel.first),
                    ),
                  ),
                ],
              ),
            ),
            SectionHeader(s.tr('Daily Planning & Missed Tasks', 'التخطيط والمهام الفائتة')),
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: Text(
                      '${s.tr("Max tasks shown on Today:", "أقصى عدد مهام يومياً:")} ${c.settings.maxDailyTasks}',
                    ),
                    subtitle: Slider(
                      value: c.settings.maxDailyTasks.toDouble(),
                      min: 1,
                      max: 12,
                      divisions: 11,
                      onChanged: (v) =>
                          c.updateSettings((st) => st.maxDailyTasks = v.round()),
                    ),
                  ),
                  ListTile(
                    title: Text(s.tr('Default response to missed tasks', 'الرد الافتراضي للمهام اللي فاتت')),
                    subtitle: DropdownButton<MissedTaskPolicy>(
                      isExpanded: true,
                      value: c.settings.missedTaskPolicy,
                      onChanged: (v) {
                        if (v != null) {
                          c.updateSettings((st) => st.missedTaskPolicy = v);
                        }
                      },
                      items: [
                        DropdownMenuItem(
                          value: MissedTaskPolicy.askFirst,
                          child: Text(s.tr('Show gentle options first', 'عرض خيارات لطيفة الأول')),
                        ),
                        DropdownMenuItem(
                          value: MissedTaskPolicy.autoReschedule,
                          child: Text(s.tr('Automatically reschedule', 'إعادة جدولة تلقائية')),
                        ),
                        DropdownMenuItem(
                          value: MissedTaskPolicy.openBuddy,
                          child: Text(s.tr('Open Buddy chat', 'فتح دردشة بادي')),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SectionHeader(s.tr('Notifications & Quiet Hours', 'الإشعارات وساعات الهدوء')),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(s.tr('Deadline & exam reminders', 'تذكير الامتحانات والمواعيد')),
                    value: c.settings.notifDeadlines,
                    onChanged: (v) => c.updateSettings((st) => st.notifDeadlines = v),
                  ),
                  SwitchListTile(
                    title: Text(s.tr('"Time to start" alerts', 'تنبيه "وقت البدء"')),
                    value: c.settings.notifStartAlerts,
                    onChanged: (v) => c.updateSettings((st) => st.notifStartAlerts = v),
                  ),
                  SwitchListTile(
                    title: Text(s.tr('Missed task check-ins', 'متابعة المهام الفائتة')),
                    value: c.settings.notifMissedTasks,
                    onChanged: (v) => c.updateSettings((st) => st.notifMissedTasks = v),
                  ),
                  SwitchListTile(
                    title: Text(s.tr('Intervention follow-ups', 'متابعة التدخلات')),
                    value: c.settings.notifFollowUps,
                    onChanged: (v) => c.updateSettings((st) => st.notifFollowUps = v),
                  ),
                  SwitchListTile(
                    title: Text(s.tr('Quiet hours', 'ساعات الهدوء')),
                    subtitle: Text(
                      '${formatTimeHm(c.settings.quietStartHour, 0)} – ${formatTimeHm(c.settings.quietEndHour, 0)}',
                    ),
                    value: c.settings.quietHoursEnabled,
                    onChanged: (v) => c.updateSettings((st) => st.quietHoursEnabled = v),
                  ),
                  ListTile(
                    title: Text(
                      '${s.tr("Max Buddy follow-ups / day:", "أقصى عدد رسائل متابعة من بادي يومياً:")} ${c.settings.maxBuddyFollowUpsPerDay}',
                    ),
                    subtitle: Slider(
                      value: c.settings.maxBuddyFollowUpsPerDay.toDouble(),
                      min: 0,
                      max: 6,
                      divisions: 6,
                      onChanged: (v) =>
                          c.updateSettings((st) => st.maxBuddyFollowUpsPerDay = v.round()),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.notifications_active_outlined),
                    title: Text(s.tr('System notification settings', 'إعدادات إشعارات النظام')),
                    trailing: const Icon(Icons.open_in_new),
                    onTap: () => PlatformBridge.openPermissionSettings('notifications'),
                  ),
                ],
              ),
            ),
            // FR 13.6: Enable/disable individual features immediately
            SectionHeader(s.tr('Features (apply immediately)', 'تفعيل/إيقاف الميزات (فوراً)')),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(s.tr('Buddy chat assistant', 'مساعد بادي')),
                    value: c.settings.featureBuddy,
                    onChanged: (v) => c.updateSettings((st) => st.featureBuddy = v),
                  ),
                  SwitchListTile(
                    title: Text(s.tr('Emotional support tools', 'أدوات الدعم العاطفي')),
                    value: c.settings.featureEmotionalSupport,
                    onChanged: (v) => c.updateSettings((st) => st.featureEmotionalSupport = v),
                  ),
                  SwitchListTile(
                    title: Text(s.tr('Distraction control', 'التحكم في التشتت')),
                    value: c.settings.featureDistractionControl,
                    onChanged: (v) => c.updateSettings((st) => st.featureDistractionControl = v),
                  ),
                  SwitchListTile(
                    title: Text(s.tr('Points & rewards', 'النقاط والمكافآت')),
                    value: c.settings.featureRewards,
                    onChanged: (v) => c.updateSettings((st) => st.featureRewards = v),
                  ),
                  SwitchListTile(
                    title: Text(s.tr('Weekly review & achievements', 'المراجعة الأسبوعية والإنجازات')),
                    value: c.settings.featureWeeklyReview,
                    onChanged: (v) => c.updateSettings((st) => st.featureWeeklyReview = v),
                  ),
                  SwitchListTile(
                    title: Text(s.tr('Rest & sleep reminders', 'تذكيرات الراحة والنوم')),
                    value: c.settings.featureRestSleep,
                    onChanged: (v) => c.updateSettings((st) => st.featureRestSleep = v),
                  ),
                  SwitchListTile(
                    title: Text(s.tr('WOOP task prompts', 'أسئلة WOOP للمهام')),
                    value: c.settings.featureWoop,
                    onChanged: (v) => c.updateSettings((st) => st.featureWoop = v),
                  ),
                ],
              ),
            ),
            // AI Backend (NO API key inside app!)
            SectionHeader(s.tr('Buddy AI Backend (Optional)', 'سيرفر بادي للذكاء الاصطناعي (اختياري)')),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.tr(
                        'No AI API key is ever stored in this app. By default Buddy works offline. If you deploy the included backend/, paste its HTTPS URL here.',
                        'مفيش أي مفتاح AI جوه التطبيق. بادي شغال أوفلاين افتراضياً. لو رفعت ملف backend/ على سيرفر، حط الرابط بتاعه هنا.',
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        s.tr('Allow sending study context to my backend', 'السماح بإرسال ملخص المذاكرة لسيرفري'),
                      ),
                      value: c.settings.aiDataConsentGiven,
                      onChanged: (v) => c.updateSettings((st) => st.aiDataConsentGiven = v),
                    ),
                    TextFormField(
                      initialValue: c.settings.aiBackendUrl,
                      decoration: const InputDecoration(
                        labelText: 'Backend URL',
                        hintText: 'https://your-project.cloudfunctions.net/buddyChat',
                      ),
                      onChanged: (v) => c.updateSettings((st) => st.aiBackendUrl = v.trim()),
                    ),
                  ],
                ),
              ),
            ),
            // Account Log out & FR 1.8: View & delete personal data
            SectionHeader(s.tr('Account & Personal Data', 'الحساب والبيانات الشخصية')),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: Text(s.tr('Log out', 'تسجيل الخروج')),
                    subtitle: c.account != null ? Text(c.account!.email) : null,
                    onTap: () {
                      c.signOut();
                      Navigator.of(context).popUntil((r) => r.isFirst);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.visibility_outlined),
                    title: Text(s.tr('View stored data summary', 'عرض ملخص البيانات المحفوظة')),
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(s.tr('Your stored data', 'بياناتك المحفوظة')),
                        content: Text(
                          'Profile: ${c.profile.name}\n'
                          'Tasks: ${c.tasks.length}\n'
                          'Exams: ${c.exams.length}\n'
                          'Goals: ${c.goals.length}\n'
                          'Focus sessions: ${c.focusHistory.length}\n'
                          'Chat threads: ${c.chatThreads.length}\n'
                          'Obstacle answers: ${c.obstacleProfile.answers.length}',
                        ),
                        actions: [
                          FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(s.close)),
                        ],
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.delete_forever_outlined, color: Theme.of(context).colorScheme.error),
                    title: Text(
                      s.tr('Delete all my data', 'مسح كل بياناتي'),
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                    onTap: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(s.tr('Delete all data?', 'تمسح كل البيانات؟')),
                          content: Text(s.tr(
                            'This clears your profile, tasks, history, and chats from this device.',
                            'ده هيمسح ملفك ومهامك وسجلاتك ومحادثاتك من الجهاز ده.',
                          )),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.cancel)),
                            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.delete)),
                          ],
                        ),
                      );
                      if (ok == true) await c.deleteAllPersonalData();
                    },
                  ),
                ],
              ),
            ),
            const SelfHelpDisclaimerBanner(),
          ],
        ),
      ),
    );
  }
}
