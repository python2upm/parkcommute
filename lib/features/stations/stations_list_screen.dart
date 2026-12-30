import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../app/theme.dart';
import '../../models/models.dart';
import '../../services/parking_service.dart';
import '../../simulation/simulation_sheet.dart';
import 'station_detail_screen.dart';

// Colour plus icon plus words, so status never relies on colour alone.
(Color, IconData) _look(Station s) => s.available <= 0
    ? (Colors.red.shade400, Icons.block)
    : s.status == 'Filling Fast'
        ? (Colors.amber.shade700, Icons.warning_amber_rounded)
        : (Colors.green.shade500, Icons.check_circle);

// Big free count with a small "/total".
Widget _count(Station s, TextStyle? big) => Text.rich(TextSpan(
    text: '${s.available}',
    style: big?.copyWith(fontWeight: FontWeight.w700),
    children: [
      TextSpan(text: '/${s.total}', style: const TextStyle(fontSize: 16)),
    ]));

// Fill shows free bays, in the MRT line colour.
Widget _bar(Station s) => LinearProgressIndicator(
    value: s.total == 0 ? 0 : s.available / s.total,
    color: lineColor(s.line),
    minHeight: 8,
    borderRadius: BorderRadius.circular(8));

Widget _line(Station s) => Row(children: [
      CircleAvatar(radius: 6, backgroundColor: lineColor(s.line)),
      const SizedBox(width: 8),
      Text(s.line),
    ]);

// Approximate coordinates by station ID. Verify before real use.
const _coords = {
  'upm': (3.0000, 101.7080),
  'kajang': (2.9829, 101.7905),
  'sungai-jernih': (3.0009, 101.7839),
  'kwasa': (3.1763, 101.5720),
  'putrajaya': (2.9312, 101.6715),
};

double _metres(Position p, Station s) {
  final c = _coords[s.id];
  return c == null
      ? double.infinity
      : Geolocator.distanceBetween(p.latitude, p.longitude, c.$1, c.$2);
}

class StationsListScreen extends StatefulWidget {
  const StationsListScreen({super.key, required this.uid});
  final String uid;
  @override
  State<StationsListScreen> createState() => _StationsListScreenState();
}

class _StationsListScreenState extends State<StationsListScreen> {
  final stream = ParkingService().stations();
  String query = '', filter = 'All';
  Position? position;

  @override
  void initState() {
    super.initState();
    locate();
  }

  // DEMO: fixed location near UPM station. Swap for real GPS later.
  void locate() {
    setState(() => position = Position(
        latitude: 3.0020,
        longitude: 101.7080,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0));
  }

  /// Both top cards share this layout so their rows line up.
  Widget pick(String label, Station? s, String note,
      {required String button, required VoidCallback? onTap}) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
                color: s == null
                    ? theme.colorScheme.outlineVariant
                    : lineColor(s.line),
                width: 2)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(label, style: theme.textTheme.labelMedium),
                const SizedBox(height: 6),
                Text(s?.name ?? 'Not available',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium),
                const Spacer(),
                if (s != null) ...[
                  _count(s, theme.textTheme.headlineLarge),
                  const SizedBox(height: 6),
                  _bar(s),
                ],
                const SizedBox(height: 8),
                Text(note, style: theme.textTheme.bodySmall),
                const SizedBox(height: 10),
                FilledButton(onPressed: onTap, child: Text(button)),
              ]),
        ),
      ),
    );
  }

  void open(Station s) => Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) =>
              StationDetailScreen(uid: widget.uid, stationId: s.id)));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('ParkCommute'), actions: [
        // Demo tool, kept out of the driver's way.
        IconButton(
            tooltip: 'Demo simulation',
            icon: const Icon(Icons.sensors),
            onPressed: () => showModalBottomSheet(
                context: context, builder: (_) => const SimulationSheet())),
      ]),
      body: StreamBuilder<List<Station>>(
        stream: stream,
        builder: (_, snap) {
          if (snap.hasError) {
            return const Center(
                child: Text('Could not load stations. Check your access.'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!
              .where((s) =>
                  (filter == 'All' || s.line.startsWith(filter)) &&
                  '${s.name} ${s.line}'.toLowerCase().contains(query))
              .toList()
            ..sort((a, b) => b.available.compareTo(a.available));
          final best =
              list.isNotEmpty && list.first.available > 0 ? list.first : null;

          Station? near;
          final here = position;
          if (here != null) {
            for (final s in list) {
              if (s.available > 0 &&
                  _metres(here, s).isFinite &&
                  (near == null || _metres(here, s) < _metres(here, near))) {
                near = s;
              }
            }
          }

          return ListView(padding: const EdgeInsets.all(16), children: [
            IntrinsicHeight(
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    pick(
                        'NEAREST (DEMO)',
                        near,
                        near != null
                            ? '${(_metres(here!, near) / 1000).toStringAsFixed(1)} km straight line'
                            : 'No free lot found',
                        button: 'View',
                        onTap: near == null ? null : () => open(near!)),
                    const SizedBox(width: 12),
                    pick('MOST FREE', best,
                        best == null ? 'All lots are full' : best.line,
                        button: 'View',
                        onTap: best == null ? null : () => open(best)),
                  ]),
            ),
            const SizedBox(height: 4),
            Wrap(spacing: 8, children: [
              for (final f in ['All', 'Kajang', 'Putrajaya'])
                ChoiceChip(
                    label: Text(f),
                    avatar: f == 'All'
                        ? null
                        : CircleAvatar(backgroundColor: lineColor(f)),
                    showCheckmark: false,
                    padding: const EdgeInsets.all(12),
                    selected: filter == f,
                    onSelected: (_) => setState(() => filter = f)),
            ]),
            const SizedBox(height: 12),
            TextField(
                onChanged: (v) => setState(() => query = v.toLowerCase()),
                decoration: const InputDecoration(
                    hintText: 'Search station',
                    prefixIcon: Icon(Icons.search))),
            const SizedBox(height: 12),
            if (list.isEmpty) const Center(child: Text('No matching stations.')),
            for (final s in list)
              Card(
                child: InkWell(
                  onTap: () => open(s),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(s.name,
                                        style: theme.textTheme.titleLarge),
                                    _line(s),
                                  ]),
                            ),
                            _count(s, theme.textTheme.headlineLarge),
                          ]),
                          const SizedBox(height: 10),
                          _bar(s),
                          const SizedBox(height: 8),
                          Row(children: [
                            Icon(_look(s).$2, color: _look(s).$1, size: 20),
                            const SizedBox(width: 6),
                            Text(s.status,
                                style: theme.textTheme.titleSmall
                                    ?.copyWith(color: _look(s).$1)),
                          ]),
                        ]),
                  ),
                ),
              ),
          ]);
        },
      ),
    );
  }
}
