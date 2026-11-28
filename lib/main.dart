import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:chore_rotation/firebase_options.dart';
import 'package:chore_rotation/screens/login_screen.dart';
import 'package:chore_rotation/screens/shell.dart';
import 'package:chore_rotation/screens/welcome_screen.dart';
import 'package:chore_rotation/state/auth_state.dart';
import 'package:chore_rotation/state/house_state.dart';
import 'package:chore_rotation/state/theme_state.dart';
import 'package:chore_rotation/theme.dart';
import 'package:chore_rotation/utils.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthState()),
      ChangeNotifierProvider(create: (_) => ThemeState()..load()),
    ],
    child: const ChoreApp(),
  ));
}

class ChoreApp extends StatelessWidget {
  const ChoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ThemeState>().mode;
    return MaterialApp(
      title: 'Chore Rotation',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: mode,
      builder: (context, child) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
            statusBarBrightness: dark ? Brightness.dark : Brightness.light,
            systemNavigationBarColor: dark ? darkBg : cream,
            systemNavigationBarIconBrightness:
                dark ? Brightness.light : Brightness.dark,
          ),
          child: child!,
        );
      },
      home: const AuthGate(),
    );
  }
}

/// Signed out -> login. Signed in -> HouseState is created for that user.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    if (!auth.ready) return const Scaffold(body: Loading());
    final user = auth.user;
    if (user == null) return const LoginScreen();
    // A fresh HouseState per user; the old one is disposed on logout.
    return ChangeNotifierProvider(
      key: ValueKey(user.uid),
      create: (_) => HouseState(
        uid: user.uid,
        displayName: displayNameFrom(user.email),
      ),
      child: const HouseGate(),
    );
  }
}

/// Loading / error+Retry / no houses yet / the app.
class HouseGate extends StatelessWidget {
  const HouseGate({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<HouseState>();
    if (s.error != null) {
      return Scaffold(
        body: SafeArea(child: ErrorRetry(message: s.error!, onRetry: s.retry)),
      );
    }
    if (s.loading) return const Scaffold(body: Loading());
    if (s.houses.isEmpty) return const WelcomeScreen();
    return const Shell();
  }
}
