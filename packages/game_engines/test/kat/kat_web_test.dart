import 'dart:convert';
import 'dart:io';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

/// Games played by the web app's rules, one for every mix of rules. Made by
/// `tools/parity/kat_games.js`.
void main() {
  const engine = KatEngine();
  final games = (jsonDecode(
    File('test/kat/web_games.json').readAsStringSync(),
  ) as List).cast<Map<String, Object?>>();

  KatRules rulesOf(Map<String, Object?> map) => KatRules(
    pieces: map['v']! as int,
    fly: map['fly']! as bool,
    take: KatTake.values.byName(map['take']! as String),
    doubleTake: map['dbl'] == 2,
    quietLimit: map['quiet']! as int,
  );

  for (final (at, game) in games.indexed) {
    final rules = rulesOf((game['rules']! as Map).cast());
    test('game $at of the web app: $rules', () {
      var state = engine.start(rules, 2);
      Map<String, Object?>? event;
      for (final turn in (game['moves']! as String).split(' ')) {
        final [move, count] = turn.split('/');
        final [from, to, ...takes] = move.split('.').map(int.parse).toList();
        expect(state.turn, isNotNull, reason: turn);
        expect(state.book.moves(state.position).length, int.parse(count));
        final played = engine.play(
          state,
          KatMove(to, from: from < 0 ? null : from, takes: takes),
        );
        state = played.state;
        event = played.event;
      }
      final last = (game['last']! as Map).cast<String, Object?>();
      expect(state.position.toMap(state.book.board.size), last);
      expect(event!['end'], game['end']);
      expect(event['win'], game['win']);
      expect(state.isOver, game['end'] != null);
    });
  }
}
