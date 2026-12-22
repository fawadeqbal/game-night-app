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
  ClubMatchup? clubs,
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
  clubs: clubs,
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

const _names = {
  'ali': 'Ali',
  'sara': 'Sara',
  'omar': 'Omar',
  'zoya': 'Zoya',
  'bilal': 'Bilal',
};

MatchSide _side(String? id, [int? score]) =>
    MatchSide(userId: id, name: _names[id], score: score);

/// A match between two of the players of [cupWith].
TournamentMatch cupMatch(
  int round,
  int slot,
  MatchStatus status, {
  String? first,
  String? second,
  (int, int)? score,
  String? winnerId,
  bool walkover = false,
  int replays = 0,
  String? roomId,
}) => TournamentMatch(
  id: 'match-$round-$slot',
  round: round,
  slot: slot,
  status: status,
  first: _side(first, score?.$1),
  second: _side(second, score?.$2),
  winnerId: winnerId,
  walkover: walkover,
  replays: replays,
  roomId: roomId,
);

/// [cup] with [players] in it, by id, and the round each went out in.
TournamentDetail cupWith(
  Tournament cup, {
  List<String> players = const ['ali', 'sara', 'omar', 'zoya'],
  Map<String, int> out = const {},
  Map<String, String> clubs = const {},
  List<TournamentMatch> matches = const [],
}) => TournamentDetail(
  tournament: cup,
  players: [
    for (final id in players)
      TournamentPlayer(
        userId: id,
        name: _names[id]!,
        outInRound: out[id],
        clubId: clubs[id],
      ),
  ],
  matches: matches,
);

/// Friday night's, with two champions already.
WeeklyCup sampleWeekly({
  String hostId = 'ali',
  bool isOn = true,
  bool isInvited = true,
  String? clubName,
}) => WeeklyCup(
  id: 'week',
  name: 'Friday cup',
  game: GameKind.kat,
  hostId: hostId,
  hostName: hostId == 'ali' ? 'Ali' : 'Sara',
  nextAt: DateTime(2026, 12, 25, 21),
  isOn: isOn,
  isInvited: isInvited,
  clubName: clubName,
  tournamentId: 'cup-CUP234',
  code: 'CUP234',
  champions: [
    PastChampion(
      tournamentId: 'b',
      name: 'Omar',
      userId: 'omar',
      at: DateTime(2026, 12, 18, 22),
    ),
    PastChampion(
      tournamentId: 'a',
      name: 'Sara',
      userId: 'sara',
      at: DateTime(2026, 12, 11, 22),
    ),
  ],
);
