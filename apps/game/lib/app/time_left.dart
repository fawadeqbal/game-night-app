import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';

/// Shows how long there is until something, kept up to date.
class TimeLeft extends ConsumerStatefulWidget {
  const TimeLeft(this.until, {required this.builder, super.key});

  final DateTime until;

  /// Never gets less than nothing.
  final Widget Function(BuildContext context, Duration left) builder;

  @override
  ConsumerState<TimeLeft> createState() => _TimeLeftState();
}

class _TimeLeftState extends ConsumerState<TimeLeft> {
  static const _every = Duration(seconds: 30);

  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_every, (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.until.difference(
      ref.watch(servicesProvider).clock.now(),
    );
    return widget.builder(context, left.isNegative ? Duration.zero : left);
  }
}
