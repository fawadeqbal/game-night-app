import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

import 'harness.dart';

/// Games where everyone holds cards: the server deals, and nobody but the
/// player ever gets to read a hand.
void cardContracts() {
  late List<Player> players;
  late Player stranger;

  setUpAll(() async {
    [stranger, ...players] = await Future.wait([
      for (final name in ['Zoya', 'Ali', 'Sara', 'Omar', 'Hina'])
        Player.join(name),
    ]);
  });
  tearDownAll(
    () => Future.wait([
      for (final one in [stranger, ...players]) one.dispose(),
    ]),
  );

  Future<(String, String)> roomFor(
    List<Player> people,
    GameRules rules, {
    int stake = 0,
  }) async {
    final code = (await people.first.rooms.create(rules)).value;
    final id = (await people.first.rooms.load(code)).value!.room.id;
    if (stake > 0) (await people.first.rooms.setStake(id, stake)).value;
    for (final one in people.skip(1)) {
      (await one.rooms.join(code)).value;
    }
    return (code, id);
  }

  Future<void> begin(List<Player> people, String id) async {
    (await people.first.rooms.start(id)).value;
    for (final one in people) {
      (await one.rooms.boardReady(id)).value;
    }
  }

  /// What the phone of [one] holds of the table, and nothing of others.
  Future<RoomSnapshot> look(Player one, String code) async {
    final snapshot = (await one.rooms.load(code)).value!;
    final held = HeldCards.read(snapshot.room.state);
    final seat = snapshot.player(one.id)?.seat;
    expect(held.hands.keys.where((other) => other != seat), isEmpty);
    expect([held.rest, held.pile, held.seed], [isEmpty, isEmpty, isNull]);
    return snapshot;
  }

  for (final (engine, rules, count)
      in <(CardEngine<GameState, Object?>, GameRules, int)>[
        (const RungEngine(), const GameRules.rung(timer: 0), 4),
        (const RungEngine(), const GameRules.rung(timer: 0, isDouble: true), 4),
        (
          const CallBreakEngine(),
          const GameRules.callBreak(timer: 0, hands: 1),
          4,
        ),
        (const BluffEngine(), const GameRules.bluff(timer: 0), 3),
      ]) {
    test('a whole game of ${rules.toMap()} ${engine.kind.id}, '
        'each with their own cards', () async {
      final people = players.take(count).toList();
      final random = Random(count);
      final (code, id) = await roomFor(people, rules);
      await begin(people, id);
      final phones = {for (final one in people) one.id: await look(one, code)};
      var table = phones[people.first.id]!;
      for (var moves = 0; table.room.turnSeat != null; moves++) {
        expect(moves, lessThan(2000));
        final onTurn = people.firstWhere(
          (one) => one.id == table.turnPlayer!.userId,
        );
        final own = engine.read(phones[onTurn.id]!);
        final move = engine.choose(own, random, level: BotLevel.hard);
        final sent = switch (move) {
          RungMove() => move.toMap(),
          CallBreakMove() => move.toMap(),
          BluffMove() => move.toMap(),
          _ => throw StateError('$move'),
        };
        (await onTurn.moves.playCards(
          id,
          sent,
          seen: table.newestEvents.first,
        )).value;
        for (final one in people) {
          final before = phones[one.id]!;
          final after = await look(one, code);
          // The phone made the same of it as the server did.
          final made = engine.after(before, after.lastMove!)!;
          String told(RoomSnapshot room) =>
              '${[
                room.room.turnSeat,
                {...engine.write(engine.read(room), room).room.state}..remove(HeldCards.key),
                for (final player in room.players) player.score,
              ]}';
          if (after.room.status == RoomStatus.playing) {
            expect(told(made), told(after));
          }
          phones[one.id] = after;
        }
        table = phones[people.first.id]!;
      }
      expect(table.room.status, RoomStatus.finished);
      expect(HeldCards.read(table.room.state).hands, isEmpty);
      final record = (await people.first.history.ofRoom(id, round: 1)).value!;
      expect(record.players, hasLength(count));
      (await people.first.rooms.close(id)).value;
    });
  }

  test('nobody can ask the server for the cards', () async {
    final people = players.take(4).toList();
    final (code, id) = await roomFor(people, const GameRules.rung(timer: 0));
    await begin(people, id);
    final table = await look(people.first, code);
    final hidden = {
      for (final one in people)
        one.id: HeldCards.read((await look(one, code)).room.state)
            .hands
            .values
            .single,
    };
    expect({for (final hand in hidden.values) ...hand}, hasLength(20));
    for (final one in [stranger, ...people]) {
      final others = [
        for (final MapEntry(:key, :value) in hidden.entries)
          if (key != one.id) ...PlayingCard.codesOf(value),
      ];
      final client = one.backend.client;
      for (final read in [
        client.from('game_rooms').select('*, my_cards').eq('id', id),
        client.from('room_players').select().eq('room_id', id),
        client.from('room_events').select().eq('room_id', id),
      ]) {
        final text = '${await read}';
        for (final card in others) {
          expect(text, isNot(matches(RegExp('\\b$card\\b'))));
        }
      }
      await expectLater(client.from('card_hands').select(), throwsA(anything));
      await expectLater(
        client.schema('private').from('card_hands').select(),
        throwsA(anything),
      );
      for (final MapEntry(key: name, value: body) in {
        'my_cards': {'g': table.room.id},
        'card_choice': {'p_room': id, 'p_seat': 0, 'p_auto': true},
      }.entries) {
        await expectLater(
          client.rpc<Object?>(name, params: body),
          throwsA(anything),
          reason: name,
        );
      }
    }
    // Someone else's card, and one out of turn.
    final onTurn = people.firstWhere(
      (one) => one.id == table.turnPlayer!.userId,
    );
    final other = people.firstWhere((one) => one != onTurn);
    final call = const RungCall(CardSuit.hearts).toMap();
    expect((await other.moves.playCards(id, call)).isOk, isFalse);
    (await onTurn.moves.playCards(id, call)).value;
    expect(
      (await onTurn.moves.playCards(
        id,
        RungPlay(
          HeldCards.read((await look(other, code)).room.state)
              .hands
              .values
              .single
              .first,
        ).toMap(),
      )).isOk,
      isFalse,
    );
    for (final one in people) {
      (await one.rooms.leave(id)).value;
    }
  });

  test('Rung for coins: by invitation, and partners share the pot', () async {
    final people = players.take(4).toList();
    await Future.wait([for (final one in people) one.give(coins: 500)]);
    final (code, id) = await roomFor(
      people,
      const GameRules.rung(timer: 0),
      stake: 100,
    );
    expect(
      (await people.first.rooms.setPublic(id, public: true)).isOk,
      isFalse,
    );
    Future<int> coinsOf(Player one) async =>
        (await one.progress.mine().load()).value.balance.coins;
    final before = [for (final one in people) await coinsOf(one)];
    final prices = (await people.first.store.prices().load()).value;
    await begin(people, id);
    const engine = RungEngine();
    final random = Random(1);
    while (true) {
      final table = (await people.first.rooms.load(code)).value!;
      if (table.room.turnSeat == null) break;
      final onTurn = people.firstWhere(
        (one) => one.id == table.turnPlayer!.userId,
      );
      final own = engine.read((await onTurn.rooms.load(code)).value!);
      (await onTurn.moves.playCards(
        id,
        engine.choose(own, random).toMap(),
      )).value;
    }
    final record = (await people.first.history.ofRoom(id, round: 1)).value!;
    final gained = {
      for (final (at, one) in people.indexed)
        one.id: await coinsOf(one) - before[at] - prices.coinsPerGame,
    };
    for (final player in record.players) {
      expect(
        gained[player.userId],
        player.rank == 1 ? 100 + prices.coinsPerWin : -100,
      );
    }
    (await people.first.rooms.close(id)).value;
  });
}
