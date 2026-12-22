import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/making.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// The tournament being set up. It is kept while the app runs, so going back
/// to change the game loses nothing.
@immutable
final class NewCup {
  const NewCup({
    this.game = GameKind.doubleSix,
    this.rules = const {},
    this.name,
    this.format = TournamentFormat.knockout,
    this.most = 8,
    this.isPublic = true,
    this.fee = 0,
  });

  /// The game picked last.
  final GameKind game;

  /// What was changed, by game.
  final Map<GameKind, GameRules> rules;

  /// Null until the player types one.
  final String? name;
  final TournamentFormat format;

  /// How many players can join.
  final int most;
  final bool isPublic;

  /// The fee picked last. It may be one the player can't afford any more.
  final int fee;

  /// Nobody buys a better roll in a tournament unless its organiser says so.
  GameRules rulesOf(GameKind game) =>
      rules[game] ?? RuleChoices.startOf(game).withoutCoins;

  /// The fee among [fees] that the player has the [coins] for: the one picked
  /// last, or else the lowest. Null when there is none to choose.
  int? feeFor(List<int> fees, int coins) =>
      fees.contains(fee) && fee <= coins ? fee : fees.firstOrNull;

  NewCup copyWith({
    GameKind? game,
    Map<GameKind, GameRules>? rules,
    String? name,
    TournamentFormat? format,
    int? most,
    bool? isPublic,
    int? fee,
  }) => NewCup(
    game: game ?? this.game,
    rules: rules ?? this.rules,
    name: name ?? this.name,
    format: format ?? this.format,
    most: most ?? this.most,
    isPublic: isPublic ?? this.isPublic,
    fee: fee ?? this.fee,
  );
}

final newCupProvider = NotifierProvider<NewCupNotifier, NewCup>(
  NewCupNotifier.new,
);

final class NewCupNotifier extends Notifier<NewCup> {
  @override
  NewCup build() {
    // Another player starts afresh.
    ref.watch(accountProvider.select((account) => account?.id));
    return const NewCup();
  }

  void choose(GameKind game) => state = state.copyWith(game: game);

  void setRules(GameRules rules) =>
      state = state.copyWith(rules: {...state.rules, rules.game: rules});

  void setName(String name) => state = state.copyWith(name: name);

  void setFormat(TournamentFormat format) => state = state.copyWith(
    format: format,
    most: state.most > format.sizes.last ? format.sizes.last : state.most,
  );

  void setMost(int most) => state = state.copyWith(most: most);

  void setPublic({required bool isPublic}) =>
      state = state.copyWith(isPublic: isPublic);

  void setFee(int fee) => state = state.copyWith(fee: fee);

  /// Makes the tournament for [game], for [fee] coins to enter.
  Future<Result<Made>> create(
    GameKind game, {
    required String name,
    required int fee,
  }) {
    final cups = ref.read(servicesProvider).tournaments;
    final cup = state;
    return make(
      create: () => cups.create(
        name: name,
        rules: cup.rulesOf(game),
        maxPlayers: cup.most,
        format: cup.format,
      ),
      idOf: (code) async =>
          (await cups.byCode(code)).map((found) => found?.tournament.id),
      setPrice: fee == 0 ? null : (id) => cups.setFee(id, fee),
      open: cup.isPublic ? (id) => cups.setPublic(id, public: true) : null,
    );
  }
}
