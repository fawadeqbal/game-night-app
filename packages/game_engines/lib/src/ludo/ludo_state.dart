import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/game_engine.dart';
import 'package:gn_game_engines/src/ludo/ludo_track.dart';

/// What a player's game came to, for the scorecard.
final class LudoTally {
  const LudoTally({
    this.rolls = 0,
    this.sixes = 0,
    this.captures = 0,
    this.lost = 0,
  });

  factory LudoTally.fromMap(Map<String, Object?> map) {
    int number(String key) => (map[key] as num?)?.toInt() ?? 0;
    return LudoTally(
      rolls: number('n'),
      sixes: number('six'),
      captures: number('cut'),
      lost: number('lost'),
    );
  }

  final int rolls;
  final int sixes;

  /// Pieces of others they sent back, and pieces of theirs that were.
  final int captures;
  final int lost;

  LudoTally plus({
    int rolls = 0,
    int sixes = 0,
    int captures = 0,
    int lost = 0,
  }) => LudoTally(
    rolls: this.rolls + rolls,
    sixes: this.sixes + sixes,
    captures: this.captures + captures,
    lost: this.lost + lost,
  );

  Map<String, Object?> toMap() => {
    'n': rolls,
    'six': sixes,
    'cut': captures,
    'lost': lost,
  };
}

final class LudoSeat implements SeatState {
  const LudoSeat({
    required this.seat,
    required this.corner,
    required this.pieces,
    this.score = 0,
    this.tally = const LudoTally(),
  });

  @override
  final int seat;

  /// Where they sit, clockwise from the bottom left.
  final int corner;

  /// The step of each piece, by [LudoTrack].
  final List<int> pieces;

  /// Pieces that are home. Partners share it, and the pieces of a partner who
  /// left count as home.
  @override
  final int score;
  final LudoTally tally;

  int get home => pieces.where((step) => step == LudoTrack.home).length;
  bool get isDone => home == pieces.length;

  /// Steps made by all pieces together. One in the yard has made none.
  int get steps => pieces.fold(0, (sum, step) => sum + (step < 0 ? 0 : step));

  /// How far along they are, from 0 to 1.
  double get progress => steps / (pieces.length * LudoTrack.home);

  LudoSeat copyWith({List<int>? pieces, int? score, LudoTally? tally}) =>
      LudoSeat(
        seat: seat,
        corner: corner,
        pieces: pieces ?? this.pieces,
        score: score ?? this.score,
        tally: tally ?? this.tally,
      );
}

final class LudoState implements GameState {
  const LudoState({
    required this.rules,
    required this.seats,
    required this.turn,
    this.die,
    this.sixes = 0,
    this.winner,
  });

  final LudoRules rules;
  @override
  final List<LudoSeat> seats;
  @override
  final int? turn;

  /// What was rolled, while the player still has to choose a piece. Null when
  /// it is time to roll.
  final int? die;

  /// Sixes the player on turn has rolled in a row.
  final int sixes;

  /// The side that won.
  final int? winner;

  LudoSeat? at(int? seat) => seats.where((one) => one.seat == seat).firstOrNull;

  /// Partners sit across from each other, so they are one side.
  int sideOf(LudoSeat one) => rules.teams ? one.corner % 2 : one.corner;

  bool areTogether(LudoSeat a, LudoSeat b) => sideOf(a) == sideOf(b);

  LudoSeat? partnerOf(LudoSeat one) => seats
      .where((other) => other.seat != one.seat && areTogether(one, other))
      .firstOrNull;

  /// Whose pieces the player on turn moves: their own, and their partner's
  /// once their own are all home.
  LudoSeat? get mover {
    final player = at(turn);
    return player == null || !player.isDone
        ? player
        : partnerOf(player) ?? player;
  }

  /// The pieces of [mover] that can go with what was rolled.
  List<int> get choices => die == null ? const [] : choicesFor(die!);

  List<int> choicesFor(int face) => switch (mover) {
    null => const [],
    final mover => [
      for (final (piece, step) in mover.pieces.indexed)
        if (LudoTrack.after(step, face) != null) piece,
    ],
  };

  /// The first side home wins, and then the game is over. The others rank by
  /// how far they came.
  @override
  Map<int, int>? get places => turn != null
      ? null
      : {
          for (final one in seats)
            one.seat: sideOf(one) == winner
                ? 1
                : rules.teams
                ? 2
                : 2 + seats.where((other) => _isAhead(other, one)).length,
        };

  bool _isAhead(LudoSeat other, LudoSeat one) =>
      sideOf(other) != winner && other.steps > one.steps;
}
