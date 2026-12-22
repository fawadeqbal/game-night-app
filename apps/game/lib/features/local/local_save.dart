import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// A game on this phone that isn't over: who plays it and how far it got.
@immutable
final class LocalSave {
  const LocalSave({
    required this.table,
    required this.snapshot,
    required this.savedAt,
    required this.took,
  });

  final LocalTable table;

  /// The game with everything played so far, its newest move as `lastMove`.
  final RoomSnapshot snapshot;
  final DateTime savedAt;

  /// How long it was played for.
  final Duration took;

  /// Changes when what is written here does. Older ones are left alone.
  static const _version = 1;

  String toText() {
    final RoomSnapshot(:room, :players, :lastMove) = snapshot;
    return jsonEncode({
      'v': _version,
      'mode': table.mode.name,
      'level': table.level.name,
      'game': room.game.id,
      'rules': room.rules.toMap(),
      'round': room.round,
      'turn': room.turnSeat,
      'state': room.state,
      'took': took.inSeconds,
      'at': savedAt.toUtc().toIso8601String(),
      'players': [
        for (final player in players)
          {
            'id': player.userId,
            'name': player.name,
            'score': player.score,
            'state': player.state,
          },
      ],
      if (lastMove != null)
        'last': {
          'n': lastMove.id,
          'kind': lastMove.kind,
          'seat': lastMove.seat,
          'data': lastMove.data,
        },
    });
  }

  /// Null when [text] isn't a game this version can go on with.
  static LocalSave? tryParse(String? text) {
    if (text == null) return null;
    try {
      final json = _map(jsonDecode(text));
      if (json['v'] != _version) return null;
      final game = GameKind.fromId(json['game']! as String)!;
      final rules = GameRules.fromMap(game, _map(json['rules']));
      final at = DateTime.parse(json['at']! as String);
      final players = [
        for (final (seat, one) in (json['players']! as List).indexed)
          if (_map(one) case final player)
            RoomPlayer(
              userId: player['id']! as String,
              name: player['name']! as String,
              seat: seat,
              score: (player['score']! as num).toInt(),
              state: _map(player['state']),
            ),
      ];
      final table = LocalTable(
        mode: LocalMode.values.byName(json['mode']! as String),
        level: BotLevel.values.byName(json['level']! as String),
        rules: rules,
        players: [
          for (final RoomPlayer(:userId, :name, :seat) in players)
            RoomPlayer(userId: userId, name: name, seat: seat),
        ],
      );
      final empty = table.room(round: (json['round']! as num).toInt(), at: at);
      return LocalSave(
        table: table,
        savedAt: at,
        took: Duration(seconds: (json['took']! as num).toInt()),
        snapshot: RoomSnapshot(
          room: empty.room.copyWith(
            turnSeat: (json['turn']! as num).toInt(),
            state: _map(json['state']),
          ),
          players: players,
          lastMove: switch (json['last']) {
            final Map<Object?, Object?> last => RoomEvent(
              id: (last['n']! as num).toInt(),
              kind: last['kind']! as String,
              round: empty.room.round,
              at: at,
              userId: players[(last['seat']! as num).toInt()].userId,
              seat: (last['seat']! as num).toInt(),
              data: _map(last['data']),
            ),
            _ => null,
          },
        ),
      );
    } on Object {
      return null;
    }
  }

  static Map<String, Object?> _map(Object? json) =>
      (json! as Map).cast<String, Object?>();
}

/// The games on this phone that aren't over, one for each way to play each
/// game. They stay when the app closes.
final localSavesProvider = NotifierProvider<LocalSaves, List<LocalSave>>(
  LocalSaves.new,
);

final class LocalSaves extends Notifier<List<LocalSave>> {
  static String _setting(LocalMode mode, GameKind game) =>
      'local_game_${mode.name}_${game.id}';

  /// Newest first.
  @override
  List<LocalSave> build() {
    // Read once: from here on this is the only one to change them.
    final settings = ref.read(settingsProvider);
    return [
      for (final mode in LocalMode.values)
        for (final game in GameKind.values)
          ?LocalSave.tryParse(settings[_setting(mode, game)]),
    ]..sort((a, b) => b.savedAt.compareTo(a.savedAt));
  }

  /// The newest one of [mode], or the one at [game].
  LocalSave? find(LocalMode mode, [GameKind? game]) => state
      .where(
        (save) =>
            save.table.mode == mode &&
            (game == null || save.table.rules.game == game),
      )
      .firstOrNull;

  void keep(LocalSave save) {
    final LocalTable(:mode, :rules) = save.table;
    state = [save, ..._without(mode, rules.game)];
    _write(mode, rules.game, save.toText());
  }

  void drop(LocalMode mode, GameKind game) {
    if (find(mode, game) == null) return;
    state = _without(mode, game);
    _write(mode, game, null);
  }

  List<LocalSave> _without(LocalMode mode, GameKind game) => [
    for (final save in state)
      if (save.table.mode != mode || save.table.rules.game != game) save,
  ];

  void _write(LocalMode mode, GameKind game, String? text) =>
      ref.read(settingsProvider.notifier).set(_setting(mode, game), text);
}
