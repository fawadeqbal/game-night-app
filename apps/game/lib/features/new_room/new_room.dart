import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// The room being set up. It is kept while the app runs, so going back to
/// change the game loses nothing, and the next room starts like the last.
@immutable
final class NewRoom {
  const NewRoom({
    this.game = GameKind.doubleSix,
    this.rules = const {},
    this.name,
    this.isPublic = true,
    this.isForCoins = false,
    this.stake,
  });

  /// The game picked last.
  final GameKind game;

  /// What was changed, by game.
  final Map<GameKind, GameRules> rules;

  /// Null until the player types one.
  final String? name;
  final bool isPublic;
  final bool isForCoins;

  /// The table picked last. It may be one the player can't afford any more.
  final int? stake;

  GameRules rulesOf(GameKind game) => rules[game] ?? RuleChoices.startOf(game);

  /// The table to play at among [stakes]: the one picked last, or else the
  /// biggest the player has the coins for.
  int stakeFor(List<int> stakes, int coins) {
    if (stake case final stake? when stakes.contains(stake) && stake <= coins) {
      return stake;
    }
    return stakes.lastWhere((s) => s <= coins, orElse: () => stakes.first);
  }

  NewRoom copyWith({
    GameKind? game,
    Map<GameKind, GameRules>? rules,
    String? name,
    bool? isPublic,
    bool? isForCoins,
    int? stake,
  }) => NewRoom(
    game: game ?? this.game,
    rules: rules ?? this.rules,
    name: name ?? this.name,
    isPublic: isPublic ?? this.isPublic,
    isForCoins: isForCoins ?? this.isForCoins,
    stake: stake ?? this.stake,
  );
}

final newRoomProvider = NotifierProvider<NewRoomNotifier, NewRoom>(
  NewRoomNotifier.new,
);

/// A room that was made. What couldn't be set can still be set in its lobby.
typedef MadeRoom = ({String code, Failure? stake, Failure? public});

final class NewRoomNotifier extends Notifier<NewRoom> {
  @override
  NewRoom build() {
    // Another player starts afresh.
    ref.watch(accountProvider.select((account) => account?.id));
    return const NewRoom();
  }

  void choose(GameKind game) => state = state.copyWith(game: game);

  void setRules(GameRules rules) =>
      state = state.copyWith(rules: {...state.rules, rules.game: rules});

  void setName(String name) => state = state.copyWith(name: name);

  void setPublic({required bool isPublic}) =>
      state = state.copyWith(isPublic: isPublic);

  void playFor({required bool coins, int? stake}) =>
      state = state.copyWith(isForCoins: coins, stake: stake);

  /// Makes a room for [game], for [stake] coins or none.
  Future<Result<MadeRoom>> create(
    GameKind game, {
    required String name,
    required int? stake,
  }) async {
    final rooms = ref.read(servicesProvider).rooms;
    final room = state;
    final made = await rooms.create(room.rulesOf(game), name: name);
    if (made case Err(:final failure)) return Err(failure);
    final code = (made as Ok<String>).value;
    if (stake == null && !room.isPublic) {
      return Ok((code: code, stake: null, public: null));
    }
    final loaded = await rooms.load(code);
    final id = loaded.valueOrNull?.room.id;
    if (id == null) {
      final failure = switch (loaded) {
        Err(:final failure) => failure,
        Ok() => const UnexpectedFailure('new room not found'),
      };
      return Ok((
        code: code,
        stake: stake == null ? null : failure,
        public: room.isPublic ? failure : null,
      ));
    }
    // The stake first, so nobody walks in before it is on the table.
    final staked = stake == null ? null : await rooms.setStake(id, stake);
    final opened = room.isPublic
        ? await rooms.setPublic(id, public: true)
        : null;
    return Ok((
      code: code,
      stake: staked?.failureOrNull,
      public: opened?.failureOrNull,
    ));
  }
}
