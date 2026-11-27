import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:chore_rotation/state/auth_state.dart';
import 'package:chore_rotation/theme.dart';
import 'package:chore_rotation/utils.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _signUp = false;
  bool _hide = true;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final auth = context.read<AuthState>();
    if (_signUp) {
      await auth.signUp(_email.text, _pass.text);
    } else {
      await auth.signIn(_email.text, _pass.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Eyebrow('Chore Rotation / ${_signUp ? "New here" : "Welcome back"}'),
                  const SizedBox(height: 6),
                  PageTitle(_signUp ? 'Join the rota.' : 'Good to see you.'),
                  const SizedBox(height: 20),
                  const Block(
                    color: yellow,
                    shadow: true,
                    padding: EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Eyebrow('Less "whose turn?"'),
                        SizedBox(height: 8),
                        Text('Fair chores.\nEvery week.',
                            style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                height: 1.05)),
                        SizedBox(height: 6),
                        Text('Split the chores. Share the glory.'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: validateEmail,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _pass,
                    obscureText: _hide,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      suffixIcon: IconButton(
                        tooltip: _hide ? 'Show password' : 'Hide password',
                        icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _hide = !_hide),
                      ),
                    ),
                    validator: validatePassword,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  if (auth.error != null) ...[
                    const SizedBox(height: 14),
                    Text(auth.error!,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontWeight: FontWeight.w700)),
                  ],
                  const SizedBox(height: 20),
                  BigButton(
                    label: _signUp ? 'Create account' : 'Log in',
                    icon: Icons.arrow_forward,
                    busy: auth.busy,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: () {
                      auth.clearError();
                      setState(() => _signUp = !_signUp);
                    },
                    child: Text(_signUp
                        ? 'Already have an account? Log in'
                        : 'New here? Create an account'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
