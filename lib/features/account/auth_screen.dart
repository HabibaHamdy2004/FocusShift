import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/services/app_controller.dart';
import '../../shared/widgets/common_widgets.dart';

/// FR 1.1: Account creation & login screen.
/// Shown automatically on launch:
/// - New user (`account == null`) sees **Create account** first.
/// - Logged-out user (`account != null && !isSignedIn`) sees **Log in** first.
///
/// Uses salted SHA-256 offline-first storage right now; Firebase Auth setup
/// steps are documented in FIREBASE_SETUP.md.
class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.controller,
    this.initialSignUp = true,
  });

  final AppController controller;
  final bool initialSignUp;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late bool _isSignUp;
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscurePassword = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _isSignUp = widget.initialSignUp;
    if (!_isSignUp && widget.controller.account != null) {
      _emailCtrl.text = widget.controller.account!.email;
    }
  }

  @override
  void didUpdateWidget(covariant AuthScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSignUp != widget.initialSignUp) {
      _isSignUp = widget.initialSignUp;
      _error = null;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final c = widget.controller;
    final err = _isSignUp
        ? c.createAccount(
            name: _nameCtrl.text,
            email: _emailCtrl.text,
            password: _passCtrl.text,
          )
        : c.signIn(
            email: _emailCtrl.text,
            password: _passCtrl.text,
          );
    if (err != null) {
      setState(() => _error = err);
    } else if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isSignUp
              ? s.tr('Create Account', 'إنشاء حساب')
              : s.tr('Log In', 'تسجيل الدخول'),
        ),
        actions: [
          IconButton(
            tooltip: s.tr('Language', 'اللغة'),
            icon: const Icon(Icons.language),
            onPressed: () => widget.controller.setLanguage(s.isAr ? 'en' : 'ar'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 8),
            Icon(Icons.spa_outlined, size: 54, color: cs.primary),
            const SizedBox(height: 10),
            Text(
              s.appName,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              _isSignUp
                  ? s.tr(
                      'Create your account to save your study plan on this device.',
                      'اعمل حسابك عشان تحفظ خطة مذاكرتك على الجهاز.',
                    )
                  : s.tr(
                      'Welcome back. Log in to continue where you left off.',
                      'أهلاً برجوعك. سجّل دخول عشان تكمل من مكان ما وقفت.',
                    ),
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 22),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_isSignUp) ...[
                      TextField(
                        controller: _nameCtrl,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: s.tr('Your name', 'اسمك'),
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: s.tr('Email', 'الإيميل'),
                        prefixIcon: const Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passCtrl,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: s.tr('Password', 'كلمة المرور'),
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () =>
                              setState(() => _obscurePassword = !_obscurePassword),
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _error!,
                        style: TextStyle(color: cs.error, fontWeight: FontWeight.w500),
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _submit,
                      child: Text(
                        _isSignUp
                            ? s.tr('Create Account', 'إنشاء حساب')
                            : s.tr('Log In', 'تسجيل الدخول'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => setState(() {
                _isSignUp = !_isSignUp;
                _error = null;
              }),
              child: Text(
                _isSignUp
                    ? s.tr('Already have an account? Log in', 'عندك حساب؟ سجّل دخول')
                    : s.tr('New here? Create an account', 'جديد هنا؟ اعمل حساب'),
              ),
            ),
            const SizedBox(height: 8),
            const SelfHelpDisclaimerBanner(),
          ],
        ),
      ),
    );
  }
}
