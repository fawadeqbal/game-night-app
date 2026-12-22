import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_data/src/nearby/wifi_stand.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_nearby/gn_nearby.dart';
import 'package:test/test.dart';

/// A network where all phones are this one.
final class _Network implements LocalNetwork {
  final _up = <String, int>{};
  final _changes = StreamController<void>.broadcast();
  bool isAllowed = true;
  String? routerAddress;

  List<NetworkSpot> get _spots => [
    for (final port in _up.values)
      // The first one leads nowhere, as some do on a real phone.
      (addresses: ['127.0.0.2.invalid', '127.0.0.1'], port: port),
  ];

  @override
  Future<Future<void> Function()> show(String name, {required int port}) async {
    if (!isAllowed) throw const SocketException('Not allowed');
    _up[name] = port;
    _changes.add(null);
    return () async {
      if (_up[name] != port) return;
      _up.remove(name);
      _changes.add(null);
    };
  }

  @override
  Stream<List<NetworkSpot>> find() async* {
    if (!isAllowed) throw const SocketException('Not allowed');
    yield _spots;
    yield* _changes.stream.map((_) => _spots);
  }

  @override
  Future<String?> router() async => routerAddress;

  /// Whether connections go over the Wi-Fi now, and how many did.
  int onWifi = 0;
  int overWifiCount = 0;

  @override
  Future<T> overWifi<T>(Future<T> Function() work) async {
    onWifi++;
    overWifiCount++;
    try {
      return await work();
    } finally {
      onWifi--;
    }
  }
}

void main() {
  late _Network network;
  late WifiTransport wifi;

  setUp(() {
    network = _Network();
    wifi = WifiTransport(network);
  });

  const table = NearbyTable(
    id: 'near-1',
    version: 1,
    hostName: 'علی',
    game: GameKind.carrom,
    players: 1,
    places: 4,
  );

  Future<NearbyStand> open() async {
    final stand = (await wifi.host(table)).valueOrNull!;
    addTearDown(stand.close);
    return stand;
  }

  Future<NearbyTable> found(bool Function(NearbyTable table) test) async =>
      (await wifi.find().firstWhere(
        (result) => result.valueOrNull?.any(test) ?? false,
      )).valueOrNull!.single;

  test('a table is found, and shows who sat down since', () async {
    final stand = await open();
    final seen = await found((one) => one.id == 'near-1');
    expect(seen.hostName, 'علی');
    expect(seen.places, 4);
    await stand.show(
      const NearbyTable(
        id: 'near-1',
        version: 1,
        hostName: 'علی',
        game: GameKind.carrom,
        players: 2,
        places: 4,
      ),
    );
    expect((await found((one) => one.players == 2)).players, 2);
  });

  test('a table that closed goes away', () async {
    final stand = await open();
    final counts = <int>[];
    final gone = Completer<void>();
    final looking = wifi.find().listen((result) {
      counts.add(result.valueOrNull!.length);
      if (counts.contains(1) && counts.last == 0) gone.complete();
    });
    await found((_) => true);
    await stand.close();
    await gone.future;
    await looking.cancel();
  });

  test('a hotspot is asked even when no name goes round', () async {
    network
      ..isAllowed = false
      ..routerAddress = '127.0.0.1';
    final stand = await open() as WifiStand;
    if (stand.port != WifiStand.usualPort) return;
    expect((await found((_) => true)).id, 'near-1');
  });

  test('every connection goes over the Wi-Fi', () async {
    await open();
    await found((_) => true);
    expect(network.overWifiCount, greaterThan(0));
    expect((await wifi.join(table)).isOk, isTrue);
    expect(network.onWifi, 0);
  });

  test('says so when it may not look', () async {
    network.isAllowed = false;
    final results = await wifi.find().take(2).toList();
    expect(results.last, isA<Err<List<NearbyTable>>>());
  });

  test('notes go both ways, whole and in order', () async {
    final stand = await open();
    await found((_) => true);
    final here = (await wifi.join(table)).valueOrNull!;
    final long = 'شاباش' * 20000;
    here
      ..send({'n': 1, 'text': long})
      ..send({'n': 2});
    final there = await stand.lines.first;
    there.send({'n': 3});
    expect(await here.notes.first, {'n': 3});
    final heard = await there.notes.take(2).toList();
    expect(heard, [
      {'n': 1, 'text': long},
      {'n': 2},
    ]);
    await here.close();
  });

  test('only looking is not coming in', () async {
    final stand = await open();
    var guests = 0;
    stand.lines.listen((_) => guests++);
    await found((_) => true);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(guests, 0);
  });

  test('something that is no app of ours is hung up on', () async {
    final stand = await open() as WifiStand;
    final socket = await Socket.connect('127.0.0.1', stand.port);
    socket.write('GET / HTTP/1.1\r\n\r\n');
    await socket.drain<void>();
    socket.destroy();
  });

  test('nobody is there: a clear answer', () async {
    expect((await wifi.join(table)).failureOrNull, isA<NetworkFailure>());
  });

  test('a whole game over the network, with a phone that moves on', () async {
    NearbySave? save = (
      snapshot: NearbyReferee.open(
        id: table.id,
        code: 'K7QX',
        name: 'Table',
        rules: const KatRules(),
        host: const RoomPlayer(userId: 'ali', name: 'Ali', seat: 0),
        at: DateTime.now(),
      ),
      messages: const [],
      tokens: const {},
    );
    Future<NearbyHost> openHost() async {
      final host = NearbyHost(
        save!,
        engines: GameEngines(const [KatEngine()]),
        clock: const SystemClock(),
        onSave: (now) => save = now,
      );
      await host.open((await wifi.host(host.table)).valueOrNull!);
      return host;
    }

    var host = await openHost();
    final guest = NearbyGuest(
      userId: 'sara',
      name: 'Sara',
      code: 'K7QX',
      connect: () => wifi.join(host.table),
      clock: const SystemClock(),
    );
    expect((await guest.join()).isOk, isTrue);
    await host.ask(NearbyAsk.start);

    final chance = Random(4);
    const engine = KatEngine();
    var moves = 0;
    while (host.snapshot!.room.status == RoomStatus.playing) {
      final NearbySeat seat = host.snapshot!.turnPlayer!.userId == 'ali'
          ? host
          : guest;
      final move = engine.choose(engine.read(host.snapshot!), chance);
      final played = await NearbyMoves(seat).moveKat('', move.toMap());
      expect(played.failureOrNull, isNull);
      if (++moves == 4) {
        await host.pause();
        host = await openHost();
        while (host.snapshot!.player('sara')!.isAway) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      }
    }
    while (guest.snapshot!.room.status == RoomStatus.playing) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(moves, greaterThan(4));
    await guest.close();
    await host.close();
  });
}
