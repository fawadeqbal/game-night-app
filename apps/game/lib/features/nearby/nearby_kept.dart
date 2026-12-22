import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_nearby/gn_nearby.dart';

/// The table nearby this player sits at, as it is kept on the phone. With it
/// they come back to it after the app was closed.
@immutable
final class NearbyKept {
  const NearbyKept({
    required this.tableId,
    required this.code,
    required this.hostName,
    required this.game,
    required this.userId,
    this.token,
    this.save,
  });

  factory NearbyKept.ofHost(NearbySave save) {
    final RoomSnapshot(:room) = save.snapshot;
    return NearbyKept(
      tableId: room.id,
      code: room.code,
      hostName: save.snapshot.player(room.hostId)?.name ?? '',
      game: room.game,
      userId: room.hostId,
      save: save,
    );
  }

  final String tableId;
  final String code;
  final String hostName;
  final GameKind game;

  /// Whose table it is to go back to. Another account on this phone has
  /// nothing to do with it.
  final String userId;

  /// Shows a host that it is the same guest.
  final String? token;

  /// The whole table, on the phone that opened it.
  final NearbySave? save;

  static const setting = 'nearby_table';

  /// Changes when what is written here does.
  static const _version = 1;

  String toText() => jsonEncode({
    'v': _version,
    'table': tableId,
    'code': code,
    'host': hostName,
    'game': game.id,
    'user': userId,
    'token': token,
    if (save case final save?)
      'save': {
        'room': RoomJson.ofSnapshot(save.snapshot),
        'said': [for (final one in save.messages) RoomJson.ofMessage(one)],
        'tokens': save.tokens,
      },
  });

  /// Null when [text] isn't one this version can go on with.
  static NearbyKept? tryParse(String? text) {
    if (text == null) return null;
    try {
      final json = (jsonDecode(text) as Map).cast<String, Object?>();
      if (json['v'] != _version) return null;
      return NearbyKept(
        tableId: json['table']! as String,
        code: json['code']! as String,
        hostName: json['host']! as String,
        game: GameKind.fromId(json['game']! as String)!,
        userId: json['user']! as String,
        token: json['token'] as String?,
        save: switch (json['save']) {
          final Map<Object?, Object?> save => (
            snapshot: RoomJson.snapshot(save['room']),
            messages: [
              for (final one in save['said']! as List) RoomJson.message(one),
            ],
            tokens: (save['tokens']! as Map).cast<String, String>(),
          ),
          _ => null,
        },
      );
    } on Object {
      return null;
    }
  }
}
