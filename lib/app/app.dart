import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../features/auth/login_screen.dart';
import 'home_shell.dart';
import 'theme.dart';

class ParkCommuteApp extends StatelessWidget {
  const ParkCommuteApp({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (_, snap) => MaterialApp(
          key: ValueKey(snap.data?.uid),
          title: 'ParkCommute',
          theme: appTheme(Brightness.light),
          darkTheme: appTheme(Brightness.dark),
          home: snap.connectionState == ConnectionState.waiting
              ? const Scaffold(body: Center(child: CircularProgressIndicator()))
              : snap.data == null
                  ? const LoginScreen()
                  : HomeShell(uid: snap.data!.uid),
        ),
      );
}
