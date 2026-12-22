import 'package:gn_domain/src/rooms/ongoing.dart';
import 'package:gn_domain/src/tournaments/tournament.dart';

/// What a tournament of a format comes to with a number of players.
typedef TournamentPlan = ({int rounds, int matches, int byes});

extension TournamentSizes on TournamentFormat {
  static const _all = [4, 6, 8, 12, 16, 24, 32];

  /// How many players it can be for. Everyone playing everyone gets long.
  List<int> get sizes => [
    for (final size in _all)
      if (isKnockout || size <= 12) size,
  ];

  /// In step with `tournament_start` in the database.
  TournamentPlan planFor(int players) {
    if (isKnockout) {
      var size = 2, rounds = 1;
      while (size < players) {
        size *= 2;
        rounds++;
      }
      return (rounds: rounds, matches: players - 1, byes: size - players);
    }
    final legs = this == TournamentFormat.league ? 2 : 1;
    return (
      rounds: (players.isOdd ? players : players - 1) * legs,
      matches: players * (players - 1) ~/ 2 * legs,
      byes: 0,
    );
  }
}

/// One line of the table when everyone plays everyone.
final class TableLine {
  TableLine(this.player);

  final TournamentPlayer player;
  int won = 0;
  int drawn = 0;
  int lost = 0;
  int scored = 0;
  int conceded = 0;

  int get played => won + drawn + lost;
  int get points => won * 3 + drawn;
  int get difference => scored - conceded;
}

/// Where a player stands in the tournament.
sealed class MyPart {
  const MyPart();
}

/// A match they can play now, of [left] still to play.
final class MyMatchReady extends MyPart {
  const MyMatchReady(this.match, {required this.left});

  final TournamentMatch match;
  final int left;
}

/// Through to [match], whose other player isn't known or free yet.
final class MyMatchWaits extends MyPart {
  const MyMatchWaits(this.match);

  final TournamentMatch match;
}

/// Everyone plays everyone, and this player has.
final class MyMatchesPlayed extends MyPart {
  const MyMatchesPlayed();
}

/// Out in [round], in [match].
final class KnockedOut extends MyPart {
  const KnockedOut(this.round, this.match);

  final int round;
  final TournamentMatch? match;
}

/// Reading the matches. In step with the server, which decides.
extension TournamentReading on TournamentDetail {
  int get rounds =>
      tournament.rounds ??
      tournament.format.planFor(players.length < 2 ? 2 : players.length).rounds;

  MatchStage stage(int round) => MatchStage(
    tournament: tournament.name,
    format: tournament.format,
    round: round,
    rounds: rounds,
  );

  List<TournamentMatch> matchesIn(int round) => [
    for (final match in matches)
      if (match.round == round) match,
  ];

  /// The round being played: the lowest with a match to decide. Null before
  /// the draw and after the end.
  int? get liveRound {
    if (tournament.status != TournamentStatus.playing) return null;
    final open = matches.where((m) => !m.isDecided).map((m) => m.round);
    return open.isEmpty ? rounds : open.reduce((a, b) => a < b ? a : b);
  }

  /// The match that sends a player to one side of [match].
  TournamentMatch? feederOf(TournamentMatch match, {required bool first}) =>
      matches
          .where(
            (m) =>
                m.round == match.round - 1 &&
                m.slot == match.slot * 2 + (first ? 0 : 1),
          )
          .firstOrNull;

  int winsOf(String userId) => matches
      .where((m) => m.status == MatchStatus.done && m.winnerId == userId)
      .length;

  /// What [userId] has to do or wait for. Null for someone who isn't in it,
  /// or while nothing is being played.
  MyPart? partOf(String userId) {
    final me = player(userId);
    if (me == null || tournament.status != TournamentStatus.playing) {
      return null;
    }
    final mine = [
      for (final match in matches)
        if (match.has(userId)) match,
    ];
    if (mine.where((m) => m.isOpen).firstOrNull case final match?) {
      return MyMatchReady(match, left: mine.where((m) => !m.isDecided).length);
    }
    if (!tournament.format.isKnockout) return const MyMatchesPlayed();
    if (me.outInRound case final round?) {
      return KnockedOut(round, mine.where((m) => m.round == round).firstOrNull);
    }
    final next = mine.where((m) => m.status == MatchStatus.waiting).firstOrNull;
    return next == null ? null : MyMatchWaits(next);
  }

  /// Matches of others being played now.
  List<TournamentMatch> liveFor(String userId) => [
    for (final match in matches)
      if (match.status == MatchStatus.playing && match.canWatch(userId)) match,
  ];

  /// Everyone in a knockout: the champion, then who got furthest.
  List<TournamentPlayer> get byProgress {
    int out(TournamentPlayer p) => p.userId == tournament.championId
        ? rounds + 2
        : p.outInRound ?? rounds + 1;
    final places = {for (final (i, p) in players.indexed) p.userId: i};
    return [...players]..sort((a, b) {
      final further = out(b) - out(a);
      if (further != 0) return further;
      final wins = winsOf(b.userId) - winsOf(a.userId);
      return wins != 0 ? wins : places[a.userId]! - places[b.userId]!;
    });
  }

  /// The table when everyone plays everyone: points, then the difference,
  /// then what was scored.
  List<TableLine> get table {
    final lines = {for (final p in players) p.userId: TableLine(p)};
    for (final match in matches) {
      if (match.status != MatchStatus.done) continue;
      for (final (mine, theirs) in [
        (match.first, match.second),
        (match.second, match.first),
      ]) {
        final line = lines[mine.userId];
        if (line == null) continue;
        line
          ..scored += mine.score ?? 0
          ..conceded += theirs.score ?? 0;
        if (match.winnerId == null) {
          line.drawn++;
        } else if (match.winnerId == mine.userId) {
          line.won++;
        } else {
          line.lost++;
        }
      }
    }
    final places = {for (final (i, p) in players.indexed) p.userId: i};
    return [...lines.values]..sort((a, b) {
      for (final by in [
        b.points - a.points,
        b.difference - a.difference,
        b.scored - a.scored,
      ]) {
        if (by != 0) return by;
      }
      return places[a.player.userId]! - places[b.player.userId]!;
    });
  }

  /// The points of both clubs in a club match.
  (int, int) get clubPoints {
    final clubs = tournament.clubs;
    if (clubs == null) return (0, 0);
    var (a, b) = (0, 0);
    for (final match in matches) {
      if (match.status != MatchStatus.done) continue;
      final winner = match.winnerId;
      if (winner == null) {
        a++;
        b++;
      } else if (player(winner)?.clubId == clubs.clubAId) {
        a += 3;
      } else {
        b += 3;
      }
    }
    return (a, b);
  }
}
