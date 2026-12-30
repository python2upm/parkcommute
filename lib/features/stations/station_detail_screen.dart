import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/parking_service.dart';
import 'stations_list_screen.dart';

class StationDetailScreen extends StatefulWidget {
  const StationDetailScreen(
      {super.key, required this.uid, required this.stationId});
  final String uid, stationId;
  @override
  State<StationDetailScreen> createState() => _StationDetailScreenState();
}

class _StationDetailScreenState extends State<StationDetailScreen> {
  final service = ParkingService();
  late final station = service.station(widget.stationId);
  late final user = service.user(widget.uid);
  bool busy = false;

  Future<void> reserve() async {
    setState(() => busy = true);
    var message = 'Bay held for 10 minutes. See My Pass.';
    try {
      await service.reserve(widget.uid, widget.stationId);
    } catch (e) {
      message = '$e';
    }
    if (!mounted) return;
    setState(() => busy = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Station')),
        body: StreamBuilder<Station>(
          stream: station,
          builder: (_, s) => StreamBuilder<AppUser>(
            stream: user,
            builder: (_, u) {
              if (!s.hasData || !u.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final st = s.data!;
              final holding = u.data!.activeReservationId != null;
              return ListView(padding: const EdgeInsets.all(24), children: [
                Text(st.name,
                    style: Theme.of(context).textTheme.headlineMedium),
                Text('${st.line}, ${st.lotType} lot'),
                const SizedBox(height: 16),
                Text('${st.available} / ${st.total}',
                    style: Theme.of(context).textTheme.displayMedium),
                const Text('bays free'),
                Align(alignment: Alignment.centerLeft, child: statusBadge(st)),
                const ListTile(
                    leading: Icon(Icons.sensor_door),
                    title: Text('Entry gate: online (simulated)')),
                FilledButton(
                  onPressed:
                      busy || holding || st.available <= 0 ? null : reserve,
                  child: const Text('Reserve Spot (10-Min Hold)'),
                ),
                if (holding) const Text('You already have an active pass.'),
              ]);
            },
          ),
        ),
      );
}
