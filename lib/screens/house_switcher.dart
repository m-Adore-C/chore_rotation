import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:chore_rotation/screens/welcome_screen.dart';
import 'package:chore_rotation/state/house_state.dart';
import 'package:chore_rotation/theme.dart';

/// "SUNNY SIDE ⌄ • 6 MEMBERS" — tap to switch houses.
class HouseEyebrow extends StatelessWidget {
  const HouseEyebrow({super.key, required this.extra});
  final String extra;

  @override
  Widget build(BuildContext context) {
    final h = context.watch<HouseState>().active;
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        button: true,
        label: 'Switch house',
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => showHouseSwitcher(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Eyebrow(h?.name ?? 'No house')),
                const Icon(Icons.keyboard_arrow_down, size: 18),
                const SizedBox(width: 4),
                Eyebrow('• $extra'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void openWelcome(BuildContext context) {
  final state = context.read<HouseState>();
  Navigator.of(context).push(MaterialPageRoute(
    // The pushed route sits outside the provider, so hand the state over.
    builder: (_) => ChangeNotifierProvider.value(
      value: state,
      child: const WelcomeScreen(canGoBack: true),
    ),
  ));
}

void showHouseSwitcher(BuildContext context) {
  final state = context.read<HouseState>();
  showModalBottomSheet(
    context: context,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    isScrollControlled: true,
    shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: lineColor(context), width: 2),
      ),
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Your houses',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            for (final h in state.houses) ...[
              Block(
                color: h.id == state.active?.id ? yellow : Colors.white,
                onTap: () {
                  state.setActive(h.id);
                  Navigator.pop(ctx);
                },
                child: Row(
                  children: [
                    Expanded(
                      child: Text(h.name,
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w800)),
                    ),
                    if (h.isManager(state.uid)) const Eyebrow('Manager'),
                    if (h.id == state.active?.id) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.check_circle, size: 20),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 4),
            BigButton(
              label: 'Create or join another house',
              color: coral,
              icon: Icons.add,
              onPressed: () {
                Navigator.pop(ctx);
                openWelcome(context);
              },
            ),
          ],
        ),
      ),
    ),
  );
}
