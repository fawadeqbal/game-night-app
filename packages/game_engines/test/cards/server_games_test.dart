import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

import 'card_room.dart';

typedef _Json = Map<String, Object?>;

const _engines = <GameKind, CardEngine<GameState, Object?>>{
  GameKind.rung: RungEngine(),
  GameKind.callBreak: CallBreakEngine(),
  GameKind.bluff: BluffEngine(),
};

/// Whole games that the server played by itself, with every hand: eight of
/// them, by all the rules there are.
final _games = [
  for (final game in jsonDecode(
    File('test/cards/server_games.json').readAsStringSync(),
  ) as List)
    (game! as Map).cast<String, Object?>(),
];

/// What the server holds, as the engine of a referee reads it.
RoomSnapshot _snapshot(RoomSnapshot room, _Json json, {Object? hidden}) =>
    room.copyWith(
      room: room.room.copyWith(
        turnSeat: (json['turn'] as num?)?.toInt(),
        status: json['turn'] == null ? RoomStatus.finished : RoomStatus.playing,
        state: {
          ...(json['state']! as Map).cast<String, Object?>(),
          if (hidden != null)
            HeldCards.key: {
              ...(hidden as Map).cast<String, Object?>(),
              'seed': 1,
            },
        },
      ),
      players: [
        for (final (at, one) in (json['players']! as List).indexed)
          room.players[at].copyWith(
            score: ((one as Map)['score'] as num).toInt(),
            state: (one['state'] as Map).cast(),
          ),
      ],
    );

Object? _plain(Object? json) => jsonDecode(jsonEncode(json));

void main() {
  for (final (at, game) in _games.indexed) {
    final kind = GameKind.values.firstWhere((one) => one.id == game['game']);
    final engine = _engines[kind]!;
    final start = game['start']! as _Json;
    final rules = GameRules.fromMap(kind, start['rules']! as _Json);
    final seats = (start['players']! as List).length;
    final empty = cardRoom(rules, seats);
    final steps = (game['steps']! as List).cast<_Json>();
    String written(RoomSnapshot room) =>
        jsonEncode(publicOf(engine.write(engine.read(room), room)));

    test('$kind ${at + 1}: starts as the server does', () {
      final round = (start['round']! as num).toInt();
      expect(
        jsonEncode(
          publicOf(
            engine.write(engine.start(rules, seats, round: round), empty),
          ),
        ),
        written(_snapshot(empty, start)),
      );
    });

    test('$kind ${at + 1}: goes as on the server, card for card', () {
      var now = _snapshot(empty, start, hidden: start['hidden']);
      for (final step in steps) {
        final state = engine.read(now);
        expect(now.room.turnSeat, step['s']);
        final sent = step['m']! as _Json;
        final move = switch ((engine.readMove({'n': 0, ...sent}), sent)) {
          (BluffPlay(:final rank), {'cards': final Object cards}) => BluffPlay(
            PlayingCard.listOf(cards),
            rank,
          ),
          (final move, _) => move,
        };
        expect(engine.allows(state, move), isTrue, reason: '$sent');
        final played = engine.play(state, move);
        final said = {...step['e']! as _Json};
        // What the server leaves out when it is nothing.
        final event = {...played.event};
        for (final map in [said, event]) {
          map.removeWhere((_, value) => value == null || value == false);
        }
        expect(_plain(event), said, reason: '$kind after $sent');
        now = engine.write(played.state, now);
        if (step['after'] case final Map<String, Object?> after) {
          final theirs = _snapshot(empty, after);
          if (now.room.turnSeat == null) {
            expect(theirs.room.turnSeat, isNull);
            expect(
              _plain(publicOf(now)['players']),
              after['players'],
              reason: 'the end of it',
            );
          } else {
            expect(
              jsonDecode(written(now)),
              jsonDecode(written(theirs)),
              reason: 'after $sent',
            );
          }
        }
        if (step['hidden'] case final Object hidden) {
          now = _snapshot(empty, step['after']! as _Json, hidden: hidden);
        }
      }
      expect(now.room.status, RoomStatus.finished);
    });

    test('$kind ${at + 1}: every phone can follow it with its own cards', () {
      var now = _snapshot(empty, start, hidden: start['hidden']);
      final phones = <int?, RoomSnapshot>{
        for (final seat in [null, for (var at = 0; at < seats; at++) at])
          seat: shownTo(seat, now),
      };
      var lost = 0;
      for (final step in steps) {
        final state = engine.read(now);
        final sent = step['m']! as _Json;
        now = engine.write(
          engine.play(state, switch (engine.readMove({'n': 0, ...sent})) {
            BluffPlay(:final rank) => BluffPlay(
              PlayingCard.listOf(sent['cards']),
              rank,
            ),
            final move => move,
          }).state,
          now,
        );
        if (step['hidden'] case final Object hidden) {
          now = _snapshot(empty, step['after']! as _Json, hidden: hidden);
        }
        final event = RoomEvent(
          id: 1,
          kind: 'roll',
          round: 1,
          at: DateTime.utc(2027),
          seat: (step['s']! as num).toInt(),
          data: step['e']! as _Json,
        );
        for (final seat in phones.keys.toList()) {
          final after = engine.after(phones[seat]!, event);
          expect(after, isNotNull, reason: 'seat $seat: $sent');
          expect(written(after!), written(now), reason: 'seat $seat: $sent');
          final known = HeldCards.read(after.room.state);
          expect(known.hands.keys.where((one) => one != seat), isEmpty);
          // New cards, and those someone had to take, come from the server.
          final own = shownTo(seat, now);
          if (jsonEncode(own.room.state) != jsonEncode(after.room.state)) {
            lost++;
          }
          phones[seat] = own;
        }
      }
      expect(lost, lessThan(steps.length));
    });
  }

  for (final engine in _engines.values) {
    test('${engine.kind}: no way to play back a game with hidden hands', () {
      final rules = GameRules.of(engine.kind);
      final record = GameRecord(
        id: 'g',
        game: engine.kind,
        roomName: 'Cards',
        round: 1,
        rules: rules,
        finishedAt: DateTime.utc(2027),
        players: [
          for (var seat = 0; seat < 4; seat++)
            GameRecordPlayer(
              userId: '$seat',
              name: 'P$seat',
              seat: seat,
              score: 1,
              rank: 1,
            ),
        ],
      );
      expect(GameReplay.of(record, engine), isNull);
    });

    for (final level in BotLevel.values) {
      test('${engine.kind}: whole games of computers, ${level.name}', () {
        for (var seed = 0; seed < 12; seed++) {
          final random = Random(seed);
          final players = engine.kind == GameKind.bluff ? 3 + seed % 4 : 4;
          var state = engine.deal(
            engine.start(GameRules.of(engine.kind), players, round: seed + 1),
            random,
          );
          final room = cardRoom(GameRules.of(engine.kind), players);
          var moves = 0;
          while (state.turn != null) {
            expect(++moves, lessThan(4000), reason: 'It never ends');
            // A computer player sees no more than a person in its seat.
            final own = engine.read(
              shownTo(state.turn, engine.write(state, room)),
            );
            final move = engine.choose(own, random, level: level);
            expect(engine.allows(state, move), isTrue, reason: '$move');
            final late = engine.standIn(own, random);
            expect(engine.allows(state, late), isTrue, reason: 'late: $late');
            state = engine.play(state, move).state;
          }
          expect(state.places, hasLength(players));
          expect(state.places!.values, contains(1));
        }
      });
    }
  }
}
