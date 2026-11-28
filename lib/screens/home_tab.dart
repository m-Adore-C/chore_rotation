import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:chore_rotation/screens/house_switcher.dart';
import 'package:chore_rotation/state/house_state.dart';
import 'package:chore_rotation/theme.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.goDuties});
  final VoidCallback goDuties;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<HouseState>();
    final h = s.active;
    if (h == null) return const Loading();
    final messenger = ScaffoldMessenger.of(context);

    final mine = s.mineIn(h);
    final todo = mine.where((d) => !d.done).toList();
    final total = s.total(h);
    final done = s.doneCount(h);
    final pct = (s.progress(h) * 100).round();
    final headline = total == 0
        ? 'No duties yet.\nTime to set some.'
        : done == total
            ? 'All done.\nWhat a team.'
            : 'A tidy house.\nA happy bunch.';
    final myPoints = s.pointsOf(h, s.uid);
    final assigned = s.assignedPoints(h, s.uid);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        HouseEyebrow(extra: '${h.memberIds.length} members'),
        PageTitle('Hey, ${s.displayName}!'),
        const SizedBox(height: 18),
        Block(
          color: yellow,
          shadow: true,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow("This week's team effort"),
              const SizedBox(height: 10),
              Text(headline,
                  style: const TextStyle(
                      fontSize: 30, fontWeight: FontWeight.w900, height: 1.05)),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text('$done / $total duties done',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  Text('$pct%',
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 8),
              ProgressBar(s.progress(h)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Block(
          color: lilac,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('YOUR POINTS',
                        style: TextStyle(fontWeight: FontWeight.w900)),
                    Text('$myPoints pts',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('HOUSE RANK',
                        style: TextStyle(fontWeight: FontWeight.w900)),
                    Text('#${s.myRank(h)} of ${h.memberIds.length}',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(
              child: Text('Your turn today',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            ),
            TextButton(onPressed: goDuties, child: const Text('View rota →')),
          ],
        ),
        const SizedBox(height: 8),
        if (todo.isNotEmpty)
          Block(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(todo.first.name,
                          style: const TextStyle(
                              fontSize: 19, fontWeight: FontWeight.w800)),
                    ),
                    Text('+${todo.first.points} pts',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                    '${todo.first.repeat} • ${todo.length > 1 ? "${todo.length - 1} more after this" : "last one this week"}',
                    style: TextStyle(color: mutedColor(context))),
                const SizedBox(height: 12),
                BigButton(
                  label: 'Mark done',
                  icon: Icons.check,
                  onPressed: () => guard(messenger, s.toggleDone(h, todo.first)),
                ),
              ],
            ),
          )
        else
          Block(
            color: mint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("You're all clear.",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(mine.isEmpty
                    ? 'No duties assigned to you yet.'
                    : 'Everything on your list is done. Nice work.'),
              ],
            ),
          ),
        if (mine.isNotEmpty) ...[
          const SizedBox(height: 12),
          Block(
            color: mint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Your fair share this week',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                Text('${mine.length} duties · $assigned pts assigned'),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        Row(
          children: [
            const Eyebrow('Invite code'),
            const SizedBox(width: 10),
            Text(h.code,
                style: const TextStyle(
                    fontWeight: FontWeight.w900, letterSpacing: 2)),
            const Spacer(),
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: h.code));
                messenger.showSnackBar(SnackBar(
                    content: Text(
                        'Code ${h.code} copied. Share it with your housemates.')));
              },
              child: const Text('Copy ↗'),
            ),
          ],
        ),
      ],
    );
  }
}
