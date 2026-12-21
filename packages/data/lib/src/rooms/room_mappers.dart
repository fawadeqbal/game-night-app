import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';

/// Server rows to rooms. Used by the repositories and by the live channel, so
/// a row reads the same whichever way it arrives.
Room roomFromRow(Json row) {
  final game = gameOf(row);
  return Room(
    id: row['id']! as String,
    code: row['code']! as String,
    game: game,
    name: row['name']! as String,
    hostId: row['host_id']! as String,
    rules: GameRules.fromMap(game, asJson(row['rules'])),
    status: _status(row),
    kind: _kind(row),
    round: row.integer('round'),
    maxPlayers: row.integer('max_players'),
    updatedAt: row.time('updated_at'),
    turnSeat: row['turn_seat'] as int?,
    turnDeadline: row.timeOrNull('turn_deadline'),
    loadUntil: row.timeOrNull('load_until'),
    matchId: row['match_id'] as String?,
    stake: row.integer('stake'),
    pot: row.integer('pot'),
    isPublic: row['is_public'] as bool? ?? false,
    state: asJsonOrNull(row['state']) ?? const {},
  );
}

RoomPlayer playerFromRow(Json row) => RoomPlayer(
  userId: row['user_id']! as String,
  name: row['name']! as String,
  seat: row.integer('seat'),
  score: row.integer('score'),
  forfeited: row['forfeit'] as bool? ?? false,
  missedTurns: row.integer('missed'),
  seenAt: row.timeOrNull('seen_at'),
  state: asJsonOrNull(row['state']) ?? const {},
);

RoomEvent eventFromRow(Json row) => RoomEvent(
  id: row.integer('id'),
  kind: row['kind']! as String,
  round: row.integer('round'),
  at: row.time('created_at'),
  userId: row['user_id'] as String?,
  seat: row['seat'] as int?,
  data: asJsonOrNull(row['data']) ?? const {},
);

/// A room read together with its players and newest events, in one query, so
/// all of it is from the same moment.
RoomSnapshot snapshotFromRow(Json row) => RoomSnapshot(
  room: roomFromRow(row),
  players: asList(row['players'], playerFromRow),
  lastMove: asList(row['last_move'], eventFromRow).firstOrNull,
  newestEvents: asList(row['newest'], (event) => event.integer('id')),
);

RoomMessage messageFromRow(Json row) => RoomMessage(
  id: row.integer('id'),
  userId: row['user_id']! as String,
  name: row['name']! as String,
  kind: RoomMessageKind.values.byName(row['kind']! as String),
  body: row['body']! as String,
  at: row.time('created_at'),
);

RoomSummary summaryFromRow(Json row) => RoomSummary(
  id: row['id']! as String,
  code: row['code']! as String,
  name: row['name']! as String,
  game: gameOf(row),
  status: _status(row),
  kind: _kind(row),
  hostId: row['host_id']! as String,
  players: row.integer('players'),
  updatedAt: row.time('updated_at'),
  matchId: row['match_id'] as String?,
);

OpenRoom openRoomFromRow(Json row) {
  final game = gameOf(row);
  return OpenRoom(
    id: row['id']! as String,
    code: row['code']! as String,
    name: row['name']! as String,
    game: game,
    rules: GameRules.fromMap(game, asJson(row['rules'])),
    hostId: row['host_id']! as String,
    hostName: row['host'] as String? ?? '',
    players: row.integer('players'),
    maxPlayers: row.integer('max_players'),
    stake: row.integer('stake'),
    createdAt: row.time('created_at'),
    joined: row['mine']! as bool,
  );
}

RoomPreview previewFromJson(Json json) {
  final game = gameOf(json);
  return RoomPreview(
    code: json['code']! as String,
    name: json['name']! as String,
    game: game,
    rules: GameRules.fromMap(game, asJson(json['rules'])),
    status: _status(json),
    players: json.integer('players'),
    maxPlayers: json.integer('max_players'),
    joined: json['member']! as bool,
    hostName: json['host'] as String?,
  );
}

/// The row's game. Throws for one this version of the app doesn't have.
GameKind gameOf(Json row) =>
    GameKind.fromId(row['game']! as String) ??
    (throw FormatException('Unknown game ${row['game']}'));

/// Whether this version of the app knows the row's game. Lists leave the
/// others out, so a new game on the server never empties an older app's list.
bool knowsGame(Json row) => GameKind.fromId('${row['game']}') != null;

RoomStatus _status(Json row) =>
    RoomStatus.values.byName(row['status']! as String);

RoomKind _kind(Json row) =>
    RoomKind.values.asNameMap()[row['kind']] ?? RoomKind.casual;
