import 'dart:async';
import 'package:flutter/material.dart';

class CountdownTimerWidget extends StatefulWidget {
  const CountdownTimerWidget(
      {super.key, required this.expiresAt, required this.onExpired});
  final DateTime expiresAt;
  final Future<void> Function() onExpired;
  @override
  State<CountdownTimerWidget> createState() => _CountdownState();
}

class _CountdownState extends State<CountdownTimerWidget> {
  late final Timer timer;
  bool expiring = false;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) async {
      setState(() {});
      if (expiring || DateTime.now().isBefore(widget.expiresAt)) return;
      expiring = true;
      try {
        await widget.onExpired();
      } catch (_) {
        expiring = false; // e.g. offline: retry on the next tick
      }
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var left = widget.expiresAt.difference(DateTime.now());
    if (left.isNegative) left = Duration.zero;
    final secs = (left.inSeconds % 60).toString().padLeft(2, '0');
    return Text('${left.inMinutes}:$secs',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.displayLarge);
  }
}
