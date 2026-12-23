import 'package:flutter/material.dart';

import 'app.dart';
import 'core/services/app_controller.dart';
import 'core/storage/local_store.dart';

export 'app.dart' show FocusShiftApp;
export 'shared/widgets/stuck_screen.dart' show StuckScreen;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await LocalStore.create();
  final controller = AppController(store);
  runApp(FocusShiftApp(controller: controller));
}
