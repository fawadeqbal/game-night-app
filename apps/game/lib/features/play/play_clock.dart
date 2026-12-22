import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/play/play_view.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// Keeps what is left of a turn, on the server's clock. While a move crosses
/// the board the next turn's time stands still at full. The phone of the
/// player on turn buzzes in the last seconds.
class PlayClock extends ConsumerStatefulWidget {
  const PlayClock({
    required this.view,
    required this.isMine,
    required this.builder,
    super.key,
  });

  final PlayView view;
  final bool isMine;
  final Widget Function(BuildContext context, ValueListenable<Countdown?> clock)
  builder;

  @override
  ConsumerState<PlayClock> createState() => _PlayClockState();
}

class _PlayClockState extends ConsumerState<PlayClock> {
  static const _second = Duration(seconds: 1);
  static const _hurryFrom = 3;

  late final _clock = ValueNotifier<Countdown?>(_now());
  Timer? _ticking;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(PlayClock old) {
    super.didUpdateWidget(old);
    _sync();
  }

  /// Everything that listens is being built now.
  void _sync() => unawaited(Future.microtask(() => mounted ? _onTick() : null));

  /// Once a second, when the number changes. What is drawn in between runs
  /// by itself. Without a limit there is nothing to wake the phone up for.
  void _waitForNext(Countdown? now) {
    _ticking?.cancel();
    _ticking = null;
    if (now == null || now.left == Duration.zero) return;
    final part = now.left.inMicroseconds % _second.inMicroseconds;
    _ticking = Timer(
      part == 0 || !now.isRunning ? _second : Duration(microseconds: part),
      _onTick,
    );
  }

  void _onTick() {
    final before = _clock.value;
    final now = _clock.value = _now();
    _waitForNext(now);
    final isNewSecond = before?.seconds != now?.seconds;
    if (now == null || !isNewSecond || !widget.isMine) return;
    if (now.seconds > _hurryFrom || now.seconds < 1) return;
    if (widget.view.isLocked) return;
    ref.read(cueProvider)(now.seconds == _hurryFrom ? Cue.hurry : Cue.tick);
  }

  Countdown? _now() {
    final room = widget.view.room;
    final limit = room.rules.timer;
    final deadline = room.turnDeadline;
    if (!widget.view.hasStarted || deadline == null || limit == 0) return null;
    final whole = Duration(seconds: limit);
    final left = deadline.difference(ref.read(servicesProvider).clock.now());
    if (widget.view.isShowing || left > whole) {
      return Countdown(left: whole, whole: whole, isRunning: false);
    }
    return Countdown(
      left: left.isNegative ? Duration.zero : left,
      whole: whole,
    );
  }

  @override
  void dispose() {
    _ticking?.cancel();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _clock);
}
