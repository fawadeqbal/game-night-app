import 'dart:async';

import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

import 'harness.dart';

void liveContracts() {
  late Player ali;
  late Player sara;

  setUpAll(() async {
    [ali, sara] = await Future.wait([Player.join('Ali'), Player.join('Sara')]);
  });
  tearDownAll(() => Future.wait([ali.dispose(), sara.dispose()]));

  test('both phones see who is online and what they do', () async {
    ali.online.tell(const Doing(DoingWhat.play, game: GameKind.carrom));
    final hers = sara.online.watch().listen((_) {});
    final seen = await ali.online
        .watch()
        .firstWhere(
          (online) =>
              online != null &&
              online.players.keys.toSet().containsAll([ali.id, sara.id]),
        )
        .timeout(const Duration(seconds: 30));
    expect(seen!.players[ali.id]!.what.isPlaying, isTrue);
    expect(seen.players[sara.id], const Doing(DoingWhat.menu));
    await hers.cancel();
  });

  test('a room is followed live by both phones', () async {
    final code = (await ali.rooms.create(const GameRules.snakes())).value;
    final mine = <RoomUpdate>[];
    final news = StreamController<RoomUpdate>.broadcast();
    final channel = ali.channels.open(code, userId: ali.id, name: ali.name);
    final listening = channel.updates.listen((update) {
      mine.add(update);
      news.add(update);
    });
    Future<void> until(
      String what,
      bool Function(RoomUpdate update) seen,
    ) async {
      if (mine.any(seen)) return;
      await news.stream
          .firstWhere(seen)
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () => fail('Never saw $what. Saw:\n${mine.join('\n')}'),
          );
    }

    await until('the room', (u) => u is RoomChanged);
    (await sara.rooms.join(code)).value;
    await until(
      'two players',
      (u) => u is RoomChanged && u.snapshot.players.length == 2,
    );
    await until(
      'Sara joining',
      (u) => u is RoomHappened && u.event.kind == 'join',
    );

    final hers = sara.channels.open(code, userId: sara.id, name: sara.name);
    final herUpdates = StreamIterator(hers.updates);
    await herUpdates.moveNext();
    final id = (herUpdates.current as RoomChanged).snapshot.room.id;
    (await sara.rooms.say(id, RoomMessageKind.emote, '👏')).value;
    await until('the emote', (u) => u is RoomSaid && u.message.body == '👏');

    // A signal is lost when a phone isn't connected yet, so it's repeated, as
    // aiming is in a game.
    const signal = RoomSignal.aim({'x': 1});
    final repeat = Timer.periodic(
      const Duration(milliseconds: 300),
      (_) => hers.send(signal),
    );
    await until('the signal', (u) => u is RoomSignalled && u.signal == signal);
    repeat.cancel();

    (await ali.rooms.close(id)).value;
    await until('the room closing', (u) => u is RoomGone);
    await herUpdates.cancel();
    await listening.cancel();
    await news.close();
  });

  test('friends and the inbox say when something changed', () async {
    final heard = <String>[];
    final listening = [
      sara.friends.changes().listen((_) => heard.add('friends')),
      sara.inbox.changes().listen((_) => heard.add('inbox')),
    ];
    // Both speak up when they connect. Wait for that to be over.
    await Future<void>.delayed(const Duration(seconds: 4));
    expect(heard, containsAll(['friends', 'inbox']));
    heard.clear();
    await ali.friends.request(sara.id, name: sara.name);
    await ali.sendActions();
    for (var n = 0; n < 100 && heard.toSet().length < 2; n++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    expect(heard, containsAll(['friends', 'inbox']));
    await Future.wait([for (final l in listening) l.cancel()]);
  });
}
