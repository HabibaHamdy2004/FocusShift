import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/models/app_models.dart';
import '../../core/services/app_controller.dart';
import '../../shared/widgets/common_widgets.dart';

/// FR 10.1–10.2, FR 5.7: Gentle points (never deducted) & user-chosen small rewards.
class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key, required this.controller});

  final AppController controller;

  Future<void> _addReward(BuildContext context) async {
    final s = S.of(context);
    final titleCtrl = TextEditingController();
    final costCtrl = TextEditingController(text: '15');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.tr('Add a small reward', 'أضف مكافأة صغيرة')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: InputDecoration(labelText: s.tr('Reward idea', 'فكرة المكافأة')),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: costCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: s.tr('Milestone points', 'عدد النقاط')),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.cancel)),
          FilledButton(
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              controller.addReward(RewardItem(
                title: titleCtrl.text.trim(),
                costPoints: int.tryParse(costCtrl.text) ?? 15,
              ));
              Navigator.pop(ctx);
            },
            child: Text(s.add),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(s.tr('Points & Rewards', 'النقاط والمكافآت'))),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addReward(context),
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: cs.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      '${controller.points}',
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                            color: cs.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      s.tr('Gentle effort points (never deducted)', 'نقاط جهدك (مش بتتخصم أبداً)'),
                      style: TextStyle(color: cs.onPrimaryContainer),
                    ),
                  ],
                ),
              ),
            ),
            SectionHeader(s.tr('Your small rewards', 'مكافآتك الصغيرة')),
            for (final r in controller.rewards)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.card_giftcard_outlined),
                  title: Text(r.title),
                  subtitle: Text('${r.costPoints} ${s.tr("pts", "ن")} • ${s.tr("Enjoyed", "استمتعت بيها")} ${r.timesClaimed}x'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FilledButton.tonal(
                        onPressed: () {
                          controller.claimReward(r.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(s.tr('Enjoy "${r.title}"!', 'استمتع بـ "${r.title}"!')),
                            ),
                          );
                        },
                        child: Text(s.tr('Claim', 'خدها')),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => controller.deleteReward(r.id),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
