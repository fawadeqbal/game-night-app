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
  final Widget Function(BuildContext context, ValueListenable<TurnClock?> clock)
  builder;

  @override
  ConsumerState<PlayClock> createState() => _PlayClockState();
}

class _PlayClockState extends ConsumerState<PlayClock> {
  static const _tick = Duration(milliseconds: 200);
  static const _hurryFrom = 3;

  late final _clock = ValueNotifier<TurnClock?>(_now());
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

  /// Without a limit there is nothing to wake the phone up for.
  void _sync() {
    if (_now() == null) {
      _ticking?.cancel();
      _ticking = null;
    } else {
      _ticking ??= Timer.periodic(_tick, (_) => _onTick());
    }
    // Everything that listens is being built now.
    unawaited(Future.microtask(() => mounted ? _onTick() : null));
  }

  void _onTick() {
    final before = _clock.value;
    final now = _clock.value = _now();
    final isNewSecond = before?.seconds != now?.seconds;
    if (now == null || !isNewSecond || !widget.isMine) return;
    if (now.seconds > _hurryFrom || now.seconds < 1) return;
    if (widget.view.isLocked) return;
    ref.read(cueProvider)(now.seconds == _hurryFrom ? Cue.hurry : Cue.tick);
  }

  TurnClock? _now() {
    final room = widget.view.room;
    final limit = room.rules.timer;
    final deadline = room.turnDeadline;
    if (!widget.view.hasStarted || deadline == null || limit == 0) return null;
    final whole = Duration(seconds: limit);
    var left = deadline.difference(ref.read(servicesProvider).clock.now());
    if (widget.view.isShowing || left > whole) left = whole;
    if (left.isNegative) left = Duration.zero;
    return TurnClock(
      seconds: (left.inMilliseconds / 1000).ceil(),
      share: left.inMilliseconds / whole.inMilliseconds,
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
