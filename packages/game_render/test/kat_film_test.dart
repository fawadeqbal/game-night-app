import 'package:flutter_test/flutter_test.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

void main() {
  const engine = KatEngine();

  /// Light closes a row and takes the piece on 9.
  KatEvent close() {
    var state = engine.start(const KatRules(), 2);
    for (final move in const [
      KatMove(0),
      KatMove(9),
      KatMove(1),
      KatMove(17),
    ]) {
      state = engine.play(state, move).state;
    }
    return KatEvent.fromMap(
      engine.play(state, const KatMove(2, takes: [9])).event,
    );
  }

  Iterable<int> light(KatFrame frame) => pointsIn(frame.light);
  Iterable<int> dark(KatFrame frame) => pointsIn(frame.dark);

  test('a move is told from the board after it', () {
    final film = KatFilm.of(close());
    final first = film.at(Duration.zero);
    expect(light(first), [0, 1]);
    expect(dark(first), [9, 17]);
    expect(first.flight!.to, 2);

    final closed = film.at(film.landing);
    expect(light(closed), [0, 1, 2]);
    expect(dark(closed), [9, 17], reason: 'the row is seen first');

    final last = film.at(film.total);
    expect(light(last), [0, 1, 2]);
    expect(dark(last), [17]);
    expect(last.flight, isNull);
  });

  test('a piece that was put down already only takes', () {
    final film = KatFilm(
      mine: 3,
      theirs: 1 << 9,
      side: KatSide.light,
      move: const KatMove(2, takes: [9]),
      showsStep: false,
    );
    final first = film.at(Duration.zero);
    expect(light(first), [0, 1, 2]);
    expect(first.flight!.from, 9);
  });
}
