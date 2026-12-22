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

  String toText() => jsonEncode({
    'v': _version,
    'mode': table.mode.name,
    'level': table.level.name,
    'took': took.inSeconds,
    'at': savedAt.toUtc().toIso8601String(),
    'game': RoomJson.ofSnapshot(snapshot),
  });

  /// Null when [text] isn't a game this version can go on with.
  static LocalSave? tryParse(String? text) {
    if (text == null) return null;
    try {
      final json = (jsonDecode(text) as Map).cast<String, Object?>();
      if (json['v'] != _version) return null;
      final snapshot = RoomJson.snapshot(json['game']);
      return LocalSave(
        table: LocalTable(
          mode: LocalMode.values.byName(json['mode']! as String),
          level: BotLevel.values.byName(json['level']! as String),
          rules: snapshot.room.rules,
          players: [
            for (final RoomPlayer(:userId, :name, :seat) in snapshot.players)
              RoomPlayer(userId: userId, name: name, seat: seat),
          ],
        ),
        snapshot: snapshot,
        savedAt: DateTime.parse(json['at']! as String),
        took: Duration(seconds: (json['took']! as num).toInt()),
      );
    } on Object {
      return null;
    }
  }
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
