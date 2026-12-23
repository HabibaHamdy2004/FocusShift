import 'package:flutter/material.dart';

/// PRESERVED EXACTLY AS ORIGINALLY IMPLEMENTED.
/// Do not redesign, remove, rename, replace, or modify this button or screen.
const Color _preservedCoral = Color(0xFFFF8A65);

FloatingActionButton buildPreservedStuckFab(BuildContext context) {
  return FloatingActionButton.extended(
    backgroundColor: _preservedCoral,
    foregroundColor: Colors.black,
    icon: const Icon(Icons.favorite_border),
    label: const Text("I'm stuck"),
    onPressed: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const StuckScreen()),
    ),
  );
}

class StuckScreen extends StatelessWidget {
  const StuckScreen({super.key});
  static const options = [
    (
      Icons.flag_outlined,
      "I don't know where to start",
      "We'll find a first step together.",
      'Open your material and read only the first heading.',
    ),
    (
      Icons.unfold_less,
      'It feels too big',
      'We can make it smaller.',
      'Pick one tiny part that takes 5 minutes.',
    ),
    (
      Icons.favorite_border,
      "I'm worried about it",
      "Let's take the pressure off.",
      'Breathe in for 4, out for 6. Do this 3 times.',
    ),
    (
      Icons.center_focus_strong,
      'I keep getting distracted',
      'Just one thing in front of you.',
      'Put your phone away and keep one page open.',
    ),
    (
      Icons.battery_2_bar,
      "I'm bored or low on energy",
      'A lighter start might help.',
      'Stand up, drink water, then do the easiest step.',
    ),
    (
      Icons.help_outline,
      'Not sure',
      "You don't need to know yet.",
      'Try working for just 2 minutes and see how it goes.',
    ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: const CloseButton(),
          title: const Text('A small reset'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              "What's getting in the way?",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const Text("One choice is enough. We'll start there."),
            const SizedBox(height: 12),
            for (final o in options)
              Card(
                child: ListTile(
                  leading: Icon(o.$1),
                  title: Text(o.$2),
                  subtitle: Text(o.$3),
                  onTap: () => showModalBottomSheet(
                    context: context,
                    builder: (_) => Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        o.$4,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            const Text(
              "Private. You're in control.",
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
}
