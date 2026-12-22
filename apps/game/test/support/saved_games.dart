import 'dart:convert';
import 'dart:io';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

/// The games the web's replay pictures show, as the server keeps them, played
/// by Ali and Sara of `samples.dart`.
GameRecord webGame(GameKind game, {bool hasMoves = true}) {
  final json = _games[game.id]! as Map<String, Object?>;
  final players = (json['players']! as List).cast<Map<String, Object?>>();
  return GameRecord(
    id: 'a-game',
    game: game,
    roomName: json['room_name']! as String,
    round: 1,
    rules: GameRules.fromMap(game, (json['rules']! as Map).cast()),
    moves: hasMoves ? json['moves']! as List<Object?> : null,
    finishedAt: DateTime.parse(json['finished_at']! as String),
    players: [
      for (final player in players)
        GameRecordPlayer(
          userId: (player['name']! as String).toLowerCase(),
          name: player['name']! as String,
          seat: (player['seat']! as num).toInt(),
          score: (player['score']! as num).toInt(),
          rank: (player['rank']! as num).toInt(),
          results: hasMoves ? player['results']! as List<Object?> : const [],
        ),
    ],
  );
}

final _games = () {
  final file = File(
    '${workspace.path}/packages/game_engines/test/replay/web_games.json',
  );
  final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  // The same people everywhere, whatever id the web gave them.
  var text = jsonEncode(json);
  for (final game in json.values.cast<Map<String, Object?>>()) {
    for (final player
        in (game['players']! as List).cast<Map<String, Object?>>()) {
      text = text.replaceAll(
        player['user_id']! as String,
        (player['name']! as String).toLowerCase(),
      );
    }
  }
  return jsonDecode(text) as Map<String, Object?>;
}();
