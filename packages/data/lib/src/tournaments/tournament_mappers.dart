import 'package:collection/collection.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';

/// Reads a `tournaments` row or a `tournament_card`, which use the same names.
Tournament tournamentFromRow(Json row) {
  final game = gameOf(row);
  final clubA = row.textOrNull('club_a');
  final clubB = row.textOrNull('club_b');
  return Tournament(
    id: row.text('id'),
    code: row.textOrNull('code'),
    name: row.text('name'),
    game: game,
    rules: GameRules.fromMap(game, asJson(row['rules'])),
    format: formatOf(row['format']),
    status: statusOf(row),
    hostId: row.textOrNull('host_id'),
    maxPlayers:
        row['max_players'] as int? ?? (row['players'] as List?)?.length ?? 0,
    rounds: row['rounds'] as int?,
    startsAt: row.timeOrNull('starts_at'),
    startedAt: row.timeOrNull('started_at'),
    finishedAt: row.timeOrNull('finished_at'),
    championId: row.textOrNull('champion_id'),
    championName: row.textOrNull('champion_name'),
    fee: row.integer('entry_fee'),
    pot: row.integer('pot'),
    isPublic: row.flag('is_public'),
    clubs: clubA == null || clubB == null
        ? null
        : ClubMatchup(
            clubAId: clubA,
            clubBId: clubB,
            clubAName: row.textOrNull('club_a_name') ?? '',
            clubBName: row.textOrNull('club_b_name') ?? '',
            winnerId: row.textOrNull('winner_club'),
          ),
  );
}

/// Reads a tournament that carries its `players` and `matches`.
TournamentDetail detailFromRow(Json row) => TournamentDetail(
  tournament: tournamentFromRow(row),
  players: asList(
    row['players'],
    (player) => TournamentPlayer(
      userId: player.text('user_id'),
      name: player.text('name'),
      outInRound: player['out_round'] as int?,
      clubId: player.textOrNull('club_id'),
    ),
  ),
  matches: asList(row['matches'], _match)
    ..sort((a, b) => a.round == b.round ? a.slot - b.slot : a.round - b.round),
);

TournamentMatch _match(Json row) => TournamentMatch(
  id: row.textOrNull('id'),
  round: row.integer('round'),
  slot: row.integer('slot'),
  status: MatchStatus.values.byName(row.text('status')),
  first: _side(row, 'p1'),
  second: _side(row, 'p2'),
  winnerId: row.textOrNull('winner_id'),
  walkover: row.flag('walkover'),
  replays: row.integer('replays'),
  roomId: row.textOrNull('room_id'),
  gameId: row.textOrNull('game_id'),
);

MatchSide _side(Json row, String side) => MatchSide(
  userId: row.textOrNull('${side}_id'),
  name: row.textOrNull('${side}_name'),
  score: row['${side}_score'] as int?,
);

/// The player's own tournament, with `total`, `me`, `my_matches` and
/// `open_matches`. A copy kept by an older app has no `open_matches`.
TournamentSummary mySummaryFromRow(Json row) => TournamentSummary(
  tournament: tournamentFromRow(row),
  players: asList(row['total'], (count) => count.integer('count')).first,
  joined: true,
  isMyTurn: (row['my_matches']! as List).isNotEmpty,
  liveRound: [
    for (final match in row['open_matches'] as List? ?? const [])
      asJson(match).integer('round'),
  ].minOrNull,
  outInRound: asList(row['me'], (me) => me['out_round'] as int?).first,
);

/// A row of `public_tournaments`, which has names of its own.
TournamentSummary openSummaryFromJson(Json json) {
  final game = gameOf(json);
  return TournamentSummary(
    tournament: Tournament(
      // It is opened by its code, so the server doesn't send its id.
      id: json.text('code'),
      code: json.text('code'),
      name: json.text('name'),
      game: game,
      rules: GameRules.fromMap(game, asJson(json['rules'])),
      format: formatOf(json['format']),
      status: TournamentStatus.registration,
      maxPlayers: json.integer('max'),
      startsAt: json.timeOrNull('startsAt'),
      fee: json.integer('fee'),
      isPublic: true,
    ),
    players: json.integer('players'),
    joined: json.flag('joined'),
    hostName: json.textOrNull('host'),
  );
}

TournamentPreview tournamentPreviewFromJson(Json json) {
  final game = gameOf(json);
  return TournamentPreview(
    code: json.text('code'),
    name: json.text('name'),
    game: game,
    rules: GameRules.fromMap(game, asJson(json['rules'])),
    format: formatOf(json['format']),
    status: statusOf(json),
    players: json.integer('players'),
    maxPlayers: json.integer('max_players'),
    fee: json.integer('fee'),
    pot: json.integer('pot'),
    joined: json.flag('member'),
    canJoin: json.flag('can_join'),
    hostName: json.textOrNull('host'),
    championName: json.textOrNull('champion'),
    clubAName: json.textOrNull('club_a'),
    clubBName: json.textOrNull('club_b'),
  );
}

TournamentStatus statusOf(Json row) =>
    TournamentStatus.values.byName(row.text('status'));

/// For a list or a line about the past: a format that isn't said, or that the
/// app doesn't know, shows as a knockout.
TournamentFormat pastFormatOf(Object? id) =>
    TournamentFormat.values.where((format) => format.id == id).firstOrNull ??
    TournamentFormat.knockout;

TournamentFormat formatOf(Object? id) => TournamentFormat.values.firstWhere(
  (format) => format.id == id,
  orElse: () => throw FormatException('Unknown tournament format $id'),
);
