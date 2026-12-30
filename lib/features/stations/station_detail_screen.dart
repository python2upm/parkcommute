import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/theme.dart';
import '../../models/models.dart';
import '../../services/parking_service.dart';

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
      HapticFeedback.mediumImpact();
    } catch (e) {
      message = '$e'.contains('permission-denied')
          ? 'Your account is not approved yet.'
          : '$e';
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
              final theme = Theme.of(context);
              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(children: [
                    Expanded(
                      child: ListView(children: [
                        Text(st.name, style: theme.textTheme.headlineMedium),
                        Text(st.line,
                            style: TextStyle(color: lineColor(st.line))),
                        const SizedBox(height: 32),
                        Center(
                          child: SizedBox.square(
                            dimension: 210,
                            child: Stack(fit: StackFit.expand, children: [
                              CircularProgressIndicator(
                                  value: st.total == 0
                                      ? 0
                                      : st.available / st.total,
                                  strokeWidth: 12,
                                  strokeCap: StrokeCap.round,
                                  backgroundColor: theme
                                      .colorScheme.surfaceContainerHighest),
                              Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('${st.available}',
                                        style: theme.textTheme.displayLarge),
                                    Text('of ${st.total} bays free'),
                                  ]),
                            ]),
                          ),
                        ),
                        const SizedBox(height: 32),
                        Card(
                          child: Column(children: [
                            ListTile(
                                leading: const Icon(Icons.local_parking),
                                title: const Text('Lot type'),
                                trailing: Text(st.lotType)),
                            const ListTile(
                                leading: Icon(Icons.sensor_door_outlined),
                                title: Text('Entry gate'),
                                trailing: Text('Online (simulated)')),
                          ]),
                        ),
                      ]),
                    ),
                    FilledButton(
                      onPressed: busy || holding || st.available <= 0
                          ? null
                          : reserve,
                      child: Text(busy
                          ? 'Reserving...'
                          : holding
                              ? 'You already have an active pass'
                              : st.available <= 0
                                  ? 'Lot is full'
                                  : 'Reserve Spot (10-Min Hold)'),
                    ),
                  ]),
                ),
              );
            },
          ),
        ),
      );
}
