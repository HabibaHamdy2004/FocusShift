import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/services/app_controller.dart';
import '../../core/services/platform_bridge.dart';
import '../../shared/widgets/common_widgets.dart';

/// FR 9.1–9.6, FR 1.9: Personal blocklist (apps & websites), waiting period,
/// notification muting/batching, If–Then plan, and native Android permissions.
class DistractionScreen extends StatefulWidget {
  const DistractionScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<DistractionScreen> createState() => _DistractionScreenState();
}

class _DistractionScreenState extends State<DistractionScreen> {
  final _appCtrl = TextEditingController();
  final _siteCtrl = TextEditingController();
  late final TextEditingController _ifThenCtrl;
  Map<String, bool> _perms = {};

  @override
  void initState() {
    super.initState();
    _ifThenCtrl = TextEditingController(text: widget.controller.settings.defaultIfThenPlan);
    _refreshPerms();
  }

  Future<void> _refreshPerms() async {
    final p = await PlatformBridge.getPermissionStatus();
    if (mounted) setState(() => _perms = p);
  }

  @override
  void dispose() {
    _appCtrl.dispose();
    _siteCtrl.dispose();
    _ifThenCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = widget.controller;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(s.tr('Distraction Control', 'التحكم في التشتت'))),
      body: ListenableBuilder(
        listenable: c,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Clear explanation of Android limitations
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cs.secondaryContainer.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Text(
                s.tr(
                  'Android note: App blocking uses Usage Access & Overlay permissions that you control. Website domain blocking inside browsers has platform limits (a local VPN DNS filter or Accessibility service is restricted by Google Play).',
                  'ملاحظة أندرويد: حظر التطبيقات بيعتمد على صلاحيات الاستخدام والطبقة اللي إنت بتتحكم فيها. حظر المواقع جوه المتصفحات له قيود في أندرويد (فلتر VPN محلي أو Accessibility عليها قيود في Google Play).',
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            SectionHeader(s.tr('Settings during focus sessions', 'إعدادات أثناء جلسات التركيز')),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(s.tr('Block selected apps during focus', 'حظر التطبيقات المختارة أثناء التركيز')),
                    value: c.settings.blockingEnabledDuringFocus,
                    onChanged: (v) async {
                      if (!v && c.activeFocus != null) {
                        // FR 9.4: Waiting period before disabling during active session
                        await _showWaitingDialog(context, c.settings.disableWaitSeconds);
                      } else {
                        c.updateSettings((st) => st.blockingEnabledDuringFocus = v);
                      }
                    },
                  ),
                  SwitchListTile(
                    title: Text(s.tr('Mute & batch notifications', 'كتم الإشعارات وتجميعها')),
                    value: c.settings.muteNotificationsDuringFocus,
                    onChanged: (v) =>
                        c.updateSettings((st) => st.muteNotificationsDuringFocus = v),
                  ),
                  ListTile(
                    title: Text(
                      '${s.tr("Waiting period to disable:", "فترة الانتظار لإيقاف الحظر:")} ${c.settings.disableWaitSeconds}s',
                    ),
                    subtitle: Slider(
                      value: c.settings.disableWaitSeconds.toDouble(),
                      min: 5,
                      max: 120,
                      divisions: 23,
                      onChanged: (v) =>
                          c.updateSettings((st) => st.disableWaitSeconds = v.round()),
                    ),
                  ),
                ],
              ),
            ),
            SectionHeader(s.tr('Android permissions', 'صلاحيات أندرويد')),
            Card(
              child: Column(
                children: [
                  _permTile(
                    s.tr('Usage access', 'معرفة التطبيق المفتوح'),
                    _perms['usageStats'] == true,
                    () => PlatformBridge.openPermissionSettings('usageStats'),
                    s,
                  ),
                  _permTile(
                    s.tr('Display over other apps', 'العرض فوق التطبيقات'),
                    _perms['overlay'] == true,
                    () => PlatformBridge.openPermissionSettings('overlay'),
                    s,
                  ),
                  _permTile(
                    s.tr('Notification listener (mute & batch)', 'كتم وتجميع الإشعارات'),
                    _perms['notificationListener'] == true,
                    () => PlatformBridge.openPermissionSettings('notificationListener'),
                    s,
                  ),
                ],
              ),
            ),
            // FR 9.6: If-Then distraction plan
            SectionHeader(s.tr('"If a distraction arises, I will..."', 'خطة "لو ظهر مشتت، هعمل..."')),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _ifThenCtrl,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: s.tr('Write your backup action...', 'اكتب خطة الطوارئ...'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: FilledButton(
                        onPressed: () {
                          c.updateSettings((st) => st.defaultIfThenPlan = _ifThenCtrl.text.trim());
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(s.tr('Plan saved', 'تم حفظ الخطة'))),
                          );
                        },
                        child: Text(s.save),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // FR 9.2: Blocked apps list
            SectionHeader(s.tr('Blocked apps (package names)', 'التطبيقات المحظورة')),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _appCtrl,
                    decoration: const InputDecoration(hintText: 'e.g. com.instagram.android'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    final pkg = _appCtrl.text.trim();
                    if (pkg.isEmpty) return;
                    c.updateSettings((st) {
                      if (!st.blockedApps.contains(pkg)) st.blockedApps.add(pkg);
                    });
                    _appCtrl.clear();
                  },
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: c.settings.blockedApps
                  .map((app) => InputChip(
                        label: Text(app),
                        onDeleted: () => c.updateSettings((st) => st.blockedApps.remove(app)),
                      ))
                  .toList(),
            ),
            // FR 9.2: Blocked websites list
            SectionHeader(s.tr('Blocked websites', 'المواقع المحظورة')),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _siteCtrl,
                    decoration: const InputDecoration(hintText: 'e.g. youtube.com'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    final site = _siteCtrl.text.trim().toLowerCase();
                    if (site.isEmpty) return;
                    c.updateSettings((st) {
                      if (!st.blockedWebsites.contains(site)) st.blockedWebsites.add(site);
                    });
                    _siteCtrl.clear();
                  },
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: c.settings.blockedWebsites
                  .map((site) => InputChip(
                        label: Text(site),
                        onDeleted: () =>
                            c.updateSettings((st) => st.blockedWebsites.remove(site)),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _permTile(String title, bool granted, VoidCallback onOpen, S s) {
    return ListTile(
      leading: Icon(granted ? Icons.check_circle_outline : Icons.radio_button_unchecked),
      title: Text(title),
      trailing: TextButton(
        onPressed: onOpen,
        child: Text(granted ? s.tr('Enabled', 'مفعل') : s.tr('Grant', 'تفعيل')),
      ),
    );
  }

  Future<void> _showWaitingDialog(BuildContext context, int seconds) async {
    final s = S.of(context);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _WaitCountdownDialog(
        seconds: seconds,
        onAllowed: () {
          widget.controller.updateSettings((st) => st.blockingEnabledDuringFocus = false);
          PlatformBridge.stopFocusBlocking();
          Navigator.pop(ctx);
        },
        s: s,
      ),
    );
  }
}

class _WaitCountdownDialog extends StatefulWidget {
  const _WaitCountdownDialog({required this.seconds, required this.onAllowed, required this.s});

  final int seconds;
  final VoidCallback onAllowed;
  final S s;

  @override
  State<_WaitCountdownDialog> createState() => _WaitCountdownDialogState();
}

class _WaitCountdownDialogState extends State<_WaitCountdownDialog> {
  late int _left;

  @override
  void initState() {
    super.initState();
    _left = widget.seconds;
    _tick();
  }

  void _tick() {
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted || _left <= 0) return;
      setState(() => _left--);
      _tick();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.s.tr('Pause before disabling', 'استنى لحظة قبل ما توقف الحظر')),
      content: Text(
        _left > 0
            ? widget.s.tr(
                'Waiting $_left seconds so your choice stays intentional.',
                'انتظر $_left ثانية عشان قرارك يكون واعي ومش تلقائي.',
              )
            : widget.s.tr('You can now disable blocking.', 'تقدر توقف الحظر دلوقتي.'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(widget.s.tr('Keep blocking', 'كمّل الحظر'))),
        FilledButton(
          onPressed: _left <= 0 ? widget.onAllowed : null,
          child: Text(widget.s.tr('Disable', 'إيقاف')),
        ),
      ],
    );
  }
}
