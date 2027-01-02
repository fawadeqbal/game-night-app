import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/archery/archery_flight.dart';
import 'package:gn_game_engines/src/archery/archery_range.dart';
import 'package:gn_game_engines/src/game_engine.dart';

/// An arrow as its archer keeps it.
final class ArcheryArrow {
  const ArcheryArrow({
    required this.round,
    required this.distance,
    this.points = 0,
    this.isInner = false,
    this.x,
    this.z,
    this.isAuto = false,
    this.isDecider = false,
  });

  factory ArcheryArrow.fromMap(Map<String, Object?> map) {
    int? number(String key) => (map[key] as num?)?.toInt();
    return ArcheryArrow(
      round: number('r') ?? 1,
      distance: number('d') ?? 0,
      points: number('p') ?? 0,
      isInner: map['i'] == true,
      x: number('x'),
      z: number('z'),
      isAuto: map['auto'] == true,
      isDecider: map['so'] == true,
    );
  }

  final int round;

  /// How far away the target was, in metres.
  final int distance;
  final int points;

  /// In the small ring in the ten.
  final bool isInner;

  /// From the middle of the face, in tenths of a millimetre. Null when it
  /// didn't reach the target.
  final int? x;
  final int? z;

  /// The time ran out, and no arrow was shot.
  final bool isAuto;

  /// One of those that decide between equals. It gives no points.
  final bool isDecider;

  /// From the middle in tenths of a millimetre. Nothing is further off than an
  /// arrow that didn't reach the target.
  double get off => x == null || z == null
      ? double.infinity
      : ArcheryTarget.distanceOf(x!, z!);

  Map<String, Object?> toMap() => {
    'r': round,
    'd': distance,
    'p': points,
    'i': isInner,
    'x': x,
    'z': z,
    'auto': isAuto,
    if (isDecider) 'so': true,
  };
}

final class ArcherySeat implements SeatState {
  const ArcherySeat({required this.seat, this.arrows = const []});

  @override
  final int seat;
  final List<ArcheryArrow> arrows;

  /// All the points so far. Arrows that decide between equals give none.
  @override
  int get score =>
      arrows.fold(0, (sum, one) => sum + (one.isDecider ? 0 : one.points));

  Iterable<ArcheryArrow> inRound(int round) =>
      arrows.where((one) => one.round == round && !one.isDecider);

  int get innerTens => arrows.where((one) => one.isInner).length;
}

/// What everyone who shoots this arrow has: the same air and the same hands.
final class ArcheryAir {
  const ArcheryAir({required this.seed, required this.wind});

  factory ArcheryAir.fromMap(Map<String, Object?> map) => ArcheryAir(
    seed: (map['seed'] as num?)?.toInt() ?? 1,
    wind: ArcheryWind(
      (map['w'] as num?)?.toInt() ?? 0,
      (map['wy'] as num?)?.toInt() ?? 0,
    ),
  );

  final int seed;
  final ArcheryWind wind;

  Map<String, Object?> toMap() => {
    'seed': seed,
    'w': wind.across,
    'wy': wind.along,
  };
}

final class ArcheryState implements GameState {
  const ArcheryState({
    required this.rules,
    required this.seats,
    required this.round,
    required this.arrow,
    required this.first,
    required this.air,
    required this.turn,
    this.deciders = const [],
    this.winner,
  });

  final ArcheryRules rules;
  @override
  final List<ArcherySeat> seats;

  /// 1 and up. It stays at the last one while equals decide who wins.
  final int round;

  /// Which arrow of the round everyone shoots, 1 to [arrowsInRound], or which
  /// try between equals.
  final int arrow;

  /// The seat that shoots first in this round.
  final int first;
  final ArcheryAir air;
  @override
  final int? turn;

  /// The seats that are level in the first place and shoot one arrow each.
  final List<int> deciders;

  /// Who was closest then.
  final int? winner;

  static const arrowsInRound = 3;

  /// How often equals try again before they share the first place.
  static const mostTries = 3;

  ArcheryTarget get target => ArcheryTarget.at(distanceIn(rules, round));

  /// How far away the target is in [round].
  static int distanceIn(ArcheryRules rules, int round) {
    final all = rules.isFar ? ArcheryTarget.far : ArcheryTarget.near;
    final at = (round - 1).clamp(0, rules.rounds - 1);
    return rules.rounds > 3 ? all[at] : all[at * 2 + 1];
  }

  ArcherySeat? at(int? seat) =>
      seats.where((one) => one.seat == seat).firstOrNull;

  bool get isDeciding => deciders.isNotEmpty;

  @override
  Map<int, int>? get places {
    if (turn != null) return null;
    final byScore = placesByScore(seats);
    final won = winner;
    if (won == null || byScore[won] != 1) return byScore;
    final level = byScore.values.where((place) => place == 1).length;
    return {
      for (final MapEntry(key: seat, value: place) in byScore.entries)
        seat: place == 1 && seat != won && level > 1 ? 2 : place,
    };
  }
}
