import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:chore_rotation/models/models.dart';
import 'package:chore_rotation/screens/house_switcher.dart';
import 'package:chore_rotation/state/house_state.dart';
import 'package:chore_rotation/theme.dart';
import 'package:chore_rotation/utils.dart';

class DutiesTab extends StatefulWidget {
  const DutiesTab({super.key});
  @override
  State<DutiesTab> createState() => _DutiesTabState();
}

class _DutiesTabState extends State<DutiesTab> {
  bool _mine = false; // small local UI state only

  @override
  Widget build(BuildContext context) {
    final s = context.watch<HouseState>();
    final h = s.active;
    if (h == null) return const Loading();
    final messenger = ScaffoldMessenger.of(context);
    final isManager = h.isManager(s.uid);
    final all = s.dutiesOf(h.id);
    final mineCount = all.where((d) => d.assigneeId == s.uid).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        HouseEyebrow(extra: 'Week ${isoWeek(DateTime.now())}'),
        const PageTitle('The duty shuffle.'),
        const SizedBox(height: 18),
        Block(
          color: ink,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          child: Center(
            child: Text(weekRangeLabel().toUpperCase(),
                style: const TextStyle(
                    color: cream, fontWeight: FontWeight.w800, fontSize: 14)),
          ),
        ),
        const SizedBox(height: 12),
        Block(
          color: lilac,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('New week. Fresh shuffle.',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              const Text(
                  'Workload is balanced by duty points, not luck. New members are included in the next shuffle.'),
              if (isManager) ...[
                const SizedBox(height: 12),
                BigButton(
                  label: 'Shuffle the week',
                  icon: Icons.shuffle,
                  color: cream,
                  onPressed: all.isEmpty
                      ? null
                      : () async {
                          final ok = await confirmDialog(
                            context,
                            'Start a new week?',
                            body:
                                'Progress resets and duties are reassigned fairly across everyone.',
                            yes: 'Shuffle',
                          );
                          if (!ok) return;
                          guard(messenger, s.rotateWeek(h));
                          messenger
                            ..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(
                                content: Text('New loads → ${s.describeLoads(h)}')));
                        },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Block(
                color: _mine ? Colors.white : yellow,
                padding: const EdgeInsets.symmetric(vertical: 12),
                onTap: () => setState(() => _mine = false),
                child: const Center(
                    child: Text('Everyone',
                        style: TextStyle(fontWeight: FontWeight.w800))),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Block(
                color: _mine ? yellow : Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                onTap: () => setState(() => _mine = true),
                child: Center(
                    child: Text('Mine · $mineCount',
                        style: const TextStyle(fontWeight: FontWeight.w800))),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (all.isEmpty)
          EmptyNote(
              Icons.event_available_outlined,
              isManager
                  ? 'No duties yet.\nAdd your first recurring duty below.'
                  : 'No duties yet.\nYour manager will add them soon.')
        else if (_mine && mineCount == 0)
          const EmptyNote(Icons.celebration_outlined,
              'Nothing assigned to you this week.')
        else
          for (var i = 0; i < all.length; i++)
            if (!_mine || all[i].assigneeId == s.uid)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Block(
                  color: cardColors[i % cardColors.length],
                  onTap: () => _openDuty(context, h, all[i]),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(all[i].name,
                                style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                    decoration: all[i].done
                                        ? TextDecoration.lineThrough
                                        : null)),
                          ),
                          if (all[i].done)
                            const Icon(Icons.check_circle, size: 22),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_assigneeLabel(s, h, all[i])} · ${all[i].repeat} · ${all[i].points} pts${all[i].done ? " • Done" : ""}',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
        if (isManager)
          Block(
            onTap: () => showDutyDialog(context, h),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('+ Add a recurring duty',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                SizedBox(height: 4),
                Text('Duty name → Repeat → Points'),
                SizedBox(height: 2),
                Text('Manager sets it once. The house takes turns.',
                    style: TextStyle(fontSize: 13)),
              ],
            ),
          ),
        const SizedBox(height: 14),
        Text(
          'Next shuffle: when your manager starts a new week • ${h.memberIds.length} members included',
          style: TextStyle(fontSize: 12, color: mutedColor(context)),
        ),
      ],
    );
  }

  String _assigneeLabel(HouseState s, House h, Duty d) {
    if (d.assigneeId == null) return 'Unassigned';
    final name = h.nameOf(d.assigneeId);
    return d.assigneeId == s.uid ? '$name (you)' : name;
  }

  void _openDuty(BuildContext context, House h, Duty d) {
    final s = context.read<HouseState>();
    final m = ScaffoldMessenger.of(context);
    final isManager = h.isManager(s.uid);
    final isMine = d.assigneeId == s.uid;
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
              Eyebrow('${h.name} / Duty details'),
              const SizedBox(height: 6),
              Text(d.name,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text(
                  '${_assigneeLabel(s, h, d)} · ${d.repeat} · ${d.points} pts\n${d.done ? "Completed this week." : "Not done yet."}'),
              const SizedBox(height: 16),
              if (isMine) ...[
                BigButton(
                  label: d.done ? 'Undo done' : 'Mark done',
                  icon: d.done ? Icons.undo : Icons.check,
                  color: d.done ? Colors.white : coral,
                  onPressed: () {
                    Navigator.pop(ctx);
                    guard(m, s.toggleDone(h, d));
                  },
                ),
                const SizedBox(height: 10),
              ],
              if (isManager) ...[
                BigButton(
                  label: 'Edit duty',
                  icon: Icons.edit_outlined,
                  color: Colors.white,
                  onPressed: () {
                    Navigator.pop(ctx);
                    showDutyDialog(context, h, existing: d);
                  },
                ),
                const SizedBox(height: 10),
                BigButton(
                  label: 'Delete duty',
                  icon: Icons.delete_outline,
                  color: Colors.white,
                  onPressed: () async {
                    Navigator.pop(ctx);
                    final ok = await confirmDialog(context, 'Delete "${d.name}"?',
                        yes: 'Delete');
                    if (ok) guard(m, s.deleteDuty(h, d));
                  },
                ),
              ],
              if (!isMine && !isManager)
                Text('Only ${_assigneeLabel(s, h, d)} can mark this one done.',
                    style: TextStyle(color: mutedColor(context))),
            ],
          ),
        ),
      ),
    );
  }
}

/// Add or edit a duty. Validated before saving.
void showDutyDialog(BuildContext context, House h, {Duty? existing}) {
  final s = context.read<HouseState>();
  final m = ScaffoldMessenger.of(context);
  final form = GlobalKey<FormState>();
  final name = TextEditingController(text: existing?.name);
  final pts = TextEditingController(text: existing?.points.toString() ?? '10');
  var repeat =
      kRepeats.contains(existing?.repeat) ? existing!.repeat : 'Weekly';

  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        backgroundColor: Theme.of(ctx).scaffoldBackgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: lineColor(ctx), width: 2),
        ),
        title: Text(existing == null ? 'New recurring duty' : 'Edit duty',
            style: const TextStyle(fontWeight: FontWeight.w900)),
        content: SingleChildScrollView(
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: name,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Duty name'),
                  validator: (v) =>
                      validateRequired(v, label: 'Duty name', max: 40),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: repeat,
                  decoration: const InputDecoration(labelText: 'Repeats'),
                  items: kRepeats
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (v) => setD(() => repeat = v ?? repeat),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: pts,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Points per completion'),
                  validator: validatePoints,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (!form.currentState!.validate()) return;
              final n = name.text.trim();
              final p = int.parse(pts.text.trim());
              guard(
                  m,
                  existing == null
                      ? s.addDuty(h, n, p, repeat)
                      : s.editDuty(h, existing, n, p, repeat));
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}
