import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_data/src/rooms/live/live_room.dart';
import 'package:gn_data/src/rooms/live/room_wire.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

/// The server's side: a room whose events a test adds to.
final class _Server implements RoomsRepository {
  final log = <RoomEvent>[];
  final chat = <RoomMessage>[];
  final here_ = <bool>[];
  bool exists = true;
  bool reachable = true;
  Duration? delay;
  int loads = 0;
  int eventReads = 0;

  void add(int id, [String kind = 'roll']) =>
      log.add(RoomEvent(id: id, kind: kind, round: 1, at: DateTime.utc(2026)));

  Future<Result<T>> _answer<T>(T Function() value) async {
    if (delay case final delay?) await Future<void>.delayed(delay);
    return reachable ? Ok(value()) : const Err(NetworkFailure('offline'));
  }

  @override
  Future<Result<RoomSnapshot?>> load(String code) {
    loads++;
    return _answer(
      () => !exists
          ? null
          : RoomSnapshot(
              room: Room(
                id: 'r1',
                code: code,
                game: GameKind.kat,
                name: 'Room',
                hostId: 'me',
                rules: const GameRules.kat(),
                status: RoomStatus.playing,
                kind: RoomKind.casual,
                round: 1,
                maxPlayers: 2,
                updatedAt: DateTime.utc(2026),
              ),
              players: const [
                RoomPlayer(userId: 'me', name: 'Me', seat: 0),
                RoomPlayer(userId: 'you', name: 'You', seat: 1),
              ],
              newestEvents: [...log.reversed.take(3).map((e) => e.id)],
            ),
    );
  }

  @override
  Future<Result<List<RoomEvent>>> events(String roomId, {required int after}) {
    eventReads++;
    return _answer(() => [...log.where((e) => e.id > after)]);
  }

  @override
  Future<Result<List<RoomMessage>>> messages(String roomId, {int after = 0}) =>
      _answer(() => [...chat.where((m) => m.id > after)]);

  @override
  Future<Result<void>> here(String roomId, {required bool looking}) {
    here_.add(looking);
    return _answer(() {});
  }

  @override
  Never noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

final class _Wire implements RoomWire {
  final sent = <(String, Json)>[];
  final tracked = <Json>[];
  int connections = 0;
  // ignore: close_sinks, the room lets go of it by cancelling.
  StreamController<WireNews>? _news;

  bool get connected => _news?.hasListener ?? false;

  void tell(WireNews news) => _news!.add(news);

  void event(int id) => tell(
    WireEvent({
      'id': id,
      'kind': 'roll',
      'round': 1,
      'created_at': '2026-01-01T00:00:00Z',
    }),
  );

  @override
  Stream<WireNews> connect(String roomId) {
    connections++;
    // ignore: close_sinks, as above.
    final news = _news = StreamController(onCancel: () async {});
    return news.stream;
  }

  @override
  void broadcast(String event, Json payload) => sent.add((event, payload));

  @override
  void track(Json presence) => tracked.add(presence);
}

void main() {
  late _Server server;
  late _Wire wire;
  late List<RoomUpdate> got;
  late LiveRoom room;

  /// Runs [body] with a room open, connected, and [got] emptied.
  void live(void Function(FakeAsync time) body, {bool watching = false}) =>
      fakeAsync((time) {
        room = LiveRoom(
          server,
          wire,
          code: 'ABC123',
          userId: watching ? 'fan' : 'me',
          name: 'Me',
          watching: watching,
        );
        final listening = room.updates.listen(got.add);
        time.flushMicrotasks();
        wire.tell(const WireUp());
        time.flushMicrotasks();
        got.clear();
        body(time);
        unawaited(listening.cancel());
        time.flushMicrotasks();
        expect(wire.connected, isFalse, reason: 'the wire is let go');
        expect(time.pendingTimers, isEmpty);
      });

  List<int> events() => [
    ...got.whereType<RoomHappened>().map((u) => u.event.id),
  ];

  setUp(() {
    server = _Server()..add(1);
    wire = _Wire();
    got = [];
  });

  test('opens on the room as it is, without replaying what came before', () {
    fakeAsync((time) {
      room = LiveRoom(
        server,
        wire,
        code: 'ABC123',
        userId: 'me',
        name: 'Me',
        watching: false,
      );
      room.updates.listen(got.add);
      time.flushMicrotasks();
      expect(got.single, isA<RoomChanged>());
      expect(wire.connections, 1);
      unawaited(room.close());
      time.flushMicrotasks();
    });
  });

  test('gives an event that came twice once, and asks for nothing extra', () {
    live((time) {
      server.add(2);
      wire
        ..event(2)
        ..event(2)
        ..tell(const WireRoomChanged());
      time.flushMicrotasks();
      expect(events(), [2]);
      expect(got.last, isA<RoomChanged>());
      expect(server.eventReads, 0);
    });
  });

  test('fetches events the wire lost, before showing the new state', () {
    live((time) {
      server
        ..add(2)
        ..add(3);
      wire
        ..event(3)
        ..tell(const WireRoomChanged());
      time.flushMicrotasks();
      expect(events(), [3, 2]);
      expect(got.last, isA<RoomChanged>());
    });
  });

  test('catches up on a long gap after reconnecting', () {
    live((time) {
      wire.tell(const WireDown());
      for (var id = 2; id <= 40; id++) {
        server.add(id);
      }
      wire.tell(const WireUp());
      time.flushMicrotasks();
      expect(events(), [for (var id = 2; id <= 40; id++) id]);
    });
  });

  test('keeps the room fresh and reconnects while the wire is down', () {
    live((time) {
      wire.tell(const WireDown());
      server.add(2);
      time.elapse(LiveRoom.beat);
      expect(events(), [2]);
      time.elapse(LiveRoom.beat * 2);
      expect(wire.connections, 2);
      wire.tell(const WireUp());
    });
  });

  test('says once that the room is out of reach, then carries on', () {
    live((time) {
      wire.tell(const WireDown());
      server.reachable = false;
      time.elapse(LiveRoom.beat * 2);
      expect(got.whereType<RoomUnreachable>(), hasLength(1));
      server
        ..reachable = true
        ..add(2);
      time.elapse(LiveRoom.beat);
      expect(events(), [2]);
      expect(got.last, isA<RoomChanged>());
    });
  });

  test('a burst of changes is two readings, not one each', () {
    live((time) {
      final before = server.loads;
      server.delay = const Duration(milliseconds: 100);
      for (var i = 0; i < 10; i++) {
        wire.tell(const WireRoomChanged());
      }
      time.elapse(const Duration(seconds: 1));
      expect(server.loads - before, 2);
      server.delay = null;
    });
  });

  test("another phone's word that the room closed is checked", () {
    live((time) {
      wire.tell(const WireBroadcast('closed', {}));
      time.flushMicrotasks();
      expect(got.whereType<RoomGone>(), isEmpty);

      server.exists = false;
      wire.tell(const WireBroadcast('closed', {}));
      time.flushMicrotasks();
      expect(got.last, const RoomUpdate.gone());
    });
  });

  test('speaks the web app\'s signals, and ignores broken ones', () {
    live((time) {
      const signals = [
        RoomSignal.rolling(seat: 1, userId: 'you'),
        RoomSignal.aim({'x': 1}),
        RoomSignal.emote(emoteId: 'gg', userId: 'you', name: 'You'),
        RoomSignal.cheer(emoji: '👏', name: 'Fan'),
        RoomSignal.voice({'t': 'hi'}),
      ];
      signals.forEach(room.send);
      for (final (event, payload) in wire.sent) {
        wire.tell(WireBroadcast(event, payload));
      }
      wire
        ..tell(const WireBroadcast('rolling', {'seat': 'x'}))
        ..tell(const WireBroadcast('emote', {}));
      time.flushMicrotasks();
      expect(got.whereType<RoomSignalled>().map((u) => u.signal), signals);
      final (event, payload) = wire.sent.first;
      expect(event, 'rolling');
      expect(payload, {'seat': 1, 'u': 'you'});
    });
  });

  test('a message the wire lost still arrives', () {
    live((time) {
      server.chat.add(_message(1));
      time.elapse(LiveRoom.beat * 4);
      expect(got.whereType<RoomSaid>().single.message.id, 1);
    });
  });

  test('old chat is marked old, and each message comes once', () {
    server.chat.add(_message(1));
    fakeAsync((time) {
      room = LiveRoom(
        server,
        wire,
        code: 'ABC123',
        userId: 'me',
        name: 'Me',
        watching: false,
      );
      room.updates.listen(got.add);
      time.flushMicrotasks();
      server.chat.add(_message(2));
      wire
        ..tell(
          const WireMessage({
            'id': 2,
            'user_id': 'you',
            'name': 'You',
            'kind': 'text',
            'body': 'Hi',
            'created_at': '2026-01-01T00:00:00Z',
          }),
        )
        ..tell(const WireUp());
      time.flushMicrotasks();
      expect(got.whereType<RoomSaid>().map((u) => (u.message.id, u.old)), [
        (1, true),
        (2, false),
      ]);
      unawaited(room.close());
      time.flushMicrotasks();
    });
  });

  test('lists who is watching, not who is playing', () {
    live((time) {
      expect(wire.tracked, [
        {'w': true, 'n': 'Me'},
      ]);
      wire.tell(
        const WirePresence({
          'you': {'n': 'You'},
          'fan': {'n': 'Me'},
          'x': {},
        }),
      );
      time.flushMicrotasks();
      expect(
        got.last,
        const RoomUpdate.watchers([
          RoomWatcher(userId: 'fan', name: 'Me'),
          RoomWatcher(userId: 'x', name: 'A fan'),
        ]),
      );
      expect(server.here_, isEmpty);
    }, watching: true);
  });

  test('tells the server when the player looks away and comes back', () {
    live((time) {
      expect(server.here_, [true]);
      room.setVisible(visible: false);
      final loads = server.loads;
      time.elapse(LiveRoom.beat * 10);
      expect(server.here_, [true, false]);
      expect(server.loads, loads, reason: 'nothing is read in the background');
      server.add(2);
      room.setVisible(visible: true);
      time.flushMicrotasks();
      expect(server.here_, [true, false, true]);
      expect(events(), [2]);
      time.elapse(LiveRoom.beat * 3);
      expect(server.here_, hasLength(4));
    });
    expect(server.here_.last, isFalse);
  });
}

RoomMessage _message(int id) => RoomMessage(
  id: id,
  userId: 'you',
  name: 'You',
  kind: RoomMessageKind.text,
  body: 'Hi',
  at: DateTime.utc(2026),
);
