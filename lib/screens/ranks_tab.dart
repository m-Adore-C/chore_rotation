import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:chore_rotation/screens/house_switcher.dart';
import 'package:chore_rotation/state/house_state.dart';
import 'package:chore_rotation/theme.dart';
import 'package:chore_rotation/utils.dart';

class RanksTab extends StatelessWidget {
  const RanksTab({super.key});

  static const _topColors = [yellow, lilac, sky];

  @override
  Widget build(BuildContext context) {
    final s = context.watch<HouseState>();
    final h = s.active;
    if (h == null) return const Loading();
    final rows = s.ranking(h);
    final top = rows.take(3).toList();
    final rest = rows.skip(3).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        HouseEyebrow(extra: 'Week ${isoWeek(DateTime.now())}'),
        const PageTitle('Big house energy.'),
        const SizedBox(height: 18),
        Block(
          color: yellow,
          shadow: true,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Eyebrow('${weekRangeLabel()} / House leaderboard'),
              const SizedBox(height: 8),
              const Text('Chores done.\nBragging rights won.',
                  style: TextStyle(
                      fontSize: 28, fontWeight: FontWeight.w900, height: 1.05)),
              const SizedBox(height: 8),
              const Text('Good for the house. Great for your ego.'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < top.length; i++) ...[
          Block(
            color: _topColors[i],
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Text('${i + 1}'.padLeft(2, '0'),
                      style: const TextStyle(
                          fontSize: 30, fontWeight: FontWeight.w900)),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          top[i].uid == s.uid ? '${top[i].name} (you)' : top[i].name,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w900)),
                      Text('${top[i].done} duties completed',
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                Text('${top[i].points} pts',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (rest.isNotEmpty)
          Block(
            child: Column(
              children: [
                for (var i = 0; i < rest.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 36,
                          child: Text('${i + 4}'.padLeft(2, '0'),
                              style: const TextStyle(fontWeight: FontWeight.w800)),
                        ),
                        Expanded(
                          child: Text(
                              rest[i].uid == s.uid
                                  ? '${rest[i].name} (you)'
                                  : rest[i].name,
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                        Text('${rest[i].points} pts',
                            style: const TextStyle(fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        Text('Points come from completed duties. A fresh start every time the manager shuffles a new week. Ties are broken by completed duties, then name.', style: TextStyle(fontSize: 12, color: mutedColor(context))),
      ],
    );
  }
}
