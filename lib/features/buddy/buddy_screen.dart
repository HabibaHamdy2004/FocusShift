import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/models/app_models.dart';
import '../../core/services/app_controller.dart';
import '../../shared/widgets/common_widgets.dart';

/// FR 2.1–2.16, FR 3.9: Full Buddy chat assistant with linked tasks,
/// private emotional threads, style switcher, quick replies, confirmation cards,
/// undo support, and distress safety banner.
class BuddyScreen extends StatefulWidget {
  const BuddyScreen({super.key, required this.controller, this.initialThreadId});

  final AppController controller;
  final String? initialThreadId;

  @override
  State<BuddyScreen> createState() => _BuddyScreenState();
}

class _BuddyScreenState extends State<BuddyScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  late String _activeThreadId;

  @override
  void initState() {
    super.initState();
    _activeThreadId = widget.initialThreadId ?? widget.controller.chatThreads.first.id;
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    if (text.trim().isEmpty) return;
    _inputCtrl.clear();
    await widget.controller.sendBuddyMessage(_activeThreadId, text);
    if (!mounted) return;
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = widget.controller;
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final thread = c.chatThreads.where((t) => t.id == _activeThreadId).firstOrNull ??
            c.chatThreads.first;
        _activeThreadId = thread.id;

        return Column(
          children: [
            // Header bar: thread switcher, private emotional chat, style selector
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: thread.id,
                        isExpanded: true,
                        items: c.chatThreads.map((t) {
                          final prefix = t.isPrivateEmotional ? '🔒 ' : (t.linkedTaskId != null ? '📌 ' : '');
                          return DropdownMenuItem(
                            value: t.id,
                            child: Text(
                              '$prefix${t.title}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (id) {
                          if (id != null) setState(() => _activeThreadId = id);
                        },
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: s.tr('Private emotional chat', 'محادثة مشاعر خاصة'),
                    icon: const Icon(Icons.lock_outline),
                    onPressed: () {
                      final t = c.startChatThread(isPrivateEmotional: true);
                      setState(() => _activeThreadId = t.id);
                    },
                  ),
                  // FR 2.16: Preferred chat style selector
                  PopupMenuButton<ChatStyle>(
                    tooltip: s.tr('Chat style', 'أسلوب الحوار'),
                    icon: const Icon(Icons.tune),
                    initialValue: c.profile.chatStyle,
                    onSelected: (style) => c.updateProfile(chatStyle: style),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: ChatStyle.directSteps,
                        child: Text(s.tr('Direct steps', 'خطوات مباشرة')),
                      ),
                      PopupMenuItem(
                        value: ChatStyle.quickQuestions,
                        child: Text(s.tr('Quick questions', 'أسئلة سريعة')),
                      ),
                      PopupMenuItem(
                        value: ChatStyle.openConversation,
                        child: Text(s.tr('Open conversation', 'كلام مفتوح')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (thread.isPrivateEmotional)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  s.tr(
                    'Private chat — excluded from task screens and notification previews.',
                    'محادثة خاصة — مش بتظهر في شاشات المهام أو معاينة الإشعارات.',
                  ),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.primary),
                ),
              ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: SelfHelpDisclaimerBanner(),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scrollCtrl,
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                itemCount: thread.messages.length,
                itemBuilder: (_, i) {
                  final m = thread.messages[i];
                  return _MessageBubble(
                    message: m,
                    onQuickReply: _send,
                    onAccept: m.proposal == null
                        ? null
                        : () => c.confirmChatProposal(thread.id, m.proposal!),
                    onPostpone: m.proposal == null
                        ? null
                        : () => c.postponeChatProposal(m.proposal!),
                    onReject: m.proposal == null
                        ? null
                        : () => c.rejectChatProposal(thread.id, m.proposal!),
                  );
                },
              ),
            ),
            if (c.isBuddyTyping)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  s.tr('Buddy is thinking...', 'بادي بيفكر...'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            // Undo banner when Buddy/auto changed something (FR 5.5)
            if (c.undoStack.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        c.undoStack.first.description,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.undo, size: 16),
                      label: Text(s.undo),
                      onPressed: () => c.undoLastChange(),
                    ),
                  ],
                ),
              ),
            // Composer
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 84),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputCtrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      decoration: InputDecoration(
                        hintText: s.tr('Tell Buddy what is going on...', 'قول لبادي إيه اللي حاصل...'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    icon: const Icon(Icons.send),
                    onPressed: () => _send(_inputCtrl.text),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.onQuickReply,
    this.onAccept,
    this.onPostpone,
    this.onReject,
  });

  final ChatMessage message;
  final void Function(String) onQuickReply;
  final VoidCallback? onAccept;
  final VoidCallback? onPostpone;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final align = message.isUser ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart;
    final bg = message.isDistressAlert
        ? cs.error.withValues(alpha: 0.16)
        : (message.isUser ? cs.primaryContainer : cs.surfaceContainerHigh);

    return Align(
      alignment: align,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 330),
        child: Column(
          crossAxisAlignment:
              message.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(14),
                border: message.isDistressAlert ? Border.all(color: cs.error) : null,
              ),
              child: Text(message.text),
            ),
            // FR 2.7 & FR 2.8: Confirmation card with Accept / Postpone / Reject
            if (message.proposal != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message.proposal!.title,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${s.tr("For:", "لحل:")} ${message.proposal!.difficultyLabel}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: cs.primary),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        message.proposal!.explanation,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      if (message.proposal!.status == InterventionStatus.suggested)
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            FilledButton.tonal(
                              onPressed: onAccept,
                              child: Text(s.accept),
                            ),
                            OutlinedButton(
                              onPressed: onPostpone,
                              child: Text(s.postpone),
                            ),
                            TextButton(
                              onPressed: onReject,
                              child: Text(s.reject),
                            ),
                          ],
                        )
                      else
                        Text(
                          message.proposal!.status == InterventionStatus.accepted
                              ? s.tr('Accepted ✓', 'تم القبول ✓')
                              : (message.proposal!.status == InterventionStatus.postponed
                                  ? s.tr('Postponed', 'مؤجل')
                                  : s.tr('Skipped — offered another', 'اترفض — تم اقتراح بديل')),
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                        ),
                    ],
                  ),
                ),
              ),
            // FR 2.15: Quick-reply buttons
            if (message.quickReplies.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 4),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: message.quickReplies
                      .map(
                        (q) => ActionChip(
                          label: Text(q),
                          onPressed: () => onQuickReply(q),
                        ),
                      )
                      .toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
