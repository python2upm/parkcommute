import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/parking_service.dart';

/// Demo only: stands in for gate sensors.
class SimulationSheet extends StatelessWidget {
  const SimulationSheet({super.key});

  /// delta: -1 car enters, 1 car exits. Result stays within 0..total.
  Future<void> _move(String id, int delta) {
    final db = FirebaseFirestore.instance;
    final ref = db.doc('stations/$id');
    return db.runTransaction((tx) async {
      final s = Station.fromDoc(await tx.get(ref));
      tx.update(ref, {
        'availableSlots': (s.available + delta).clamp(0, s.total),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Creates sample stations (made-up capacities). Skips existing ones.
  Future<void> _seed() async {
    const data = [
      ['upm', 'UPM', 'Putrajaya Line', 'park-and-ride', 25],
      ['kajang', 'Kajang', 'Kajang Line', 'park-and-ride', 40],
      ['sungai-jernih', 'Sungai Jernih', 'Kajang Line', 'open-air', 20],
      ['kwasa', 'Kwasa Damansara', 'Putrajaya Line', 'park-and-ride', 30],
      ['putrajaya', 'Putrajaya Sentral', 'Putrajaya Line', 'open-air', 1],
    ];
    for (final s in data) {
      final ref = FirebaseFirestore.instance.doc('stations/${s[0]}');
      if ((await ref.get()).exists) continue;
      await ref.set({
        'name': s[1], 'line': s[2], 'lotType': s[3],
        'totalSlots': s[4], 'availableSlots': s[4],
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: StreamBuilder<List<Station>>(
          stream: ParkingService().stations(),
          builder: (_, snap) => ListView(shrinkWrap: true, children: [
            ListTile(
                title: const Text('Demo simulation'),
                trailing: TextButton(
                    onPressed: _seed, child: const Text('Add sample stations'))),
            for (final s in snap.data ?? <Station>[])
              ListTile(
                title: Text(s.name),
                subtitle: Text('${s.available} / ${s.total} free'),
                trailing: Wrap(children: [
                  TextButton(
                      onPressed: () => _move(s.id, -1),
                      child: const Text('Car in')),
                  TextButton(
                      onPressed: () => _move(s.id, 1),
                      child: const Text('Car out')),
                ]),
              ),
          ]),
        ),
      );
}
