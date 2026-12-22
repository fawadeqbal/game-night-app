import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/carrom/carrom_board.dart';
import 'package:gn_game_engines/src/carrom/carrom_game.dart';
import 'package:gn_game_engines/src/carrom/carrom_verdict.dart';
import 'package:gn_game_engines/src/game_engine.dart';

/// A line of a player's scorecard, as the server keeps it.
sealed class CarromLine {
  const CarromLine();

  factory CarromLine.fromMap(Map<String, Object?> map) {
    int number(String key) => (map[key] as num?)?.toInt() ?? 0;
    if (map.containsKey('bw')) {
      return CarromBoardLine(
        number: number('bw'),
        points: number('pts'),
        hasQueen: map['q'] == true,
      );
    }
    return CarromTurn(
      pocketed: [
        for (final code in (map['c'] as String? ?? '').split(''))
          ...CarromColor.values.where((color) => color.code == code),
      ],
      number: number('b'),
      foul: CarromFoul.values.asNameMap()[map['f']],
      illegal: CarromIllegal.values.asNameMap()[map['i']],
      queen: CarromQueen.values.asNameMap()[map['q']],
      isNoBreak: map['nb'] == true,
      isPass: map['pass'] == true,
    );
  }

  Map<String, Object?> toMap();
}

/// A stroke, or a turn that passed.
final class CarromTurn extends CarromLine {
  const CarromTurn({
    this.pocketed = const [],
    this.number = 0,
    this.foul,
    this.illegal,
    this.queen,
    this.isNoBreak = false,
    this.isPass = false,
  });

  final List<CarromColor> pocketed;

  /// Which board it was on. 0 for a turn that passed.
  final int number;
  final CarromFoul? foul;
  final CarromIllegal? illegal;
  final CarromQueen? queen;
  final bool isNoBreak;
  final bool isPass;

  @override
  Map<String, Object?> toMap() => isPass
      ? {'pass': true, 'auto': true, 'q': queen?.name ?? ''}
      : {
          'c': [for (final color in pocketed) color.code].join(),
          'b': number,
          'f': ?foul?.name,
          'i': ?illegal?.name,
          'q': ?queen?.name,
          if (isNoBreak) 'nb': true,
        };
}

/// A board that the player's side won.
final class CarromBoardLine extends CarromLine {
  const CarromBoardLine({
    required this.number,
    required this.points,
    required this.hasQueen,
  });

  final int number;
  final int points;
  final bool hasQueen;

  @override
  Map<String, Object?> toMap() => {'bw': number, 'pts': points, 'q': hasQueen};
}

final class CarromSeat implements SeatState {
  const CarromSeat({required this.seat, this.score = 0, this.lines = const []});

  @override
  final int seat;

  /// The points of their side.
  @override
  final int score;
  final List<CarromLine> lines;

  Iterable<CarromTurn> get turns => lines.whereType<CarromTurn>();

  CarromSeat after({required int score, CarromLine? turn, CarromLine? won}) =>
      CarromSeat(seat: seat, score: score, lines: [...lines, ?turn, ?won]);
}

final class CarromState implements GameState {
  const CarromState({
    required this.rules,
    required this.game,
    required this.pieces,
    required this.seats,
    required this.turn,
    this.from = 0,
  });

  final CarromRules rules;
  final CarromGame game;

  /// Where the pieces lie.
  final List<CarromPiece> pieces;
  @override
  final List<CarromSeat> seats;
  @override
  final int? turn;

  /// The event that left the board like this, 0 for a fresh rack. The server
  /// wants it with every shot.
  final int from;

  Iterable<int> get order => seats.map((one) => one.seat);

  /// Partners share a place, and there are only two.
  @override
  Map<int, int>? get places {
    if (turn != null) return null;
    final most = seats.map((one) => one.score).reduce(max);
    return {for (final one in seats) one.seat: one.score == most ? 1 : 2};
  }
}
