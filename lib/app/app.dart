import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../features/auth/login_screen.dart';
import 'home_shell.dart';

class ParkCommuteApp extends StatelessWidget {
  const ParkCommuteApp({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (_, snap) => MaterialApp(
          // A new key on sign-in/out clears any pushed screens.
          key: ValueKey(snap.data?.uid),
          title: 'ParkCommute',
          theme: ThemeData(colorSchemeSeed: const Color(0xFF00594C)),
          home: snap.connectionState == ConnectionState.waiting
              ? const Scaffold(body: Center(child: CircularProgressIndicator()))
              : snap.data == null
                  ? const LoginScreen()
                  : HomeShell(uid: snap.data!.uid),
        ),
      );
}
