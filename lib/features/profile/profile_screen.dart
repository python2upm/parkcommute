import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/parking_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.uid});
  final String uid;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: ListView(children: [
          ListTile(
              title: Text(FirebaseAuth.instance.currentUser?.email ?? '')),
          StreamBuilder<AppUser>(
            stream: ParkingService().user(uid),
            builder: (_, s) => ListTile(
                title: const Text('Vehicle plate'),
                subtitle: Text(
                    (s.data?.plate ?? '').isEmpty ? 'Not set' : s.data!.plate)),
          ),
          TextButton(
              onPressed: AuthService().signOut, child: const Text('Sign out')),
        ]),
      );
}
