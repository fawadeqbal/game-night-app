import 'dart:convert';
import 'dart:io';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

/// Games by the laws the server is held against, and by how the web app's
/// pieces move. Made by `tools/parity/carrom_games.js`.
void main() {
  final file =
      Platform.environment['CARROM_GAMES'] ?? 'test/carrom/web_games.json';
  final games = (jsonDecode(File(file).readAsStringSync()) as Map)
      .cast<String, List<Object?>>();
  List<Map<String, Object?>> of(String key) =>
      games[key]!.cast<Map<String, Object?>>();

  /// The verdict the way the fixture has it.
  String said(CarromVerdict verdict) {
    final map = verdict.toMap();
    String told(Object? value) => switch (value) {
      final List<int> ids => ids.join('.'),
      true => '1',
      false => '0',
      _ => '$value',
    };
    return map.values.map(told).join('|');
  }

  List<int> idsIn(String text) =>
      text.isEmpty ? const [] : text.split('.').map(int.parse).toList();

  String place(double value) =>
      value == value.roundToDouble() ? '${value.round()}' : '$value';

  for (final (at, game) in of('judged').indexed) {
    test('made up game $at: ${game['seats']} players', () {
      final seats = [for (var i = 0; i < (game['seats']! as int); i++) i];
      var now = CarromGame.start(
        seats,
        target: game['target']! as int,
        round: game['round']! as int,
      );
      for (final line in (game['strokes']! as List).cast<String>()) {
        final [seat, ids, flags, web] = line.split(' ');
        final player = int.parse(seat);
        final (game: after, :verdict, left: _) = flags == 'x'
            ? CarromRulebook.pass(now, player, seats)
            : CarromRulebook.stroke(now, player, (
                pocketed: idsIn(ids),
                hasTouched: flags[0] == '1',
                isStrikerIn: flags[1] == '1',
              ), seats);
        expect(said(verdict), web, reason: line);
        // What is stored comes back the same.
        now = CarromGame.fromMap(
          (jsonDecode(jsonEncode(after.toMap())) as Map).cast(),
        );
        final again = CarromVerdict.fromMap(verdict.toMap());
        expect(again.toMap(), verdict.toMap());
      }
      expect({...now.toMap(), 'f': 0}, game['last']);
    });
  }

  for (final (at, game) in of('shots').indexed) {
    test('real shots $at: ${game['seats']} players', () {
      const engine = CarromEngine();
      final count = game['seats']! as int;
      var state = engine.start(
        GameRules.carrom(players: count),
        count,
        round: game['round']! as int,
      );
      for (final line in (game['strokes']! as List).cast<String>()) {
        final [shot, ids, flags, board, web] = line.split(' / ');
        final [x, y, vx, vy] = shot.split(',').map(double.parse).toList();
        final stroke = engine.strokeOf(
          state,
          CarromShot(x: x, y: y, vx: vx, vy: vy),
        );
        expect(stroke.facts.pocketed, idsIn(ids), reason: line);
        expect(
          [
            stroke.facts.hasTouched,
            stroke.facts.isStrikerIn,
          ].map((yes) => yes ? 1 : 0).join(),
          flags,
        );
        expect(
          [
            for (final (:id, :x, :y) in stroke.board)
              '$id,${place(x)},${place(y)}',
          ].join(' '),
          board,
          reason: line,
        );
        final played = engine.play(state, stroke);
        expect(said(CarromVerdict.fromMap(played.event)), web);
        state = played.state;
      }
    });
  }
}
