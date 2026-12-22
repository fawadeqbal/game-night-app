import 'package:gn_domain/gn_domain.dart';

/// A tournament with only what a test is about.
Tournament sampleCup({
  String code = 'CUP234',
  String name = "Ali's Cup",
  GameRules rules = const GameRules.doubleSix(),
  TournamentFormat format = TournamentFormat.knockout,
  TournamentStatus status = TournamentStatus.registration,
  String hostId = 'ali',
  int maxPlayers = 8,
  int? rounds,
  int fee = 0,
  int pot = 0,
  bool isPublic = false,
  String? championId,
  String? championName,
  DateTime? startsAt,
}) => Tournament(
  id: 'cup-$code',
  code: code,
  name: name,
  game: rules.game,
  rules: rules,
  format: format,
  status: status,
  hostId: hostId,
  maxPlayers: maxPlayers,
  rounds: rounds,
  fee: fee,
  pot: pot,
  isPublic: isPublic,
  championId: championId,
  championName: championName,
  startsAt: startsAt,
);

/// [cup] in a list.
TournamentSummary cupInList(
  Tournament cup, {
  int players = 4,
  bool joined = true,
  bool isMyTurn = false,
  int? liveRound,
  int? outInRound,
  String? hostName,
}) => TournamentSummary(
  tournament: cup,
  players: players,
  joined: joined,
  isMyTurn: isMyTurn,
  liveRound: liveRound,
  outInRound: outInRound,
  hostName: hostName,
);
