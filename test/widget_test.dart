import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:focusshift/app.dart';
import 'package:focusshift/core/models/app_models.dart';
import 'package:focusshift/core/services/app_controller.dart';
import 'package:focusshift/core/services/buddy_engine.dart';
import 'package:focusshift/core/storage/local_store.dart';

Future<AppController> _createController({bool skipOnboarding = true}) async {
  SharedPreferences.setMockInitialValues({});
  final store = await LocalStore.create();
  final controller = AppController(store);
  if (skipOnboarding) controller.finishOnboarding();
  return controller;
}

void main() {
  testWidgets('Preserved I\'m stuck button and exact 6 options stay intact',
      (WidgetTester tester) async {
    final controller = await _createController();
    await tester.pumpWidget(FocusShiftApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text("I'm stuck"), findsOneWidget);
    await tester.tap(find.text("I'm stuck"));
    await tester.pumpAndSettle();

    expect(find.text('A small reset'), findsOneWidget);
    expect(find.text("I don't know where to start"), findsOneWidget);
    expect(find.text('It feels too big'), findsOneWidget);
    expect(find.text("I'm worried about it"), findsOneWidget);
    expect(find.text('I keep getting distracted'), findsOneWidget);
    expect(find.text("I'm bored or low on energy"), findsOneWidget);
    expect(find.text('Not sure'), findsOneWidget);
  });

  testWidgets('Dark Mode Olive & Beige is default and Arabic RTL switches immediately',
      (WidgetTester tester) async {
    final controller = await _createController();
    await tester.pumpWidget(FocusShiftApp(controller: controller));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(app.locale, const Locale('en'));

    controller.setLanguage('ar');
    await tester.pumpAndSettle();
    final updated = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(updated.locale, const Locale('ar'));
    expect(find.text('اليوم'), findsWidgets);
  });

  test('Offline account auth, task persistence, undo, and non-deducted points work',
      () async {
    final controller = await _createController();

    // FR 1.1 hashed local account
    expect(
      controller.createAccount(name: 'Habiba', email: 'h@example.com', password: 'password123'),
      isNull,
    );
    controller.signOut();
    expect(controller.signIn(email: 'h@example.com', password: 'wrong'), isNotNull);
    expect(controller.signIn(email: 'h@example.com', password: 'password123'), isNull);

    // FR 6.1 & 6.2 add task with name only
    final before = controller.tasks.length;
    controller.addTask(TaskItem(title: 'Quick review'), pushUndo: true);
    expect(controller.tasks.length, before + 1);

    // FR 5.5 undo works
    expect(controller.undoLastChange(), isTrue);
    expect(controller.tasks.length, before);

    // FR 10.1 & FR 5.7 points are awarded and never deducted
    controller.awardPoints(15);
    final pts = controller.points;
    controller.awardPoints(-10);
    expect(controller.points, pts);
  });

  test('Buddy detects severe distress and pauses interventions (FR 3.9)', () async {
    final controller = await _createController();
    final thread = controller.startChatThread(isPrivateEmotional: true);

    await controller.sendBuddyMessage(thread.id, 'I feel hopeless and want to hurt myself');
    expect(thread.distressStopped, isTrue);
    expect(thread.messages.last.isDistressAlert, isTrue);
    expect(thread.messages.last.proposal, isNull);
    expect(BuddyEngine.detectsSevereDistress('I want to die'), isTrue);
  });

  test('Buddy task creation requires confirmation card before modifying tasks (FR 2.8, 2.13)',
      () async {
    final controller = await _createController();
    final initialCount = controller.tasks.length;
    final thread = controller.chatThreads.first;

    await controller.sendBuddyMessage(thread.id, 'Add task: Read Physics notes');
    final proposal = thread.messages.last.proposal;
    expect(proposal, isNotNull);
    expect(proposal!.type, 'create_task');
    // Not created until student confirms!
    expect(controller.tasks.length, initialCount);

    controller.confirmChatProposal(thread.id, proposal);
    expect(controller.tasks.length, initialCount + 1);
  });
}
