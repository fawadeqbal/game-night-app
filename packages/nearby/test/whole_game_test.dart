import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_nearby/gn_nearby.dart';
import 'package:test/test.dart';

import 'party.dart';

/// Every game to its end between phones, while lines break and apps close.
void main() {
  for (final (rules, friends) in <(GameRules, List<String>)>[
    (const DoubleSixRules(), ['Sara', 'Omar']),
    (const SnakesRules(), ['Sara', 'Omar', 'Zara']),
    (const KatRules(), ['Sara']),
    (const TicTacToeRules(), ['Sara']),
    (const ArcheryRules(), ['Sara', 'Omar', 'Zara']),
    (const CarromRules(), ['Sara']),
    (const CarromRules(players: 4), ['Sara', 'Omar', 'Zara']),
  ]) {
    test('${rules.game.id} for ${friends.length + 1}', () {
      fakeAsync((time) {
        final party = Party(time, rules);
        for (final friend in friends) {
          expect(party.come(friend), isNull);
        }
        party.start();

        // What each guest saw happen, which has to be all of it, once.
        final seen = {for (final id in party.guests.keys) id: <int>[]};
        void watch(String id) => party.guests[id]!.updates.listen((update) {
          if (update case RoomHappened(:final event)
              when event.kind == 'roll') {
            seen[id]!.add(event.id);
          }
        });
        seen.keys.forEach(watch);

        final chance = Random(3);
        final made = <int>[];
        while (party.room.room.status == RoomStatus.playing) {
          expect(made.length, lessThan(900), reason: 'It never ends');
          final played = party.playOnce(chance);
          expect(played.failureOrNull, isNull);
          made.add((played.valueOrNull!['id']! as num).toInt());
          if (made.length % 7 == 3) {
            party.air.breakLines();
            time.elapse(const Duration(seconds: 4));
          }
          if (made.length == 5) {
            // The host's app was closed, and opened again.
            party.run(party.host.pause());
            time.elapse(const Duration(seconds: 2));
            party.openAgain();
            time.elapse(const Duration(seconds: 12));
          }
        }

        time.elapse(const Duration(seconds: 12));
        for (final MapEntry(key: id, value: guest) in party.guests.entries) {
          expect(guest.snapshot!.room.status, RoomStatus.finished);
          expect(
            guest.snapshot!.players.map((one) => one.score),
            party.room.players.map((one) => one.score),
          );
          expect(seen[id], made, reason: id);
        }

        // And once more.
        final seats = {
          for (final one in party.room.players) one.userId: one.seat,
        };
        for (final id in ['ali', ...party.guests.keys]) {
          expect(party.ask(id, NearbyAsk.rematch).isOk, isTrue);
        }
        expect(party.room.room.status, RoomStatus.playing);
        expect(party.room.room.round, 2);
        // Partners stay partners.
        expect({
          for (final one in party.room.players) one.userId: one.seat,
        }, seats);
        party.run(party.host.close());
        expect(
          party.guests.values.map((one) => one.snapshot),
          everyElement(isNull),
        );
      });
    });
  }
}
