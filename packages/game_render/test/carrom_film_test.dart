import 'package:flutter_test/flutter_test.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

const _engine = CarromEngine();

CarromFilm _film(CarromShot? shot, {bool hasLead = false}) {
  final state = _engine.start(const CarromRules(), 2);
  final stroke = shot == null
      ? _engine.passOf(state)
      : _engine.strokeOf(state, shot);
  return CarromFilm(
    CarromEvent.tryParse(_engine.play(state, stroke).event, state.game)!,
    hasLead: hasLead,
  );
}

void main() {
  const shot = CarromShot(x: 500, y: 860, vx: 0, vy: -2000);

  test('starts and ends as the referee has it', () {
    final film = _film(shot);
    for (final (time, board) in [
      (Duration.zero, film.event.before),
      (film.total, film.event.stroke.board),
    ]) {
      final shown = film.at(time).pieces;
      expect(shown.keys.toSet(), board.map((piece) => piece.id).toSet());
      for (final piece in board) {
        expect(shown[piece.id]!.x, closeTo(piece.x, 1));
        expect(shown[piece.id]!.y, closeTo(piece.y, 1));
        expect(shown[piece.id]!.part, 1);
      }
    }
  });

  test('nothing jumps', () {
    final film = _film(shot, hasLead: true);
    const frame = Duration(milliseconds: 8);
    // The fastest a striker goes, and a little for a knock.
    final most = CarromShot.fastest * .008 * 1.3;
    var last = film.at(Duration.zero);
    for (var at = frame; at < film.landing; at += frame) {
      final now = film.at(at);
      for (final MapEntry(:key, :value) in now.pieces.entries) {
        final before = last.pieces[key]!;
        if (value.part < 1) continue;
        expect((value.x - before.x).abs(), lessThan(most));
        expect((value.y - before.y).abs(), lessThan(most));
      }
      last = now;
    }
  });

  test('a computer lines its shot up first', () {
    final film = _film(shot, hasLead: true);
    expect(
      film.landing - _film(shot).landing,
      const Duration(milliseconds: 1400),
    );
    final start = film.at(Duration.zero).pose!;
    expect(start.dx, closeTo(0, 1e-9));
    expect((start.dy, start.power), (-1, 0));
    final ready = film.at(const Duration(milliseconds: 1399)).pose!;
    expect(ready.power, closeTo(2000 / CarromShot.fastest, .01));
    expect(film.at(const Duration(milliseconds: 1401)).pose, isNull);
  });

  test('a turn that ran out only takes a moment', () {
    final film = _film(null);
    expect(film.landing, Duration.zero);
    expect(film.moments, isEmpty);
    expect(film.at(film.total).pieces, hasLength(19));
  });
}
