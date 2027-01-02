import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:game_night/features/play/archery/archery_aim.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// One arrow as it is shown: how its archer lines up, where that isn't known
/// already, and then its flight.
final class ArcheryShow {
  factory ArcheryShow({
    required ArcheryEvent event,
    required int seat,
    required ArcheryState? before,
    required bool hasLead,
    String? name,
  }) {
    final stand = ArcheryStand(
      event.target,
      wind: event.air.wind.across / 10,
      stuck: before == null ? const [] : _stuckIn(before, event, seat),
    );
    final shot = event.shot;
    final flight = event.flight;
    final sway = shot == null
        ? (0, 0)
        : ArcherySway(event.air.seed).at(shot.held);
    return ArcheryShow._(
      event: event,
      seat: seat,
      name: name,
      stand: stand,
      lead: hasLead && shot != null ? _lead : 0,
      film: flight == null
          ? null
          : ArcheryFilm(
              stand: stand,
              flight: flight,
              seat: seat,
              fromX: shot!.x + sway.$1.toDouble(),
              fromY: shot.y + sway.$2.toDouble(),
              fromPull: shot.pull / 1000,
            ),
    );
  }

  const ArcheryShow._({
    required this.event,
    required this.seat,
    required this.name,
    required this.stand,
    required this.lead,
    required this.film,
  });

  static const _lead = 1.5;

  /// For someone who took too long: long enough to read that.
  static const _late = 1.4;

  final ArcheryEvent event;
  final int seat;

  /// Whose arrow it is. Null for this player's own.
  final String? name;
  final ArcheryStand stand;
  final ArcheryFilm? film;

  /// Seconds in which the archer lines up.
  final double lead;

  double get length => lead + (film?.length ?? _late);
  Duration get total => Duration(milliseconds: (length * 1000).round());

  /// When it meets the target or the lawn.
  double? get hitsAt => film == null ? null : lead + film!.airTime;

  /// When it can be told what it came to.
  double get landsAt => film == null ? .1 : lead + film!.airTime + .25;

  /// The target that is up in [state], with the arrows in it.
  static ArcheryStand standOf(ArcheryState state) => ArcheryStand(
    state.target,
    wind: state.air.wind.across / 10,
    stuck: [
      for (final seat in state.seats)
        for (final arrow in seat.arrows)
          if (_isUp(arrow, state.round, isDecider: state.isDeciding))
            ?_stuck(arrow, seat.seat),
    ],
  );

  static bool _isUp(ArcheryArrow arrow, int round, {required bool isDecider}) =>
      arrow.round == round && arrow.isDecider == isDecider;

  /// The arrows that were there before this one. [state] may hold it already.
  static List<StuckArrow> _stuckIn(
    ArcheryState state,
    ArcheryEvent event,
    int shooter,
  ) => [
    for (final seat in state.seats)
      for (final arrow in seat.arrows)
        if (_isUp(arrow, event.arrow.round, isDecider: event.arrow.isDecider) &&
            !(seat.seat == shooter &&
                arrow.x == event.arrow.x &&
                arrow.z == event.arrow.z))
          ?_stuck(arrow, seat.seat),
  ];

  static StuckArrow? _stuck(ArcheryArrow arrow, int seat) {
    final (x, z) = (arrow.x, arrow.z);
    const most = ArcheryTarget.stop * 10000;
    if (x == null || z == null || x.abs() > most || z.abs() > most) return null;
    // No two stand quite the same way.
    return StuckArrow(
      x: x / 10000,
      z: z / 10000,
      way: (x % 7 * .006 - .018, 1, -.03 - z % 5 * .006),
      seat: seat,
    );
  }

  ArcheryScene at(double seconds, Size size, {required double time}) {
    final film = this.film;
    if (film == null) {
      return stand.aiming(x: 0, y: 0, pull: 0, time: time);
    }
    if (seconds >= lead) {
      return film.at(seconds - lead, size, time: time);
    }
    // As a person does it: up, back, and onto the middle.
    final t = seconds / lead;
    final pull = math.min(1, t / .5).toDouble();
    final rest = ArcheryAim.restOf(event.air, event.target);
    final near = const Interval(
      .15,
      1,
      curve: Curves.easeOutCubic,
    ).transform(t);
    final wander = (1 - near) * .4;
    return stand.aiming(
      x:
          rest.x * (1 - near) +
          film.fromX * near +
          math.sin(t * 9) * wander * 900,
      y:
          rest.y * (1 - near) +
          film.fromY * near +
          math.cos(t * 7) * wander * 900,
      pull: pull * film.fromPull,
      time: time,
    );
  }
}
