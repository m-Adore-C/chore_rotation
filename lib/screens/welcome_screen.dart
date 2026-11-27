import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:chore_rotation/repository/repository.dart';
import 'package:chore_rotation/state/auth_state.dart';
import 'package:chore_rotation/state/house_state.dart';
import 'package:chore_rotation/theme.dart';
import 'package:chore_rotation/utils.dart';

/// "Find your people." Join with a code or start your own house.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, this.canGoBack = false});
  final bool canGoBack;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _joinForm = GlobalKey<FormState>();
  final _createForm = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _name = TextEditingController();
  String _type = kHouseTypes.first;
  bool _joining = false;
  bool _creating = false;
  String? _joinError;
  String? _createError;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    if (!_joinForm.currentState!.validate()) return;
    final state = context.read<HouseState>();
    setState(() {
      _joining = true;
      _joinError = null;
    });
    try {
      await state.joinHouse(_code.text);
      if (mounted && widget.canGoBack) Navigator.of(context).pop();
      return;
    } on InvalidCodeException {
      _joinError =
          "That code isn't valid. Check all six characters or ask your manager to share it again.";
    } catch (_) {
      _joinError = 'Could not join. Check your connection and try again.';
    }
    if (mounted) setState(() => _joining = false);
  }

  Future<void> _create() async {
    if (!_createForm.currentState!.validate()) return;
    final state = context.read<HouseState>();
    setState(() {
      _creating = true;
      _createError = null;
    });
    try {
      await state.createHouse(_name.text.trim(), _type);
      if (mounted && widget.canGoBack) Navigator.of(context).pop();
      return;
    } catch (_) {
      _createError = 'Could not create the house. Check your connection and try again.';
    }
    if (mounted) setState(() => _creating = false);
  }

  /// Form errors on the light-blue card use the dark red in both themes.
  ThemeData _skyFormTheme(BuildContext context) {
    final t = Theme.of(context);
    return t.copyWith(
      inputDecorationTheme: t.inputDecorationTheme.copyWith(
        errorStyle:
            const TextStyle(color: errorInk, fontWeight: FontWeight.w700),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.canGoBack
          ? AppBar()
          : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const Eyebrow("Chore Rotation / Let's move in"),
            const SizedBox(height: 6),
            const PageTitle('Find your people.'),
            const SizedBox(height: 18),
            const Block(
              color: yellow,
              shadow: true,
              padding: EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow('Less "whose turn?"'),
                  SizedBox(height: 8),
                  Text('Good roomies.\nGreat team.',
                      style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          height: 1.05)),
                  SizedBox(height: 8),
                  Text('Split the chores. Share the glory.'),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // ── Join ──
            Block(
              child: Form(
                key: _joinForm,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Got an invite?',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    const Text('Join your house with its 6-character code.'),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _code,
                      textCapitalization: TextCapitalization.characters,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                        LengthLimitingTextInputFormatter(6),
                      ],
                      style: const TextStyle(
                          letterSpacing: 4, fontWeight: FontWeight.w800),
                      decoration: const InputDecoration(labelText: 'House code'),
                      validator: validateHouseCode,
                      onFieldSubmitted: (_) => _join(),
                    ),
                    if (_joinError != null) ...[
                      const SizedBox(height: 10),
                      Text(_joinError!,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontWeight: FontWeight.w700)),
                    ],
                    const SizedBox(height: 12),
                    BigButton(
                        label: 'Join the house',
                        icon: Icons.arrow_forward,
                        busy: _joining,
                        onPressed: _join),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            // ── Create ──
            Block(
              color: sky,
              child: Theme(
                data: _skyFormTheme(context),
                child: Form(
                key: _createForm,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Starting your own house?',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                          labelText: 'House name · e.g. Sunny Side'),
                      validator: (v) =>
                          validateRequired(v, label: 'House name', max: 30),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _type,
                      decoration: const InputDecoration(labelText: 'Type'),
                      items: kHouseTypes
                          .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                          .toList(),
                      onChanged: (v) => setState(() => _type = v ?? _type),
                    ),
                    const SizedBox(height: 6),
                    const Text("You'll be the manager."),
                    if (_createError != null) ...[
                      const SizedBox(height: 10),
                      Text(_createError!,
                          style: const TextStyle(
                              color: errorInk, fontWeight: FontWeight.w700)),
                    ],
                    const SizedBox(height: 12),
                    BigButton(
                        label: 'Create a house',
                        icon: Icons.add,
                        color: cream,
                        busy: _creating,
                        onPressed: _create),
                  ],
                ),
              ),
              ),
            ),
            if (!widget.canGoBack) ...[
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => context.read<AuthState>().signOut(),
                child: const Text('Log out'),
              ),
            ],
            const SizedBox(height: 6),
            const Center(
              child: Text('A little teamwork. A lot less housework.',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}
