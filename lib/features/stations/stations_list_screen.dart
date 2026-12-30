import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/parking_service.dart';
import '../../simulation/simulation_sheet.dart';
import 'station_detail_screen.dart';

Widget statusBadge(Station s) => Chip(
      label: Text(s.status),
      backgroundColor: s.available <= 0
          ? Colors.red.shade100
          : s.status == 'Filling Fast'
              ? Colors.amber.shade200
              : Colors.green.shade100,
      labelStyle: const TextStyle(color: Colors.black),
    );

class StationsListScreen extends StatefulWidget {
  const StationsListScreen({super.key, required this.uid});
  final String uid;
  @override
  State<StationsListScreen> createState() => _StationsListScreenState();
}

class _StationsListScreenState extends State<StationsListScreen> {
  final stream = ParkingService().stations();
  String query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Stations')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => showModalBottomSheet(
              context: context, builder: (_) => const SimulationSheet()),
          label: const Text('Simulate'),
          icon: const Icon(Icons.sensors),
        ),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SearchBar(
                hintText: 'Search station or line',
                onChanged: (v) => setState(() => query = v.toLowerCase())),
          ),
          Expanded(
            child: StreamBuilder<List<Station>>(
              stream: stream,
              builder: (_, snap) {
                if (snap.hasError) return Center(child: Text('${snap.error}'));
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final list = snap.data!
                    .where((s) =>
                        '${s.name} ${s.line}'.toLowerCase().contains(query))
                    .toList();
                if (list.isEmpty) {
                  return const Center(
                      child: Text('No stations. Try Simulate to add samples.'));
                }
                return ListView(children: [
                  for (final s in list)
                    ListTile(
                      // MRT line colour
                      leading: Container(
                          width: 6,
                          color: s.line.startsWith('Kajang')
                              ? const Color(0xFF007A3D)
                              : const Color(0xFFFFC20E)),
                      title: Text(s.name),
                      subtitle: Text(
                          '${s.line}\n${s.available} / ${s.total} bays free'),
                      isThreeLine: true,
                      trailing: statusBadge(s),
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => StationDetailScreen(
                                  uid: widget.uid, stationId: s.id))),
                    ),
                ]);
              },
            ),
          ),
        ]),
      );
}
