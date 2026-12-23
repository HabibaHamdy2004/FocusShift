import 'package:flutter/widgets.dart';

/// Bilingual localization helper (English & Arabic with full RTL support).
/// Supports immediate language switching (FR 13.5).
class S {
  const S(this.languageCode);

  final String languageCode;

  bool get isAr => languageCode == 'ar';

  static S of(BuildContext context) {
    final code = Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    return S(code);
  }

  /// Pick localized string inline.
  String tr(String en, String ar) => isAr ? ar : en;

  // App & Navigation
  String get appName => 'FocusShift';
  String get navToday => tr('Today', 'اليوم');
  String get navTasks => tr('Tasks', 'المهام');
  String get navPlan => tr('Plan', 'الخطة');
  String get navBuddy => tr('Buddy', 'بادي');
  String get navProfile => tr('Profile', 'حسابي');

  // Common actions
  String get save => tr('Save', 'حفظ');
  String get cancel => tr('Cancel', 'إلغاء');
  String get delete => tr('Delete', 'حذف');
  String get edit => tr('Edit', 'تعديل');
  String get add => tr('Add', 'إضافة');
  String get done => tr('Done', 'تم');
  String get skip => tr('Skip', 'تخطي');
  String get next => tr('Next', 'التالي');
  String get back => tr('Back', 'رجوع');
  String get undo => tr('Undo', 'تراجع');
  String get close => tr('Close', 'إغلاق');
  String get confirm => tr('Confirm', 'تأكيد');
  String get reject => tr('Reject', 'رفض');
  String get accept => tr('Accept', 'قبول');
  String get postpone => tr('Postpone', 'تأجيل');
  String get start => tr('Start', 'ابدأ');
  String get pause => tr('Pause', 'إيقاف مؤقت');
  String get resume => tr('Resume', 'استكمال');
  String get settings => tr('Settings', 'الإعدادات');
  String get optional => tr('Optional', 'اختياري');
  String get minutes => tr('min', 'د');
  String get daysLeft => tr('days left', 'يوم متبقي');
  String get today => tr('Today', 'اليوم');
  String get overdue => tr('Past due time', 'عدّى معادها');
  String get personal => tr('Personal', 'شخصي');
  String get disclaimer => tr(
        'FocusShift provides self-help study support and does not replace professional care.',
        'FocusShift بيقدّم دعم ذاتي للمذاكرة ومش بديل عن المختصين.',
      );

  // Greeting
  String hi(String name) => isAr ? 'أهلاً يا $name' : 'Hi, $name';
}
