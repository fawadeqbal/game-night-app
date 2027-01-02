import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// How a game is played with nothing but this phone.
enum LocalMode {
  /// Against computer players.
  computer,

  /// Friends who pass the phone round.
  onePhone,
}

/// Who sits down to a game on this phone, and by which rules.
@immutable
final class LocalTable {
  const LocalTable({
    required this.mode,
    required this.rules,
    required this.players,
    this.level = BotLevel.medium,
  });

  final LocalMode mode;
  final GameRules rules;

  /// In seat order. The first is who holds the phone.
  final List<RoomPlayer> players;
  final BotLevel level;

  /// Everyone sitting here before the first move of game number [round].
  RoomSnapshot room({required int round, required DateTime at}) => RoomSnapshot(
    room: Room(
      id: 'local',
      code: '',
      game: rules.game,
      name: '',
      hostId: players.first.userId,
      rules: rules,
      status: RoomStatus.playing,
      kind: RoomKind.casual,
      round: round,
      maxPlayers: players.length,
      updatedAt: at,
    ),
    players: players,
  );

  static const _bot = 'bot:';

  static bool isBot(String userId) => userId.startsWith(_bot);

  static const _botNames = [
    'Robo Raja',
    'Chip',
    'Bolt',
    'Dice Bot',
    'Lucky Lal',
  ];

  /// How many can play by [rules]: a range for some games, one number for
  /// others.
  static ({int least, int most}) seatsOf(GameRules rules) => switch (rules) {
    DoubleSixRules() || SnakesRules() || ArcheryRules() => (least: 2, most: 4),
    KatRules() || TicTacToeRules() => (least: 2, most: 2),
    CarromRules(:final players) => (least: players, most: players),
    LudoRules(:final teams) =>
      teams ? (least: 4, most: 4) : (least: 2, most: 4),
    RungRules() || CallBreakRules() => (least: 4, most: 4),
    BluffRules() => (
      least: BluffState.leastPlayers,
      most: BluffState.mostPlayers,
    ),
  };

  /// The seats of [count] computer players, after the one of the player.
  static List<RoomPlayer> bots(int count, Random chance) => [
    for (final (at, name) in ([
      ..._botNames,
    ]..shuffle(chance)).take(count).indexed)
      RoomPlayer(userId: '$_bot${at + 1}', name: name, seat: at + 1),
  ];

  /// The seat of a friend on this phone.
  static RoomPlayer friend(int seat, String name) =>
      RoomPlayer(userId: 'friend:${seat + 1}', name: name, seat: seat);
}

/// The table to play at. Null until one was set.
final localTableProvider = NotifierProvider<LocalTableNotifier, LocalTable?>(
  LocalTableNotifier.new,
);

final class LocalTableNotifier extends Notifier<LocalTable?> {
  @override
  LocalTable? build() => null;

  void sitDown(LocalTable table) => state = table;
}
