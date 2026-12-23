import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/l10n/app_strings.dart';
import 'core/services/app_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/account/auth_screen.dart';
import 'features/account/profile_screen.dart';
import 'features/buddy/buddy_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/planning/schedule_screen.dart';
import 'features/planning/today_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/tasks/task_editor_sheet.dart';
import 'features/tasks/tasks_screen.dart';
import 'shared/widgets/stuck_screen.dart';

/// Root app widget.
/// Only rebuilds MaterialApp when themeMode, language, or auth state changes
/// (avoids expensive full-app rebuilds & Arabic locale reloads on every tap).
class FocusShiftApp extends StatefulWidget {
  const FocusShiftApp({super.key, required this.controller});

  final AppController controller;

  @override
  State<FocusShiftApp> createState() => _FocusShiftAppState();
}

class _FocusShiftAppState extends State<FocusShiftApp> {
  late bool _isDarkMode;
  late String _languageCode;
  late bool _isSignedIn;
  late bool _hasAccount;

  @override
  void initState() {
    super.initState();
    _syncFromController();
    widget.controller.addListener(_onControllerChanged);
  }

  void _syncFromController() {
    _isDarkMode = widget.controller.settings.isDarkMode;
    _languageCode = widget.controller.settings.languageCode;
    _isSignedIn = widget.controller.isSignedIn;
    _hasAccount = widget.controller.account != null;
  }

  void _onControllerChanged() {
    final c = widget.controller;
    if (c.settings.isDarkMode != _isDarkMode ||
        c.settings.languageCode != _languageCode ||
        c.isSignedIn != _isSignedIn ||
        (c.account != null) != _hasAccount) {
      setState(_syncFromController);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FocusShift',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      locale: Locale(_languageCode),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Gate: new users see Create account; logged-out users see Log in.
      home: !_isSignedIn
          ? AuthScreen(
              key: ValueKey('auth_${_hasAccount ? "login" : "signup"}'),
              controller: c,
              initialSignUp: !_hasAccount,
            )
          : FocusShiftShell(controller: c),
    );
  }
}

class FocusShiftShell extends StatefulWidget {
  const FocusShiftShell({super.key, required this.controller});

  final AppController controller;

  @override
  State<FocusShiftShell> createState() => _FocusShiftShellState();
}

class _FocusShiftShellState extends State<FocusShiftShell> {
  int _index = 0;
  bool _offeredOnboarding = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_offeredOnboarding && !widget.controller.settings.onboardingCompleted) {
      _offeredOnboarding = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (!widget.controller.settings.onboardingCompleted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OnboardingScreen(controller: widget.controller),
            ),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = widget.controller;

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final showBuddy = c.settings.featureBuddy;
        final pages = <Widget>[
          TodayScreen(controller: c),
          TasksScreen(controller: c),
          ScheduleScreen(controller: c),
          if (showBuddy) BuddyScreen(controller: c),
          ProfileScreen(controller: c),
        ];
        final destinations = <NavigationDestination>[
          NavigationDestination(icon: const Icon(Icons.today), label: s.navToday),
          NavigationDestination(icon: const Icon(Icons.checklist), label: s.navTasks),
          NavigationDestination(icon: const Icon(Icons.calendar_month), label: s.navPlan),
          if (showBuddy)
            NavigationDestination(icon: const Icon(Icons.chat_bubble_outline), label: s.navBuddy),
          NavigationDestination(icon: const Icon(Icons.person_outline), label: s.navProfile),
        ];
        final safeIndex = _index.clamp(0, pages.length - 1);

        return Scaffold(
          appBar: AppBar(
            title: const Text('FocusShift'),
            actions: [
              IconButton(
                tooltip: s.tr('Add task', 'إضافة مهمة'),
                icon: const Icon(Icons.add),
                onPressed: () => showTaskEditorSheet(context, c),
              ),
              IconButton(
                tooltip: s.tr('Language', 'اللغة'),
                icon: const Icon(Icons.language),
                onPressed: () => c.setLanguage(s.isAr ? 'en' : 'ar'),
              ),
              IconButton(
                tooltip: s.settings,
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SettingsScreen(controller: c)),
                ),
              ),
            ],
          ),
          body: IndexedStack(index: safeIndex, children: pages),
          // PRESERVED EXACTLY AS ORIGINALLY IMPLEMENTED.
          floatingActionButton: buildPreservedStuckFab(context),
          bottomNavigationBar: NavigationBar(
            selectedIndex: safeIndex,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: destinations,
          ),
        );
      },
    );
  }
}
