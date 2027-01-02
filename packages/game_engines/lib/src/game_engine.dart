import 'dart:math';

import 'package:gn_domain/gn_domain.dart';

/// The rules of one game, in pure Dart.
///
/// Online, the server decides and the engine reads what it decided, so the
/// screens show the same things for every game, whoever is the referee.
/// Against the computer, on one phone and nearby, the engine decides. A replay
/// plays the saved moves through it again. The stored forms are the server's,
/// so one screen serves them all.
///
/// To add a game: implement this in its own folder and add it to
/// [GameEngines]. Nothing else that plays games needs to change.
///
/// [S] is a game in progress and [M] a move. A move holds everything that was
/// down to chance too, such as the faces the dice landed on, so the same moves
/// always give the same game.
abstract interface class GameEngine<S extends GameState, M> {
  GameKind get kind;

  /// A new game for [players] people, in seats 0 and up. Where going first
  /// matters they take turns at it, [round] after round.
  S start(GameRules rules, int players, {int round = 1});

  /// The game in [room], as the server or this phone saved it.
  S read(RoomSnapshot room);

  /// [room] with [state] in it, as the server would save it.
  RoomSnapshot write(S state, RoomSnapshot room);

  /// A move as a saved event has it, or null when [data] isn't one.
  M? readMove(Map<String, Object?> data);

  /// Whether the player whose turn it is may do [move].
  bool allows(S state, M move);

  /// The game after [move]. Throws an [IllegalMove] when it isn't allowed.
  Played<S> play(S state, M move);

  /// What the phone does for a player: a throw of the dice, or the computer's
  /// move at [level].
  M choose(S state, Random random, {BotLevel level = BotLevel.medium});

  /// What is played for someone who took too long.
  M standIn(S state, Random random);

  /// The game when the player on turn is passed over, or has just left it and
  /// isn't in [state] any more. Null where nobody can be: someone has to
  /// move, so [standIn] does.
  S? passOn(S state);
}

/// An engine of a game that begins with something down to chance, such as the
/// cards or the wind.
abstract interface class DealtEngine<S extends GameState> {
  /// [state] with that given out, for a phone that is the referee.
  S deal(S state, Random random);
}

/// A game in progress, or just over. Never changes; a move makes a new one.
abstract interface class GameState {
  /// Everyone in the game, in seat order.
  List<SeatState> get seats;

  /// Whose turn it is. Null once the game is over.
  int? get turn;

  /// The place of every seat once the game is over, best is 1. Seats that are
  /// level share a place. Null while it goes on.
  Map<int, int>? get places;
}

/// What every game keeps for a player.
abstract interface class SeatState {
  int get seat;
  int get score;
}

/// A move that was played.
final class Played<S extends GameState> {
  const Played(this.state, this.event);

  final S state;

  /// What happened, as the server writes it in a `roll` event.
  final Map<String, Object?> event;
}

/// How well the computer plays, in games where that makes a difference.
enum BotLevel { easy, medium, hard }

/// A move the rules don't allow, or one after the game was over.
final class IllegalMove implements Exception {
  const IllegalMove(this.why);

  /// For developers, not for players.
  final String why;

  @override
  String toString() => 'IllegalMove: $why';
}

/// Places by score, the highest first. Equal scores share a place.
Map<int, int> placesByScore(Iterable<SeatState> seats) => {
  for (final one in seats)
    one.seat: 1 + seats.where((other) => other.score > one.score).length,
};

/// Every game this build can play, by [GameKind].
final class GameEngines {
  GameEngines(Iterable<GameEngine<GameState, Object?>> engines)
    : _byKind = {for (final engine in engines) engine.kind: engine};

  final Map<GameKind, GameEngine<GameState, Object?>> _byKind;

  /// The engine for [kind], or null when this build doesn't have it yet.
  GameEngine<GameState, Object?>? operator [](GameKind kind) => _byKind[kind];

  Iterable<GameKind> get kinds => _byKind.keys;
}
