import 'dart:convert';
import 'dart:io';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

import 'archery_room.dart';

typedef _Json = Map<String, Object?>;

const _engine = ArcheryEngine();

/// Whole games that the server played by itself: by both ranges, with lost
/// arrows, wild ones, someone who leaves and equals who decide.
final _games = (jsonDecode(
  File('test/archery/server_games.json').readAsStringSync(),
) as List).cast<_Json>();

Object? _plain(Object? json) => jsonDecode(jsonEncode(json));

void main() {
  for (final (at, game) in _games.indexed) {
    test('game ${at + 1} goes as on the server, to the last digit', () {
      final rules = GameRules.fromMap(
        GameKind.archery,
        game['rules']! as _Json,
      ) as ArcheryRules;
      final seats = game['seats']! as int;
      final start = game['start']! as _Json;
      expect(
        _engine.start(rules, seats, round: game['round']! as int).turn,
        start['turn'],
      );
      var now = archeryRoom(
        rules: rules,
        seats: seats,
        turn: start['turn'] as int?,
        state: start['state']! as _Json,
      );
      for (final step in (game['steps']! as List).cast<_Json>()) {
        if (step['left'] == true) {
          now = now.copyWith(
            players: [
              for (final one in now.players)
                if (one.seat != step['s']) one,
            ],
          );
          now = _engine.write(_engine.passOn(_engine.read(now)), now);
          continue;
        }
        final said = step['e']! as _Json;
        final state = _engine.read(now);
        expect(state.turn, step['s']);
        final move = _engine.readMove(said)!;
        expect(_engine.allows(state, move), isTrue);
        final played = _engine.play(state, move);
        expect(_plain(played.event), said, reason: '${said['mv']}');
        now = _engine.write(played.state, now);
      }
      expect(now.room.status, RoomStatus.finished);
      expect(
        _plain([
          for (final one in now.players)
            {'seat': one.seat, 'score': one.score, 'state': one.state},
        ]),
        game['end'],
      );
    });
  }
}
