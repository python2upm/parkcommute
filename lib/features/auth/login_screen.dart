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
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.all(24), children: [
            const SizedBox(height: 48),
            Text('ParkCommute', style: Theme.of(context).textTheme.displaySmall),
            const Text('Hold an MRT parking bay before you arrive.'),
            const SizedBox(height: 24),
            TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email')),
            TextField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password')),
            if (registering)
              TextField(
                  controller: plate,
                  decoration: const InputDecoration(
                      labelText: 'Vehicle plate (optional)',
                      helperText: 'For future LPR / Touch \'n Go gate sync')),
            const SizedBox(height: 24),
            FilledButton(
                onPressed: busy ? null : submit,
                child: Text(registering ? 'Create account' : 'Sign in')),
            TextButton(
                onPressed: () => setState(() => registering = !registering),
                child: Text(registering
                    ? 'I already have an account'
                    : 'Create a new account')),
          ]),
        ),
      );
}
