import 'package:flutter/material.dart';

import 'package:chore_rotation/screens/duties_tab.dart';
import 'package:chore_rotation/screens/home_tab.dart';
import 'package:chore_rotation/screens/manage_tab.dart';
import 'package:chore_rotation/screens/ranks_tab.dart';
import 'package:chore_rotation/theme.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0; // small local UI state only

  void _goDuties() => setState(() => _tab = 1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _tab,
          children: [
            HomeTab(goDuties: _goDuties),
            const DutiesTab(),
            const RanksTab(),
            ManageTab(goDuties: _goDuties),
          ],
        ),
      ),
      bottomNavigationBar:
          BottomBar(index: _tab, onTap: (i) => setState(() => _tab = i)),
    );
  }
}
