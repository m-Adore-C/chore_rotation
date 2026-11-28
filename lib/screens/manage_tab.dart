import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:chore_rotation/screens/house_switcher.dart';
import 'package:chore_rotation/state/auth_state.dart';
import 'package:chore_rotation/state/house_state.dart';
import 'package:chore_rotation/state/theme_state.dart';
import 'package:chore_rotation/theme.dart';

class ManageTab extends StatelessWidget {
  const ManageTab({super.key, required this.goDuties});
  final VoidCallback goDuties;

  Color _color(HouseStatus st) {
    switch (st) {
      case HouseStatus.onTrack:
        return mint;
      case HouseStatus.fallingBehind:
        return coral;
      case HouseStatus.allDone:
        return yellow;
      case HouseStatus.empty:
        return Colors.white;
    }
  }

  String _label(HouseStatus st) {
    switch (st) {
      case HouseStatus.onTrack:
        return 'On track';
      case HouseStatus.fallingBehind:
        return 'Falling behind';
      case HouseStatus.allDone:
        return 'All done';
      case HouseStatus.empty:
        return 'No duties yet';
    }
  }

  String _modeLabel(ThemeMode m) {
    switch (m) {
      case ThemeMode.system:
        return 'System';
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<HouseState>();
    final auth = context.watch<AuthState>();
    final theme = context.watch<ThemeState>();
    final active = s.active;
    final messenger = ScaffoldMessenger.of(context);

    final managesAny = s.houses.any((h) => h.isManager(s.uid));
    final good = s.houses
        .where((h) =>
            s.status(h) == HouseStatus.onTrack ||
            s.status(h) == HouseStatus.allDone)
        .length;
    final behind =
        s.houses.where((h) => s.status(h) == HouseStatus.fallingBehind).length;
    final n = s.houses.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Eyebrow('${managesAny ? "Manager mode" : "Member"} / $n ${n == 1 ? "house" : "houses"}'),
        const SizedBox(height: 6),
        const PageTitle('Your houses.'),
        const SizedBox(height: 18),
        Block(
          color: sky,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow('The big picture'),
              const SizedBox(height: 6),
              Text('$n ${n == 1 ? "house" : "houses"}. One view.',
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text('$good on track  /  $behind falling behind',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final h in s.houses) ...[
          Block(
            color: _color(s.status(h)),
            onTap: () {
              s.setActive(h.id);
              goDuties();
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(h.name,
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w900)),
                    ),
                    Eyebrow('${_label(s.status(h))} ↗'),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                    '${h.memberIds.length} members · ${s.doneCount(h)}/${s.total(h)} duties${h.isManager(s.uid) ? " · you manage" : ""}'),
                const SizedBox(height: 10),
                ProgressBar(s.progress(h)),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (active != null && active.isManager(s.uid)) ...[
          Block(
            color: lilac,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Who needs a check-in?',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text('${active.name} · members with no completed duty yet'),
                const SizedBox(height: 10),
                if (s.flagged(active).isEmpty)
                  const Text('Nobody is behind. Nice house!',
                      style: TextStyle(fontWeight: FontWeight.w700))
                else
                  for (final f in s.flagged(active))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(f.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 16)),
                          Text(
                              '${f.done} of ${f.assigned} duties this week'),
                        ],
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        BigButton(
          label: 'Create or join another house',
          icon: Icons.add,
          onPressed: () => openWelcome(context),
        ),
        const SizedBox(height: 20),
        Block(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow('Appearance'),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final m in ThemeMode.values) ...[
                    Expanded(
                      child: Block(
                        color: theme.mode == m ? yellow : Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        onTap: () => theme.setMode(m),
                        child: Center(
                          child: Text(_modeLabel(m),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ),
                    ),
                    if (m != ThemeMode.values.last) const SizedBox(width: 8),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Block(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Eyebrow('Account'),
              const SizedBox(height: 4),
              Text(auth.user?.email ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              if (active != null && !active.isManager(s.uid)) ...[
                BigButton(
                  label: 'Leave ${active.name}',
                  color: Colors.white,
                  icon: Icons.logout,
                  onPressed: () async {
                    final ok = await confirmDialog(
                      context,
                      'Leave ${active.name}?',
                      body:
                          'Your unfinished duties will be shared fairly among the others. Completed duties stay in the history.',
                      yes: 'Leave',
                    );
                    if (ok) guard(messenger, s.leaveHouse(active));
                  },
                ),
                const SizedBox(height: 10),
              ] else if (active != null) ...[
                Text(
                    "You manage this house, so you can't leave it. Other members can leave from their Manage tab.",
                    style: TextStyle(fontSize: 12, color: mutedColor(context))),
                const SizedBox(height: 10),
              ],
              BigButton(
                label: 'Log out',
                color: Colors.white,
                icon: Icons.power_settings_new,
                onPressed: () async {
                  if (await confirmDialog(context, 'Log out?', yes: 'Log out') &&
                      context.mounted) {
                    context.read<AuthState>().signOut();
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
