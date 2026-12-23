import 'package:flutter_test/flutter_test.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

void main() {
  const engine = LudoEngine();

  /// Two players: the first with a piece three squares behind one of the
  /// second's.
  LudoState board({List<int> mine = const [9, -1, -1, -1], int? die}) =>
      LudoState(
        rules: const LudoRules(),
        turn: 0,
        die: die,
        seats: [
          LudoSeat(seat: 0, corner: 0, pieces: mine),
          // 26 squares ahead of the first's start.
          const LudoSeat(seat: 1, corner: 2, pieces: [38, -1, -1, -1]),
        ],
      );

  LudoFilm filmOf(LudoState state, LudoMove move) =>
      LudoFilm(LudoEvent.fromMap(engine.play(state, move).event));

  test('a die lands before it says what can go', () {
    final film = filmOf(board(), const LudoRoll(4));
    expect(film.stageAt(Duration.zero), LudoStage.rolling);
    expect(film.stageAt(LudoFilm.landing), LudoStage.done);
    expect(film.total, greaterThan(LudoFilm.landing));
  });

  test('a roll nobody can use stays for longer', () {
    final yard = board(mine: const [-1, -1, -1, -1]);
    expect(
      filmOf(yard, const LudoRoll(3)).total,
      greaterThan(filmOf(board(), const LudoRoll(3)).total),
    );
  });

  test('a piece hops square by square and ends where the board has it', () {
    final before = board(die: 5);
    final played = engine.play(before, const LudoPick(0));
    final film = LudoFilm(LudoEvent.fromMap(played.event));
    expect(film.hopsAt(Duration.zero), 0);
    expect(film.hopsAt(film.landed ~/ 2), 2);
    expect(film.hopsAt(film.total), 5);
    const walker = (seat: 0, piece: 0);
    double heightAt(Duration time) => film.spotsAt(before, time)[walker]!.z;
    expect(heightAt(film.landed ~/ 10), greaterThan(heightAt(Duration.zero)));

    final after = LudoFilm(const LudoRolled(face: 1));
    expect(
      film.spotsAt(before, film.total),
      after.spotsAt(played.state, Duration.zero),
    );
  });

  test('a piece that is landed on flies back after that', () {
    final before = board(die: 3);
    final played = engine.play(before, const LudoPick(0));
    final film = LudoFilm(LudoEvent.fromMap(played.event));
    expect(film.stageAt(film.landed ~/ 2), LudoStage.going);
    expect(film.stageAt(film.landed), LudoStage.sentBack);
    expect(film.stageAt(film.total), LudoStage.done);
    const other = (seat: 1, piece: 0);
    final yard = LudoFilm(const LudoRolled(face: 1))
        .spotsAt(played.state, Duration.zero)[other];
    expect(film.spotsAt(before, film.landed)[other], isNot(yard));
    final end = film.spotsAt(before, film.total)[other]!;
    expect(end.x, closeTo(yard!.x, 1e-6));
    expect(end.y, closeTo(yard.y, 1e-6));
    expect(end.z, closeTo(yard.z, 1e-6));
  });
}
