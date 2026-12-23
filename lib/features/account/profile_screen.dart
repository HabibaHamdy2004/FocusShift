import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/services/app_controller.dart';
import '../../shared/widgets/common_widgets.dart';
import '../distraction/distraction_screen.dart';
import '../emotional_support/emotional_support_screen.dart';
import '../follow_up/follow_up_screen.dart';
import '../onboarding/onboarding_screen.dart';
import '../progress/progress_screen.dart';
import '../rest_sleep/rest_sleep_screen.dart';
import '../rewards/rewards_screen.dart';
import '../settings/settings_screen.dart';
import 'auth_screen.dart';

/// FR 1.2, FR 1.8 & central hub for all FocusShift modules.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.controller});

  final AppController controller;

  Future<void> _editProfile(BuildContext context) async {
    final s = S.of(context);
    final c = controller;
    final nameCtrl = TextEditingController(text: c.profile.name);
    final scheduleCtrl = TextEditingController(text: c.profile.classScheduleSummary);
    final startCtrl = TextEditingController(text: c.profile.preferredWorkStart);
    final endCtrl = TextEditingController(text: c.profile.preferredWorkEnd);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.tr('Edit Profile', 'تعديل الملف الشخصي')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(labelText: s.tr('Name', 'الاسم')),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: scheduleCtrl,
                maxLines: 2,
                decoration: InputDecoration(labelText: s.tr('Class schedule summary', 'ملخص جدول المحاضرات')),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: startCtrl,
                      decoration: InputDecoration(labelText: s.tr('Work start', 'بداية المذاكرة')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: endCtrl,
                      decoration: InputDecoration(labelText: s.tr('Work end', 'نهاية المذاكرة')),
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
              c.updateProfile(
                name: nameCtrl.text,
                classScheduleSummary: scheduleCtrl.text.trim(),
                preferredWorkStart: startCtrl.text.trim(),
                preferredWorkEnd: endCtrl.text.trim(),
              );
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
    final c = controller;

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final initial = c.profile.name.isNotEmpty ? c.profile.name[0].toUpperCase() : 'F';
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            Text(
              s.navProfile,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Text(initial)),
                title: Text(c.profile.name),
                subtitle: Text(
                  '${c.profile.preferredWorkStart}–${c.profile.preferredWorkEnd} • '
                  '${s.tr("Focus", "تركيز")}: ${c.profile.defaultFocusMinutes} ${s.minutes}',
                ),
                trailing: IconButton(
                  tooltip: s.edit,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _editProfile(context),
                ),
              ),
            ),
            SectionHeader(s.tr('Tools & Modules', 'الأدوات والأقسام')),
            if (c.settings.featureEmotionalSupport)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.spa_outlined),
                  title: Text(s.tr('Emotional Support', 'الدعم العاطفي')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => EmotionalSupportScreen(controller: c)),
                  ),
                ),
              ),
            if (c.settings.featureDistractionControl)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.phonelink_lock_outlined),
                  title: Text(s.tr('Distraction Control', 'التحكم في التشتت')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => DistractionScreen(controller: c)),
                  ),
                ),
              ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.fact_check_outlined),
                title: Text(s.tr('Follow-Up & Outcomes', 'متابعة التدخلات')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => FollowUpScreen(controller: c)),
                ),
              ),
            ),
            if (c.settings.featureRewards)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.stars_outlined),
                  title: Text(s.tr('Rewards & Points', 'النقاط والمكافآت')),
                  subtitle: Text('${c.points} ${s.tr("points", "نقطة")}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => RewardsScreen(controller: c)),
                  ),
                ),
              ),
            if (c.settings.featureWeeklyReview)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.insights_outlined),
                  title: Text(s.tr('Progress & Weekly Review', 'الإنجازات والمراجعة الأسبوعية')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ProgressScreen(controller: c)),
                  ),
                ),
              ),
            if (c.settings.featureRestSleep)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.bedtime_outlined),
                  title: Text(s.tr('Rest & Sleep', 'الراحة والنوم')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => RestSleepScreen(controller: c)),
                  ),
                ),
              ),
            SectionHeader(s.tr('Account & Setup', 'الحساب والإعداد')),
            Card(
              child: ListTile(
                leading: const Icon(Icons.quiz_outlined),
                title: Text(s.tr('Obstacle Questionnaire', 'استبيان عوائق المذاكرة')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => OnboardingScreen(controller: c)),
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: Text(s.settings),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SettingsScreen(controller: c)),
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.logout),
                title: Text(c.account == null
                    ? s.tr('Create account / Log in', 'إنشاء حساب / دخول')
                    : s.tr('Log out', 'تسجيل الخروج')),
                subtitle: c.account != null ? Text(c.account!.email) : null,
                onTap: () => c.signOut(),
              ),
            ),
          ],
        );
      },
    );
  }
}
