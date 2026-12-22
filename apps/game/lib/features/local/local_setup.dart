import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The game on this phone being set up. It is kept while the app runs, so the
/// next game starts like the last.
@immutable
final class LocalSetup {
  const LocalSetup({
    this.game = GameKind.doubleSix,
    this.rules = const {},
    this.computers = 1,
    this.level = BotLevel.medium,
    this.friends = 2,
    this.names = const {},
  });

  /// The game picked last.
  final GameKind game;

  /// What was changed, by game.
  final Map<GameKind, GameRules> rules;

  /// How many computer players to play against.
  final int computers;

  /// How well they play, in a game of more than luck.
  final BotLevel level;

  /// How many people share the phone.
  final int friends;

  /// What was typed for each seat.
  final Map<int, String> names;

  GameRules rulesOf(GameKind game) =>
      (rules[game] ?? RuleChoices.startOf(game)).offline;

  LocalSetup copyWith({
    GameKind? game,
    Map<GameKind, GameRules>? rules,
    int? computers,
    BotLevel? level,
    int? friends,
    Map<int, String>? names,
  }) => LocalSetup(
    game: game ?? this.game,
    rules: rules ?? this.rules,
    computers: computers ?? this.computers,
    level: level ?? this.level,
    friends: friends ?? this.friends,
    names: names ?? this.names,
  );
}

final localSetupProvider = NotifierProvider<LocalSetupNotifier, LocalSetup>(
  LocalSetupNotifier.new,
);

final class LocalSetupNotifier extends Notifier<LocalSetup> {
  @override
  LocalSetup build() => const LocalSetup();

  void choose(GameKind game) => state = state.copyWith(game: game);

  void setRules(GameRules rules) =>
      state = state.copyWith(rules: {...state.rules, rules.game: rules});

  void setComputers(int count) => state = state.copyWith(computers: count);

  void setLevel(BotLevel level) => state = state.copyWith(level: level);

  void setFriends(int count) => state = state.copyWith(friends: count);

  void setName(int seat, String name) =>
      state = state.copyWith(names: {...state.names, seat: name});
}
