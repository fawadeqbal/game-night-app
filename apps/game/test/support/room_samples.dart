import 'package:gn_domain/gn_domain.dart';

/// A room of someone else's that anyone can join.
OpenRoom openRoom(
  String code, {
  GameRules rules = const GameRules.doubleSix(),
  String name = "Sara's table",
  String hostName = 'Sara',
  int players = 1,
  int maxPlayers = 4,
  int stake = 0,
  bool joined = false,
}) => OpenRoom(
  id: 'room-$code',
  code: code,
  name: name,
  game: rules.game,
  rules: rules,
  hostId: 'sara',
  hostName: hostName,
  players: players,
  maxPlayers: maxPlayers,
  stake: stake,
  createdAt: DateTime(2026, 12, 22, 11),
  joined: joined,
);

/// A room in the list of this player's own.
RoomSummary ownRoom(
  String code, {
  String name = 'Friday night',
  GameKind game = GameKind.doubleSix,
  RoomStatus status = RoomStatus.lobby,
  RoomKind kind = RoomKind.casual,
  String hostId = 'ali',
  int players = 2,
  String? matchId,
}) => RoomSummary(
  id: 'room-$code',
  code: code,
  name: name,
  game: game,
  status: status,
  kind: kind,
  hostId: hostId,
  players: players,
  matchId: matchId,
  updatedAt: DateTime(2026, 12, 22, 12),
);
