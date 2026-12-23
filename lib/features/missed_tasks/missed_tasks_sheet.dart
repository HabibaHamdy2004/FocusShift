import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/models/app_models.dart';
import '../../core/services/app_controller.dart';
import '../buddy/buddy_screen.dart';

/// FR 5.1–5.7: Gentle, non-judgmental response to missed tasks/sessions.
/// Never deducts points or shows penalties.
Future<void> showMissedTaskOptionsSheet(
  BuildContext context,
  AppController controller,
  TaskItem task,
) {
  final s = S.of(context);
  return showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.tr('No pressure — it happens.', 'ولا يهمك، ده بيحصل عادي.'),
            style: Theme.of(ctx).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            '"${task.title}" — ${s.tr("Choose what feels easiest right now:", "اختار اللي يريحك دلوقتي:")}',
          ),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: Text(s.tr('Reschedule to nearest open slot', 'انقلها لأقرب وقت فاضي')),
            onTap: () {
              controller.rescheduleTaskToNearestSlot(task.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(s.tr('Moved to your nearest open slot.', 'اتنقلت لأقرب وقت فاضي.')),
                  action: SnackBarAction(
                    label: s.undo,
                    onPressed: () => controller.undoLastChange(),
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.unfold_less),
            title: Text(s.tr('Make the task smaller', 'صغّر المهمة لخطوات بسيطة')),
            onTap: () {
              controller.makeTaskSmaller(task.id);
              Navigator.pop(ctx);
            },
          ),
          ListTile(
            leading: const Icon(Icons.chat_bubble_outline),
            title: Text(s.tr('Talk with Buddy about what got in the way', 'اتكلم مع بادي عن اللي عطّلك')),
            onTap: () {
              Navigator.pop(ctx);
              final thread = controller.startChatThread(linkedTask: task);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Scaffold(
                    appBar: AppBar(title: Text(task.title)),
                    body: BuddyScreen(controller: controller, initialThreadId: thread.id),
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.skip_next),
            title: Text(s.tr('Skip this follow-up', 'تخطي المتابعة دي')),
            onTap: () => Navigator.pop(ctx),
          ),
        ],
      ),
    ),
  );
}
