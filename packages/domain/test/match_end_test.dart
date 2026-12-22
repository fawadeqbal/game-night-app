import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

TournamentDetail _cup(TournamentFormat format) => TournamentDetail(
  tournament: Tournament(
    id: 'cup',
    code: 'CUP234',
    name: 'Cup',
    game: GameKind.doubleSix,
    rules: const GameRules.doubleSix(),
    format: format,
    status: TournamentStatus.playing,
    hostId: 'ali',
    maxPlayers: 4,
    rounds: 2,
  ),
  players: const [],
  matches: const [],
);

TournamentMatch _match(int round, {String? winner, bool isDone = true}) =>
    TournamentMatch(
      id: 'm',
      round: round,
      slot: 0,
      status: isDone ? MatchStatus.done : MatchStatus.playing,
      first: const MatchSide(userId: 'ali', name: 'Ali'),
      second: const MatchSide(userId: 'sara', name: 'Sara'),
      winnerId: winner,
    );

void main() {
  MatchEnd end(
    TournamentMatch match, {
    TournamentFormat format = TournamentFormat.knockout,
    String? me = 'ali',
    bool isTied = false,
  }) => MatchEnd.of(_cup(format), match, userId: me, isTied: isTied);

  test('a knockout goes on, ends or is played again', () {
    expect(end(_match(1, winner: 'ali')), MatchEnd.through);
    expect(end(_match(1, winner: 'sara')), MatchEnd.knockedOut);
    expect(end(_match(2, winner: 'ali')), MatchEnd.champion);
    expect(end(_match(2, winner: 'sara')), MatchEnd.runnerUp);
    expect(end(_match(1, isDone: false)), MatchEnd.deciding);
    expect(end(_match(1, isDone: false), isTied: true), MatchEnd.replay);
  });

  test('in a league everyone plays on, and a tie is a result', () {
    const league = TournamentFormat.league;
    MatchEnd of(TournamentMatch match, {bool isTied = false}) =>
        end(match, format: league, isTied: isTied);
    expect(of(_match(2, winner: 'ali')), MatchEnd.won);
    expect(of(_match(2, winner: 'sara')), MatchEnd.lost);
    expect(of(_match(2)), MatchEnd.draw);
    expect(of(_match(2, isDone: false), isTied: true), MatchEnd.deciding);
  });

  test('someone who watched sees it as the winner does', () {
    expect(end(_match(1, winner: 'sara'), me: 'omar'), MatchEnd.through);
    expect(end(_match(2, winner: 'sara'), me: null), MatchEnd.champion);
  });
}
