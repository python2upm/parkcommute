import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/parking_service.dart';
import 'countdown_timer_widget.dart';

class ActivePassScreen extends StatefulWidget {
  const ActivePassScreen({super.key, required this.uid});
  final String uid;
  @override
  State<ActivePassScreen> createState() => _ActivePassScreenState();
}

class _ActivePassScreenState extends State<ActivePassScreen> {
  final service = ParkingService();
  late final user = service.user(widget.uid);
  Stream<Reservation>? stream;
  String? id;

  Future<void> act(String resId, String status) async {
    try {
      await service.close(widget.uid, resId, status);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('My Pass')),
        body: StreamBuilder<AppUser>(
          stream: user,
          builder: (_, u) {
            final next = u.data?.activeReservationId;
            if (next != id) {
              id = next;
              stream = next == null ? null : service.reservation(next);
            }
            if (id == null) {
              return const Center(
                  child: Text('No active pass. Reserve a bay in Stations.'));
            }
            return StreamBuilder<Reservation>(
              key: ValueKey(id),
              stream: stream,
              builder: (_, snap) {
                final r = snap.data;
                if (r == null || r.status != 'active') {
                  return const Center(child: CircularProgressIndicator());
                }
                return ListView(padding: const EdgeInsets.all(24), children: [
                  Text(r.stationName,
                      style: Theme.of(context).textTheme.headlineMedium),
                  Text(r.plate.isEmpty ? 'No plate saved' : r.plate),
                  CountdownTimerWidget(
                    key: ValueKey(r.id),
                    expiresAt: r.expiresAt,
                    onExpired: () =>
                        service.close(widget.uid, r.id, 'expired'),
                  ),
                  FilledButton(
                      onPressed: () => act(r.id, 'checked_in'),
                      child: const Text('Simulate Gate Check-In')),
                  TextButton(
                      onPressed: () => act(r.id, 'cancelled'),
                      child: const Text('Cancel Reservation')),
                ]);
              },
            );
          },
        ),
      );
}
