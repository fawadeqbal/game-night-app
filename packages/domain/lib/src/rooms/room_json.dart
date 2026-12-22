import 'package:gn_domain/src/game_kind.dart';
import 'package:gn_domain/src/rooms/game_rules.dart';
import 'package:gn_domain/src/rooms/room.dart';
import 'package:gn_domain/src/rooms/room_channel.dart';

/// Rooms as this app writes them down itself: on this phone, and for other
/// phones nearby. What the server sends has a form of its own.
///
/// Reading throws when something is missing. Whoever reads what another phone
/// or an older app wrote has to expect that.
abstract final class RoomJson {
  static Map<String, Object?> ofSnapshot(RoomSnapshot snapshot) => {
    'room': _ofRoom(snapshot.room),
    'players': [for (final player in snapshot.players) _ofPlayer(player)],
    if (snapshot.lastMove case final move?) 'last': ofEvent(move),
    'newest': snapshot.newestEvents,
  };

  static RoomSnapshot snapshot(Object? json) {
    final map = _map(json);
    return RoomSnapshot(
      room: _room(_map(map['room'])),
      players: [for (final player in _list(map['players'])) _player(player)],
      lastMove: map['last'] == null ? null : event(map['last']),
      newestEvents: [for (final id in _list(map['newest'])) _int(id)],
    );
  }

  static Map<String, Object?> _ofRoom(Room room) => {
    'id': room.id,
    'code': room.code,
    'game': room.game.id,
    'name': room.name,
    'host': room.hostId,
    'rules': room.rules.toMap(),
    'status': room.status.name,
    'round': room.round,
    'places': room.maxPlayers,
    'at': _time(room.updatedAt),
    'turn': room.turnSeat,
    'deadline': _time(room.turnDeadline),
    'state': room.state,
  };

  static Room _room(Map<String, Object?> json) {
    final game = GameKind.fromId(json['game']! as String)!;
    return Room(
      id: json['id']! as String,
      code: json['code']! as String,
      game: game,
      name: json['name']! as String,
      hostId: json['host']! as String,
      rules: GameRules.fromMap(game, _map(json['rules'])),
      status: RoomStatus.values.byName(json['status']! as String),
      kind: RoomKind.casual,
      round: _int(json['round']),
      maxPlayers: _int(json['places']),
      updatedAt: _when(json['at'])!,
      turnSeat: _intOrNull(json['turn']),
      turnDeadline: _when(json['deadline']),
      state: _map(json['state']),
    );
  }

  static Map<String, Object?> _ofPlayer(RoomPlayer player) => {
    'id': player.userId,
    'name': player.name,
    'seat': player.seat,
    'score': player.score,
    if (player.forfeited) 'out': true,
    if (player.missedTurns > 0) 'missed': player.missedTurns,
    'state': player.state,
  };

  static RoomPlayer _player(Object? json) {
    final map = _map(json);
    return RoomPlayer(
      userId: map['id']! as String,
      name: map['name']! as String,
      seat: _int(map['seat']),
      score: _int(map['score']),
      forfeited: map['out'] == true,
      missedTurns: _intOrNull(map['missed']) ?? 0,
      state: _map(map['state']),
    );
  }

  static Map<String, Object?> ofEvent(RoomEvent event) => {
    'id': event.id,
    'kind': event.kind,
    'round': event.round,
    'at': _time(event.at),
    'user': event.userId,
    'seat': event.seat,
    'data': event.data,
  };

  static RoomEvent event(Object? json) {
    final map = _map(json);
    return RoomEvent(
      id: _int(map['id']),
      kind: map['kind']! as String,
      round: _int(map['round']),
      at: _when(map['at'])!,
      userId: map['user'] as String?,
      seat: _intOrNull(map['seat']),
      data: _map(map['data']),
    );
  }

  static Map<String, Object?> ofMessage(RoomMessage message) => {
    'id': message.id,
    'user': message.userId,
    'name': message.name,
    'kind': message.kind.name,
    'body': message.body,
    'at': _time(message.at),
  };

  static RoomMessage message(Object? json) {
    final map = _map(json);
    return RoomMessage(
      id: _int(map['id']),
      userId: map['user']! as String,
      name: map['name']! as String,
      kind: RoomMessageKind.values.byName(map['kind']! as String),
      body: map['body']! as String,
      at: _when(map['at'])!,
    );
  }

  static Map<String, Object?> ofSignal(RoomSignal signal) => switch (signal) {
    RollingSignal(:final seat, :final userId) => {
      'k': 'rolling',
      'seat': seat,
      'user': userId,
    },
    AimSignal(:final aim) => {'k': 'aim', 'aim': aim},
    EmoteSignal(:final emoteId, :final userId, :final name) => {
      'k': 'emote',
      'id': emoteId,
      'user': userId,
      'name': name,
    },
    CheerSignal(:final emoji, :final name) => {
      'k': 'cheer',
      'emoji': emoji,
      'name': name,
    },
    VoiceSignal(:final data) => {'k': 'voice', 'data': data},
    ClosedSignal() => {'k': 'closed'},
  };

  /// Null for one from a newer app.
  static RoomSignal? signal(Object? json) {
    final map = _map(json);
    return switch (map['k']) {
      'rolling' => RoomSignal.rolling(
        seat: _int(map['seat']),
        userId: map['user']! as String,
      ),
      'aim' => RoomSignal.aim(_map(map['aim'])),
      'emote' => RoomSignal.emote(
        emoteId: map['id']! as String,
        userId: map['user']! as String,
        name: map['name']! as String,
      ),
      'cheer' => RoomSignal.cheer(
        emoji: map['emoji']! as String,
        name: map['name']! as String,
      ),
      'voice' => RoomSignal.voice(_map(map['data'])),
      'closed' => const RoomSignal.closed(),
      _ => null,
    };
  }

  static Map<String, Object?> _map(Object? json) =>
      (json! as Map).cast<String, Object?>();
  static List<Object?> _list(Object? json) => json! as List<Object?>;
  static int _int(Object? json) => (json! as num).toInt();
  static int? _intOrNull(Object? json) => (json as num?)?.toInt();
  static String? _time(DateTime? time) => time?.toUtc().toIso8601String();
  static DateTime? _when(Object? json) =>
      json == null ? null : DateTime.parse(json as String);
}
