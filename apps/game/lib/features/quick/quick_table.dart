import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_domain/gn_domain.dart';

/// Where a player looks for another: only those at the same table meet.
@immutable
final class QuickTable {
  const QuickTable({
    required this.game,
    this.stake = 0,
    this.kind = RoomKind.quick,
    this.level,
  });

  /// The table of a search that already has a [room].
  QuickTable.of(Room room)
    : this(
        game: room.game,
        stake: room.stake,
        kind: room.kind,
        level: levelIn(room.rules),
      );

  final GameKind game;

  /// What each player puts in. Zero for a table without coins.
  final int stake;
  final RoomKind kind;

  /// The board, for Snakes.
  final SnakesLevel? level;

  static SnakesLevel? levelIn(GameRules rules) => switch (rules) {
    SnakesRules(:final level) => level,
    _ => null,
  };
}

/// What was picked last in Quick match, while the app runs.
@immutable
final class QuickChoice {
  const QuickChoice({this.game = GameKind.doubleSix, this.stake, this.level});

  final GameKind game;
  final int? stake;
  final SnakesLevel? level;

  /// The table to begin at among [stakes]: the one picked last, or else the
  /// biggest the player has the [coins] for.
  int stakeFor(List<int> stakes, int coins) {
    if (stake case final stake? when stakes.contains(stake) && stake <= coins) {
      return stake;
    }
    return stakes.lastWhere((s) => s <= coins, orElse: () => stakes.first);
  }
}

final quickChoiceProvider = NotifierProvider<QuickChoiceNotifier, QuickChoice>(
  QuickChoiceNotifier.new,
);

final class QuickChoiceNotifier extends Notifier<QuickChoice> {
  @override
  QuickChoice build() {
    // Another player starts afresh.
    ref.watch(accountProvider.select((account) => account?.id));
    return const QuickChoice();
  }

  void choose({GameKind? game, int? stake, SnakesLevel? level}) =>
      state = QuickChoice(
        game: game ?? state.game,
        stake: stake ?? state.stake,
        level: level ?? state.level,
      );
}

/// What a quick match can be for, and its rules, which nobody chooses but for
/// the board.
extension QuickRules on AppConfig {
  /// The tables to meet at: those for coins, or only the free one in a game
  /// that has none.
  List<int> quickStakesOf(GameKind game) {
    final stakes = stakesOf(game);
    return stakes.isEmpty && (games[game]?.freeTable ?? false)
        ? const [0]
        : stakes;
  }

  GameRules quickRulesOf(GameKind game, {SnakesLevel? level}) {
    final rules =
        games[game]?.quickRules ?? RuleChoices.startOf(game).withoutCoins;
    return rules is SnakesRules && level != null
        ? rules.copyWith(level: level)
        : rules;
  }
}
