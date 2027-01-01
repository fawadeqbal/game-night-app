import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Runs a film for every move the table shows, and tells [builder] when it
/// passes one of its marks.
class MoveFilm extends StatefulWidget {
  const MoveFilm({
    required this.table,
    required this.timesOf,
    required this.builder,
    this.onMark,
    super.key,
  });

  final PlayTable table;

  /// How long a move is shown for, and the moments in it that matter.
  final ({Duration total, List<Duration> marks}) Function(RoomEvent move)
  timesOf;

  /// It passed mark number [passed] of [move].
  final void Function(RoomEvent move, int passed)? onMark;

  /// [move] is null while nothing is shown, and [passed] is how many marks the
  /// film is past.
  final Widget Function(
    BuildContext context,
    RoomEvent? move,
    Animation<double> time,
    int passed,
  )
  builder;

  @override
  State<MoveFilm> createState() => _MoveFilmState();
}

class _MoveFilmState extends State<MoveFilm>
    with SingleTickerProviderStateMixin {
  // It is the time to see what was played, so it is as long with reduced
  // motion. Then it jumps from one mark to the next.
  late final _time = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  )..addListener(_onTime);

  RoomEvent? _move;
  List<double> _marks = const [];
  int _passed = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_move == null) _follow();
  }

  @override
  void didUpdateWidget(MoveFilm old) {
    super.didUpdateWidget(old);
    _follow();
  }

  void _follow() {
    final view = widget.table.view;
    if (!view.isShowing) {
      _move = null;
      return;
    }
    final move = view.last!;
    if (move.id == _move?.id) return;
    _move = move;
    _passed = 0;
    final (:total, :marks) = widget.timesOf(move);
    _marks = [
      for (final mark in marks) mark.inMicroseconds / total.inMicroseconds,
    ];
    _time.duration = Motion.of(context).paced(total);
    unawaited(_time.forward(from: 0));
  }

  void _onTime() {
    final passed = _marks.where((mark) => _time.value >= mark).length;
    if (passed == _passed) return;
    setState(() => _passed = passed);
    if (_move case final move? when passed > 0) {
      widget.onMark?.call(move, passed);
    }
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    _move,
    Motion.of(context).isReduced ? _Steps(_time, _marks) : _time,
    _passed,
  );
}

/// Time that stands still from one mark to the next.
class _Steps extends Animation<double> with AnimationWithParentMixin<double> {
  const _Steps(this.parent, this.marks);

  @override
  final Animation<double> parent;
  final List<double> marks;

  @override
  double get value {
    final first = marks.firstOrNull ?? 1;
    return marks.lastWhere((mark) => mark <= parent.value, orElse: () => first);
  }
}
