import 'package:gn_domain/gn_domain.dart';

/// A table as other phones see it before they sit down.
abstract final class TableCard {
  static NearbyNote write(NearbyTable table) => {
    't': 'table',
    'id': table.id,
    'v': table.version,
    'host': table.hostName,
    'game': table.game.id,
    'players': table.players,
    'places': table.places,
    'playing': table.isPlaying,
  };

  /// Null when it isn't one, or has a game this app doesn't know.
  static NearbyTable? read(NearbyNote? card) => switch (card) {
    {
      't': 'table',
      'id': final String id,
      'v': final int version,
      'host': final String host,
      'game': final String game,
      'players': final int players,
      'places': final int places,
      'playing': final bool isPlaying,
    } =>
      switch (GameKind.fromId(game)) {
        final kind? => NearbyTable(
          id: id,
          version: version,
          hostName: host,
          game: kind,
          players: players,
          places: places,
          isPlaying: isPlaying,
        ),
        null => null,
      },
    _ => null,
  };

  static const _between = '|';

  /// In one short line, for a radio that has room for little more than a name.
  static String writeShort(NearbyTable table) => [
    table.version,
    table.game.id,
    table.players,
    table.places,
    if (table.isPlaying) 1 else 0,
    table.id,
    table.hostName,
  ].join(_between);

  static NearbyTable? readShort(String text) {
    final parts = text.split(_between);
    if (parts.length < 7) return null;
    return read({
      't': 'table',
      'v': int.tryParse(parts[0]),
      'game': parts[1],
      'players': int.tryParse(parts[2]),
      'places': int.tryParse(parts[3]),
      'playing': parts[4] == '1',
      'id': parts[5],
      // Somebody may well have the same line in their name.
      'host': parts.sublist(6).join(_between),
    });
  }
}
