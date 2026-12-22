import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/game_engine.dart';
import 'package:gn_game_engines/src/kat/kat_position.dart';
import 'package:gn_game_engines/src/kat/kat_rulebook.dart';

/// A move as its player keeps it.
final class KatTurn {
  const KatTurn(
    this.move, {
    this.mills = 0,
    this.hasFlown = false,
    this.isAuto = false,
  });

  factory KatTurn.fromMap(Map<String, Object?> map) => KatTurn(
    KatMove.fromMap(map),
    mills: (map['m'] as num?)?.toInt() ?? 0,
    hasFlown: map['fly'] == true,
    isAuto: map['auto'] == true,
  );

  final KatMove move;

  /// Rows it closed.
  final int mills;
  final bool hasFlown;

  /// The clock moved, not the player.
  final bool isAuto;

  Map<String, Object?> toMap() => {
    ...move.toMap(),
    'm': mills,
    'fly': hasFlown,
    'auto': isAuto,
  };
}

final class KatSeat implements SeatState {
  const KatSeat({required this.seat, this.score = 0, this.turns = const []});

  @override
  final int seat;

  /// 2 for a win, 1 for a draw.
  @override
  final int score;
  final List<KatTurn> turns;

  int get mills => turns.where((turn) => turn.mills > 0).length;
  int get taken => turns.fold(0, (sum, turn) => sum + turn.move.takes.length);

  KatSeat after(KatTurn turn) =>
      KatSeat(seat: seat, score: score, turns: [...turns, turn]);

  KatSeat ended(int score) => KatSeat(seat: seat, score: score, turns: turns);
}

final class KatState implements GameState {
  const KatState({
    required this.rules,
    required this.position,
    required this.lightSeat,
    required this.seats,
    this.isOver = false,
    this.seen = const {},
  });

  final KatRules rules;
  final KatPosition position;

  /// Who plays Light. It changes with every game in a room.
  final int lightSeat;
  @override
  final List<KatSeat> seats;
  final bool isOver;

  /// How often each position was there, once all pieces are placed.
  final Map<String, int> seen;

  KatRulebook get book => KatRulebook(rules);

  KatSide sideOf(int seat) => seat == lightSeat ? KatSide.light : KatSide.dark;

  int? seatOf(KatSide side) =>
      seats.where((one) => sideOf(one.seat) == side).firstOrNull?.seat;

  KatSeat? at(int? seat) => seats.where((one) => one.seat == seat).firstOrNull;

  @override
  int? get turn => isOver ? null : seatOf(position.side);

  @override
  Map<int, int>? get places => isOver ? placesByScore(seats) : null;
}
