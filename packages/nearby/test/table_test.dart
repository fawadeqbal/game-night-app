import 'dart:async';
import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_nearby/gn_nearby.dart';
import 'package:test/test.dart';

import 'party.dart';

void main() {
  void at(
    String what,
    void Function(FakeAsync time, Party party) body, {
    GameRules rules = const SnakesRules(),
  }) => test(what, () => fakeAsync((time) => body(time, Party(time, rules))));

  List<String> names(Party party) => [
    for (final one in party.room.players) one.name,
  ];

  group('at the door', () {
    at('friends come in with the code, and everyone sees them', (_, party) {
      expect(party.come('Sara'), isNull);
      expect(party.come('Omar', code: 'k7qx'), isNull);
      expect(names(party), ['Ali', 'Sara', 'Omar']);
      expect(party.guests['sara']!.snapshot, party.room);
      expect(party.air.tables.single.players, 3);
    });

    at('a wrong code is refused, and guessing gets a pause', (time, party) {
      for (var at = 0; at < 12; at++) {
        expect(party.come('Eve', code: 'AAAA'), NearbyRefusal.wrongCode);
      }
      expect(party.come('Eve'), NearbyRefusal.tooManyTries);
      time.elapse(const Duration(minutes: 1, seconds: 1));
      expect(party.come('Eve'), isNull);
    });

    at('a full table says so', (_, party) {
      expect(party.come('Sara'), isNull);
      expect(party.come('Omar'), NearbyRefusal.full);
    }, rules: const KatRules());

    at('nobody joins in the middle of a game', (_, party) {
      party
        ..come('Sara')
        ..start();
      expect(party.come('Omar'), NearbyRefusal.started);
    });

    at('nobody sits down in the place of someone who is here', (_, party) {
      party.come('Sara');
      expect(party.come('Sara', hasToken: false), NearbyRefusal.taken);
      expect(party.come('Ali', hasToken: false), NearbyRefusal.taken);
    });

    at('who was taken out stays out', (_, party) {
      party.come('Sara');
      final updates = <RoomUpdate>[];
      party.guests['sara']!.updates.listen(updates.add);
      party.ask('ali', NearbyAsk.kick, {'user': 'sara'});
      expect(updates.last, const RoomUpdate.gone());
      expect(names(party), ['Ali']);
      expect(party.come('Sara'), NearbyRefusal.removed);
    });

    at('a phone that says nonsense is hung up on', (time, party) {
      late NearbyLine line;
      line = party.run(party.air.join(party.host.table)).valueOrNull!;
      var isOpen = true;
      line.notes.listen((_) {}, onDone: () => isOpen = false);
      line.send({'t': 'hello', 'v': NearbyProtocol.version, 'id': 7});
      time.flushMicrotasks();
      expect(isOpen, isFalse);
      expect(names(party), ['Ali']);
    });

    at('an app of another version is told so', (time, party) {
      final line = party.run(party.air.join(party.host.table)).valueOrNull!;
      final heard = <NearbyNote>[];
      line.notes.listen(heard.add);
      line.send({'t': 'hello', 'v': 99});
      time.flushMicrotasks();
      expect(heard.single['why'], 'version');
    });
  });

  group('when a line breaks', () {
    at('a silent phone is away, and back when it speaks', (time, party) {
      party
        ..come('Sara')
        ..start();
      final updates = <RoomUpdate>[];
      party.guests['sara']!.updates.listen(updates.add);
      party.air
        ..isDead = true
        ..breakLines();
      time.elapse(const Duration(seconds: 3));
      expect(party.room.player('sara')!.isAway, isTrue);
      expect(updates.whereType<RoomUnreachable>(), hasLength(1));

      party.air.isDead = false;
      time.elapse(const Duration(seconds: 6));
      expect(party.room.player('sara')!.isAway, isFalse);
      expect(party.guests['sara']!.snapshot, party.room);
    });

    at('a move made meanwhile is played once it is back', (time, party) {
      party
        ..come('Sara')
        ..start();
      final chance = Random(1);
      while (party.room.turnPlayer!.userId != 'sara') {
        party.playOnce(chance);
      }
      final before = party.room.lastMove?.id;
      party.air.breakLines();
      expect(party.playOnce(chance).isOk, isTrue);
      expect(party.room.lastMove!.id, isNot(before));
      expect(party.room.lastMove!.userId, 'sara');
    });

    at('messages said meanwhile arrive', (time, party) {
      party.come('Sara');
      party.air
        ..isDead = true
        ..breakLines();
      party.ask('ali', NearbyAsk.say, {'kind': 'text', 'body': 'Hello?'});
      party.air.isDead = false;
      time.elapse(const Duration(seconds: 6));
      expect(party.guests['sara']!.messages.single.body, 'Hello?');
    });

    at('a question nobody answers ends', (time, party) {
      party.come('Sara');
      party.air
        ..isDead = true
        ..breakLines();
      expect(
        party.ask('sara', NearbyAsk.leave).failureOrNull,
        isA<NetworkFailure>(),
      );
    });

    at('who lost their pass gets their place with the code', (time, party) {
      party
        ..come('Sara')
        ..start();
      party.run(party.guests['sara']!.close());
      expect(party.come('Sara', hasToken: false), isNull);
      expect(party.room.players, hasLength(2));
    });
  });

  group('at the table', () {
    at('the clock is right on a phone that is ten minutes ahead', (_, party) {
      const ahead = Duration(minutes: 10);
      party
        ..come('Sara', ahead: ahead)
        ..start();
      expect(
        party.guests['sara']!.snapshot!.room.turnDeadline!.toUtc(),
        party.room.room.turnDeadline!.add(ahead).toUtc(),
      );
    });

    at('only when time is up the phones play for someone', (time, party) {
      party
        ..come('Sara')
        ..start();
      party.ask('sara', NearbyAsk.late);
      expect(party.room.lastMove, isNull);
      // Two seconds of grace, and two for "Get ready" before the first turn.
      final timer = party.room.room.rules.timer;
      time.elapse(Duration(seconds: timer + 3));
      party.ask('sara', NearbyAsk.late);
      expect(party.room.lastMove, isNull);
      time.elapse(const Duration(seconds: 2));
      party.ask('sara', NearbyAsk.late);
      final first = party.room.lastMove!;
      expect(first.data['auto'], isTrue);
      time.elapse(Duration(seconds: timer + 3));
      party.ask('sara', NearbyAsk.late);
      expect(party.room.lastMove!.id, isNot(first.id));
    });

    at('a guest cannot do what only the host may', (_, party) {
      party.come('Sara');
      for (final (what, more) in <(NearbyAsk, NearbyNote)>[
        (NearbyAsk.start, {}),
        (NearbyAsk.close, {}),
        (NearbyAsk.shuffle, {}),
        (NearbyAsk.kick, {'user': 'ali'}),
        (NearbyAsk.rename, {'name': 'Mine'}),
      ]) {
        expect(
          party.ask('sara', what, more).failureOrNull,
          isA<RuleFailure>(),
          reason: what.name,
        );
      }
    });

    at('nobody signs with another name', (time, party) {
      party.come('Sara');
      final heard = <RoomUpdate>[];
      party.host.updates.listen(heard.add);
      party.guests['sara']!.send(
        const RoomSignal.emote(emoteId: 'clap', userId: 'ali', name: 'Ali'),
      );
      time.flushMicrotasks();
      expect(
        heard.single,
        const RoomUpdate.signalled(
          RoomSignal.emote(emoteId: 'clap', userId: 'sara', name: 'Sara'),
        ),
      );
    });

    at('the last one standing wins when the other leaves', (time, party) {
      party
        ..come('Sara')
        ..start();
      expect(party.ask('sara', NearbyAsk.forfeit).isOk, isTrue);
      time.elapse(const Duration(seconds: 1));
      expect(party.room.room.status, RoomStatus.finished);
      expect(party.room.player('sara')!.forfeited, isTrue);
      expect(party.guests['sara']!.snapshot, isNull);

      party.ask('ali', NearbyAsk.reopen);
      expect(names(party), ['Ali']);
      expect(party.come('Sara', hasToken: false), isNull);
      expect(names(party), ['Ali', 'Sara']);
    });

    at('three play on when one leaves', (_, party) {
      party
        ..come('Sara')
        ..come('Omar')
        ..start();
      expect(party.ask('sara', NearbyAsk.leave).isOk, isTrue);
      expect(party.room.room.status, RoomStatus.playing);
      final chance = Random(2);
      for (var at = 0; at < 8; at++) {
        expect(party.playOnce(chance).isOk, isTrue);
      }
    });

    at('the table closes with its host', (_, party) {
      party.come('Sara');
      final updates = <RoomUpdate>[];
      party.guests['sara']!.updates.listen(updates.add);
      party.run(party.host.close());
      expect(updates.last, const RoomUpdate.gone());
      expect(party.save, isNull);
      expect(party.air.tables, isEmpty);
    });
  });

  group('for the screens', () {
    at('a room, its chat and its lobby work as online', (time, party) {
      party.come('Sara');
      final rooms = NearbyRooms(party.host);
      expect(party.run(rooms.rename('', 'Family')).isOk, isTrue);
      expect(
        party.run(rooms.setRules('', const KatRules(timer: 60))).isOk,
        isTrue,
      );
    }, rules: const KatRules());

    at('whoever starts to look gets the room and the chat first', (
      time,
      party,
    ) {
      party
        ..come('Sara')
        ..ask('ali', NearbyAsk.say, {'kind': 'text', 'body': 'Salam'});
      final seen = <RoomUpdate>[];
      final channel = NearbyChannels(party.guests['sara']!)
          .open('K7QX', userId: 'sara', name: 'Sara');
      unawaited(channel.updates.forEach(seen.add));
      time.flushMicrotasks();
      expect(seen, [isA<RoomChanged>(), isA<RoomSaid>()]);
      party.start();
      expect(seen.last, isA<RoomChanged>());
      expect(seen.whereType<RoomHappened>().single.event.kind, 'start');
    });
  });
}
