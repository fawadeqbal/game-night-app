import 'dart:async';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:test/test.dart';

import 'fake_app.dart';

void main() {
  late FakeApp app;
  late SyncEngine engine;
  late StreamController<void> live;

  /// How each job ends, in turn. A job with nothing left ends well.
  late Map<String, List<Future<Result<Object?>> Function()>> ends;
  late List<String> ran;

  SyncJob job(String name) => (
    name: name,
    freshFor: const Duration(minutes: 1),
    run: () {
      ran.add(name);
      final next = ends[name];
      return next == null || next.isEmpty
          ? Future.value(const Ok(null))
          : next.removeAt(0)();
    },
  );

  setUp(() {
    app = FakeApp();
    live = StreamController.broadcast();
    ends = {};
    ran = [];
    engine = SyncEngine(
      auth: app.auth,
      connectivity: app.network,
      copies: app.copies,
      jobs: [for (final name in 'abcdef'.split('')) job(name)],
      signals: [
        (listen: () => live.stream, jobs: {'b', 'c'}),
      ],
      clock: app.clock,
    );
  });
  tearDown(() async {
    await engine.stop();
    await live.close();
    await app.dispose();
  });

  Future<void> settle() async {
    for (var n = 0; n < 5; n++) {
      await pumpEventQueue();
    }
  }

  Future<void> open() async {
    await app.signIn('me');
    engine.start();
    await settle();
  }

  test('opening the app renews everything, most wanted first', () async {
    await open();
    expect(ran, ['a', 'b', 'c', 'd', 'e', 'f']);
  });

  test('a copy from the future is renewed', () async {
    await open();
    ran.clear();
    app.clock.advance(const Duration(days: -1));
    await engine.syncStale();
    await settle();
    expect(ran, hasLength(6));
  });

  test('coming back renews only what is old', () async {
    await open();
    ran.clear();
    app.clock.advance(const Duration(seconds: 30));
    await engine.syncStale();
    await settle();
    expect(ran, isEmpty);
    app.clock.advance(const Duration(seconds: 31));
    await engine.syncStale();
    await settle();
    expect(ran, hasLength(6));
  });

  test('a player who asks gets everything, and waits for it', () async {
    await open();
    ran.clear();
    final slow = Completer<Result<Object?>>();
    ends['f'] = [() => slow.future];
    var isDone = false;
    unawaited(engine.syncAll().then((_) => isDone = true));
    await settle();
    expect(ran, hasLength(6));
    expect(isDone, isFalse);
    slow.complete(const Ok(null));
    await settle();
    expect(isDone, isTrue);
  });

  test('without a connection there is nothing to wait for', () async {
    await open();
    ran.clear();
    app.network.isOnline = false;
    await engine.syncAll();
    expect(ran, isEmpty);
  });

  test('news from the server renews what it is about', () async {
    await open();
    ran.clear();
    live.add(null);
    await settle();
    expect(ran, ['b', 'c']);
  });

  test('an action renews what it changed', () async {
    await open();
    ran.clear();
    app.copies.changed({'d', 'not a job'});
    await settle();
    expect(ran, ['d']);
  });

  test('asked for many times while it runs, a job runs once more', () async {
    await open();
    ran.clear();
    final slow = Completer<Result<Object?>>();
    ends['a'] = [() => slow.future];
    engine.request('a');
    await settle();
    engine
      ..request('a')
      ..request('a')
      ..request('a');
    await settle();
    expect(ran, ['a']);
    slow.complete(const Ok(null));
    await settle();
    expect(ran, ['a', 'a']);
  });

  test('all start together, so they can share a trip', () async {
    final slow = Completer<Result<Object?>>();
    for (final name in 'abcdef'.split('')) {
      ends[name] = [() => slow.future];
    }
    await open();
    expect(ran, hasLength(6));
    slow.complete(const Ok(null));
    await settle();
    expect(ran, hasLength(6));
  });

  test('without a connection jobs wait for it', () async {
    app.network.isOnline = false;
    await open();
    expect(ran, isEmpty);
    app.network.set(online: true);
    await settle();
    expect(ran, hasLength(6));
  });

  test('a job the connection let down is not taken as done', () async {
    ends['a'] = [() async => const Err(NetworkFailure())];
    ends['b'] = [() async => const Err(RuleFailure('no'))];
    await open();
    expect(await engine.marks.read('a'), isNull);
    expect(await engine.marks.read('b'), isNull);
    expect(await engine.marks.read('c'), isNotNull);
  });

  group('players', () {
    Future<Object?> saved() async =>
        (await app.copies.documents.read('a'))?.body;

    test('the same player finds their copies again', () async {
      await engine.marks.claimFor('me');
      await app.copies.documents.save('a', 1);
      await open();
      expect(await saved(), 1);
    });

    test('signing out wipes them and stops the sync', () async {
      await open();
      await app.copies.documents.save('a', 1);
      await app.signOut();
      await settle();
      expect(await saved(), isNull);
      ran.clear();
      live.add(null);
      engine.request('a');
      await settle();
      expect(ran, isEmpty);
    });

    test('another player starts with nothing', () async {
      await open();
      await app.copies.documents.save('a', 1);
      ran.clear();
      await app.signIn('sara');
      await settle();
      expect(await saved(), isNull);
      expect(ran, hasLength(6));
    });

    test('copies nobody renewed for a month go', () async {
      await engine.marks.claimFor('me');
      await app.copies.documents.save('a', 1);
      app.clock.advance(const Duration(days: 31));
      await open();
      expect(await saved(), isNull);
    });
  });
}
