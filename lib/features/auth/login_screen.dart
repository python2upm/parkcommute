import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final plate = TextEditingController();
  bool registering = false, busy = false;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    plate.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    setState(() => busy = true);
    try {
      registering
          ? await AuthService()
              .register(email.text.trim(), password.text, plate.text.trim())
          : await AuthService().signIn(email.text.trim(), password.text);
    } on FirebaseException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message ?? e.code)));
      }
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const gap = SizedBox(height: 12);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(24),
                children: [
                  Icon(Icons.local_parking_rounded,
                      size: 72, color: theme.colorScheme.primary),
                  Text('ParkCommute',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineLarge),
                  const Text('Hold an MRT parking bay before you arrive.',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 32),
                  TextField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.mail_outline))),
                  gap,
                  TextField(
                      controller: password,
                      obscureText: true,
                      decoration: const InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(Icons.lock_outline))),
                  if (registering) ...[
                    gap,
                    TextField(
                        controller: plate,
                        decoration: const InputDecoration(
                            labelText: 'Vehicle plate (optional)',
                            helperText: "For future LPR / Touch 'n Go gate sync",
                            prefixIcon: Icon(Icons.directions_car_outlined))),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                      onPressed: busy ? null : submit,
                      child: Text(registering ? 'Create account' : 'Sign in')),
                  TextButton(
                      onPressed: () =>
                          setState(() => registering = !registering),
                      child: Text(registering
                          ? 'I already have an account'
                          : 'Create a new account')),
                ]),
          ),
        ),
      ),
    );
  }
}
