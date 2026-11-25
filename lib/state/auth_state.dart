import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthState extends ChangeNotifier {
  final _auth = FirebaseAuth.instance;
  User? user;
  bool ready = false;
  bool busy = false;
  String? error;
  late final StreamSubscription<User?> _sub;

  AuthState() {
    _sub = _auth.authStateChanges().listen(
      (u) {
        user = u;
        ready = true;
        notifyListeners();
      },
      onError: (Object e) {
        ready = true;
        error = 'Authentication service unavailable.';
        notifyListeners();
      },
    );
  }

  Future<bool> signIn(String email, String password) => _run(() =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password));

  Future<bool> signUp(String email, String password) => _run(() =>
      _auth.createUserWithEmailAndPassword(email: email.trim(), password: password));

  Future<void> signOut() => _auth.signOut();

  void clearError() {
    error = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() fn) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await fn();
      busy = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      error = _message(e.code);
    } catch (_) {
      error = 'Something went wrong. Please try again.';
    }
    busy = false;
    notifyListeners();
    return false;
  }

  String _message(String code) {
    switch (code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'network-request-failed':
        return 'No internet connection. Check your network and retry.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment.';
      default:
        return 'Authentication failed ($code).';
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
