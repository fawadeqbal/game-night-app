import 'dart:convert';

import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

void main() {
  final at = DateTime.utc(2026, 12, 22, 9, 30);

  Object? there(Object? json) => jsonDecode(jsonEncode(json));

  test('a room comes back as it was', () {
    final move = RoomEvent(
      id: 41,
      kind: 'roll',
      round: 2,
      at: at,
      userId: 'sara',
      seat: 1,
      data: const {
        'dice': [6, 6],
      },
    );
    for (final rules in const [
      DoubleSixRules(),
      SnakesRules(),
      KatRules(),
      CarromRules(players: 4),
    ]) {
      final snapshot = RoomSnapshot(
        room: Room(
          id: 'near-1',
          code: 'K7QX',
          game: rules.game,
          name: "Ali's table",
          hostId: 'ali',
          rules: rules,
          status: RoomStatus.playing,
          kind: RoomKind.casual,
          round: 2,
          maxPlayers: 4,
          updatedAt: at,
          turnSeat: 1,
          turnDeadline: at.add(const Duration(seconds: 30)),
          state: const {'left': 3, 'draw': null},
        ),
        players: const [
          RoomPlayer(userId: 'ali', name: 'Ali', seat: 0, score: 14),
          RoomPlayer(
            userId: 'sara',
            name: 'سارہ',
            seat: 1,
            missedTurns: 2,
            forfeited: true,
            state: {'place': 1},
          ),
        ],
        lastMove: move,
        newestEvents: const [41, 40],
      );
      expect(RoomJson.snapshot(there(RoomJson.ofSnapshot(snapshot))), snapshot);
    }
  });

  test('a message comes back as it was', () {
    final message = RoomMessage(
      id: 7,
      userId: 'ali',
      name: 'Ali',
      kind: RoomMessageKind.values.last,
      body: 'Shabash!',
      at: at,
    );
    expect(RoomJson.message(there(RoomJson.ofMessage(message))), message);
  });

  test('signals come back as they were, unknown ones are left out', () {
    for (final signal in const [
      RoomSignal.rolling(seat: 1, userId: 'ali'),
      RoomSignal.aim({'x': 1.5}),
      RoomSignal.emote(emoteId: 'clap', userId: 'ali', name: 'Ali'),
      RoomSignal.cheer(emoji: '🎉', name: 'Ali'),
      RoomSignal.voice({'sdp': 'x'}),
      RoomSignal.closed(),
    ]) {
      expect(RoomJson.signal(there(RoomJson.ofSignal(signal))), signal);
    }
    expect(RoomJson.signal({'k': 'from-tomorrow'}), isNull);
  });
}
