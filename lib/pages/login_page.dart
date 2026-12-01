import 'package:flutter/material.dart';
import 'package:myanime_1/services/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateUsername(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Username cannot be empty' : null;

  String? _validatePassword(String? value) =>
      (value == null || value.length < 6) ? 'Password must be at least 6 characters' : null;

  Future<void> _submit({required bool signUp}) async {
    if (!_formKey.currentState!.validate()) return;

    // Grab the messenger BEFORE the await: a successful login makes this page
    // disappear, and the snackbar should still show.
    final messenger = ScaffoldMessenger.of(context);
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    final auth = AuthService.instance;

    setState(() => _busy = true);
    final outcome = signUp
        ? await auth.signUp(username, password)
        : await auth.login(username, password);

    final message = switch (outcome) {
      AuthOutcome.success => signUp ? 'Account created' : null,
      AuthOutcome.usernameTaken => 'Username already exists',
      AuthOutcome.wrongCredentials => 'Wrong username or password',
    };
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }

    if (!mounted) return;
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'MyAnime',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _usernameController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Username',
                        border: OutlineInputBorder(),
                      ),
                      validator: _validateUsername,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        border: OutlineInputBorder(),
                      ),
                      validator: _validatePassword,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _busy ? null : () => _submit(signUp: false),
                      child: const Text('Log in'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _busy ? null : () => _submit(signUp: true),
                      child: const Text('Sign up'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
