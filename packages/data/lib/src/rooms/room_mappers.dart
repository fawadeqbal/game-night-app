import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';

/// Server rows to rooms. Used by the repositories and by the live channel, so
/// a row reads the same whichever way it arrives.
Room roomFromRow(Json row) {
  final game = gameOf(row);
  return Room(
    id: row.text('id'),
    code: row.text('code'),
    game: game,
    name: row.text('name'),
    hostId: row.text('host_id'),
    rules: GameRules.fromMap(game, asJson(row['rules'])),
    status: _status(row),
    kind: _kind(row),
    round: row.integer('round'),
    maxPlayers: row.integer('max_players'),
    updatedAt: row.time('updated_at'),
    turnSeat: row['turn_seat'] as int?,
    turnDeadline: row.timeOrNull('turn_deadline'),
    loadUntil: row.timeOrNull('load_until'),
    matchId: row.textOrNull('match_id'),
    stake: row.integer('stake'),
    pot: row.integer('pot'),
    isPublic: row.flag('is_public'),
    state: {
      ...?asJsonOrNull(row['state']),
      // The player's own cards, beside what everyone sees.
      'own': ?asJsonOrNull(row['my_cards']),
    },
  );
}

RoomPlayer playerFromRow(Json row) => RoomPlayer(
  userId: row.text('user_id'),
  name: row.text('name'),
  seat: row.integer('seat'),
  score: row.integer('score'),
  forfeited: row.flag('forfeit'),
  missedTurns: row.integer('missed'),
  seenAt: row.timeOrNull('seen_at'),
  state: asJsonOrNull(row['state']) ?? const {},
);

RoomEvent eventFromRow(Json row) => RoomEvent(
  id: row.integer('id'),
  kind: row.text('kind'),
  round: row.integer('round'),
  at: row.time('created_at'),
  userId: row.textOrNull('user_id'),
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
  userId: row.text('user_id'),
  name: row.text('name'),
  kind: RoomMessageKind.values.byName(row.text('kind')),
  body: row.text('body'),
  at: row.time('created_at'),
);

RoomSummary summaryFromRow(Json row) => RoomSummary(
  id: row.text('id'),
  code: row.text('code'),
  name: row.text('name'),
  game: gameOf(row),
  status: _status(row),
  kind: _kind(row),
  hostId: row.text('host_id'),
  players: row.integer('players'),
  updatedAt: row.time('updated_at'),
  matchId: row.textOrNull('match_id'),
);

OpenRoom openRoomFromRow(Json row) {
  final game = gameOf(row);
  return OpenRoom(
    id: row.text('id'),
    code: row.text('code'),
    name: row.text('name'),
    game: game,
    rules: GameRules.fromMap(game, asJson(row['rules'])),
    hostId: row.text('host_id'),
    hostName: row.textOrNull('host') ?? '',
    players: row.integer('players'),
    maxPlayers: row.integer('max_players'),
    stake: row.integer('stake'),
    createdAt: row.time('created_at'),
    joined: row.flag('mine'),
  );
}

RoomPreview previewFromJson(Json json) {
  final game = gameOf(json);
  return RoomPreview(
    code: json.text('code'),
    name: json.text('name'),
    game: game,
    rules: GameRules.fromMap(game, asJson(json['rules'])),
    status: _status(json),
    players: json.integer('players'),
    maxPlayers: json.integer('max_players'),
    joined: json.flag('member'),
    hostName: json.textOrNull('host'),
  );
}

RoomStatus _status(Json row) => RoomStatus.values.byName(row.text('status'));

RoomKind _kind(Json row) =>
    RoomKind.values.asNameMap()[row['kind']] ?? RoomKind.casual;

Ongoing ongoingRoomFromRow(Json row) => Ongoing.room(
  id: row.text('id'),
  code: row.text('code'),
  name: row.text('name'),
  status: _status(row),
  kind: _kind(row),
);

/// Without its [config] nobody can add a bot, but those in a room are known.
RoomBots botsFromRows(List<Json> bots, Json? config) => RoomBots(
  ids: {for (final bot in bots) bot.text('user_id')},
  games: {
    if (config != null && config.flag('enabled'))
      for (final id in config['games']! as List<Object?>)
        ?GameKind.fromId('$id'),
  },
  mostPerRoom: config?.integer('max_per_room') ?? 0,
);
