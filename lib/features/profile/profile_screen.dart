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
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
          const SizedBox(height: 16),
          Card(child: ListTile(
              leading: const Icon(Icons.mail_outline),
              title: Text(FirebaseAuth.instance.currentUser?.email ?? ''))),
          StreamBuilder<AppUser>(
            stream: ParkingService().user(uid),
            builder: (_, s) => Card(child: ListTile(
                leading: const Icon(Icons.directions_car_outlined),
                title: const Text('Vehicle plate'),
                subtitle: Text(
                    (s.data?.plate ?? '').isEmpty ? 'Not set' : s.data!.plate))),
          ),
          TextButton(
              onPressed: AuthService().signOut, child: const Text('Sign out')),
        ]),
      );
}
