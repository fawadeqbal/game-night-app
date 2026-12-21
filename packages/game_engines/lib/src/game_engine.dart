import 'package:gn_domain/gn_domain.dart';

/// The outcome of a finished game: the winner order, best first.
/// Players who tie share a place, so a place is a list of player ids.
typedef Placing = List<List<String>>;

/// The rules of one game, in pure Dart.
///
/// Online, the server is the authority and the engine is used to show and
/// animate what the server decided. Offline and against the computer, the
/// engine decides. Either way the same rules code runs, so both stay in step.
///
/// To add a game: implement this interface in its own folder, then add it
/// to [GameEngines]. Nothing else in the app needs to change.
abstract interface class GameEngine<S, A> {
  GameKind get kind;

  /// The state at the start of a game for [playerIds], in turn order.
  S initial(List<String> playerIds, {Map<String, Object?> rules = const {}});

  /// The actions the player whose turn it is may take now.
  Iterable<A> legalActions(S state);

  /// The state after [action]. Throws [ArgumentError] for an illegal action.
  S apply(S state, A action);

  /// The final placing, or null while the game is still on.
  Placing? outcome(S state);
}

/// The registry of every game engine, looked up by [GameKind].
final class GameEngines {
  GameEngines(Iterable<GameEngine<Object?, Object?>> engines)
    : _byKind = {for (final e in engines) e.kind: e};

  final Map<GameKind, GameEngine<Object?, Object?>> _byKind;

  /// The engine for [kind], or null if this build doesn't have it yet.
  GameEngine<Object?, Object?>? operator [](GameKind kind) => _byKind[kind];

  Iterable<GameKind> get kinds => _byKind.keys;
}
