import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/parking_service.dart';
import 'countdown_timer_widget.dart';

class ActivePassScreen extends StatefulWidget {
  const ActivePassScreen(
      {super.key, required this.uid, required this.onFindStation});
  final String uid;
  final VoidCallback onFindStation;
  @override
  State<ActivePassScreen> createState() => _ActivePassScreenState();
}

class _ActivePassScreenState extends State<ActivePassScreen> {
  final service = ParkingService();
  late final user = service.user(widget.uid);
  Stream<Reservation>? stream;
  String? id;

  bool busy = false;

  Future<void> act(String resId, String status) async {
    if (status == 'cancelled') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Cancel reservation?'),
          content: const Text('Your bay will be released to other drivers.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Keep it')),
            TextButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Cancel reservation')),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    setState(() => busy = true);
    try {
      await service.close(widget.uid, resId, status);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    }
    if (mounted) setState(() => busy = false);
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
              return Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.confirmation_number_outlined, size: 64),
                  const SizedBox(height: 12),
                  const Text('No active pass yet'),
                  const SizedBox(height: 16),
                  FilledButton.tonal(
                      onPressed: widget.onFindStation,
                      child: const Text('Find a station')),
                ]),
              );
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
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(children: [
                        Text(r.stationName,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall),
                        Chip(
                            avatar: const Icon(Icons.directions_car, size: 18),
                            label: Text(
                                r.plate.isEmpty ? 'No plate saved' : r.plate)),
                        CountdownTimerWidget(
                          key: ValueKey(r.id),
                          expiresAt: r.expiresAt,
                          onExpired: () =>
                              service.close(widget.uid, r.id, 'expired'),
                        ),
                        const Text('Check in before the timer ends'),
                      ]),
                    ),
                  ),
                  FilledButton(
                      onPressed: busy ? null : () => act(r.id, 'checked_in'),
                      child: const Text('Simulate Gate Check-In')),
                  TextButton(
                      onPressed: busy ? null : () => act(r.id, 'cancelled'),
                      child: const Text('Cancel Reservation')),
                ]);
              },
            );
          },
        ),
      );
}
