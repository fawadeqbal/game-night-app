import 'dart:async';
import 'dart:typed_data';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

/// Phones in a room with nothing but their radios.
final class _Room {
  final radios = <String, _Radio>{};

  _Radio phone(String name) => radios[name] = _Radio(this, name);
}

final class _Radio implements NearbyRadio {
  _Radio(this._room, this._me);

  final _Room _room;
  final String _me;
  final _events = StreamController<RadioEvent>.broadcast();
  NearbyAccess allowed = NearbyAccess.ready;
  String? showing;
  bool isLooking = false;
  int mostSent = 0;

  @override
  Future<NearbyAccess> access() async => allowed;
  @override
  Future<NearbyAccess> askAccess() async => allowed = NearbyAccess.ready;
  @override
  Stream<RadioEvent> get events => _events.stream;

  @override
  Future<void> show(String name) async {
    await stopShowing();
    showing = name;
    for (final radio in _room.radios.values) {
      if (radio.isLooking) radio._events.add(RadioFound(_me, name));
    }
  }

  @override
  Future<void> stopShowing() async {
    if (showing == null) return;
    showing = null;
    for (final radio in _room.radios.values) {
      if (radio.isLooking) radio._events.add(RadioLost(_me));
    }
  }

  @override
  Future<void> look() async {
    isLooking = true;
    for (final MapEntry(:key, :value) in _room.radios.entries) {
      if (value.showing case final name?) _events.add(RadioFound(key, name));
    }
  }

  @override
  Future<void> stopLooking() async => isLooking = false;

  @override
  Future<void> connect(String phone) async {
    final other = _room.radios[phone];
    if (other?.showing == null) return _events.add(RadioClosed(phone));
    other!._events.add(RadioConnected(_me, cameToUs: true));
    _events.add(RadioConnected(phone, cameToUs: false));
  }

  @override
  Future<void> send(String phone, Uint8List bytes) async {
    if (bytes.length > mostSent) mostSent = bytes.length;
    _room.radios[phone]?._events.add(RadioHeard(_me, bytes));
  }

  @override
  Future<void> disconnect(String phone) async {
    _room.radios[phone]?._events.add(RadioClosed(_me));
    _events.add(RadioClosed(phone));
  }
}

void main() {
  late _Radio aliRadio;
  late _Radio saraRadio;
  late RadioTransport ali;
  late RadioTransport sara;

  setUp(() {
    final room = _Room();
    aliRadio = room.phone('A1');
    saraRadio = room.phone('B2');
    ali = RadioTransport(aliRadio);
    sara = RadioTransport(saraRadio);
  });

  const table = NearbyTable(
    id: 'near-1',
    version: 1,
    hostName: 'Ali | علی',
    game: GameKind.snakes,
    players: 1,
    places: 8,
  );

  Future<NearbyTable> found([int players = 1]) async =>
      (await sara.find().firstWhere(
        (result) =>
            result.valueOrNull?.any((one) => one.players == players) ?? false,
      )).valueOrNull!.single;

  test('a table is found with all there is to know about it', () async {
    final stand = (await ali.host(table)).valueOrNull!;
    final seen = await found();
    expect(
      (seen.id, seen.hostName, seen.game, seen.places),
      ('near-1', 'Ali | علی', GameKind.snakes, 8),
    );
    await stand.show(
      const NearbyTable(
        id: 'near-1',
        version: 1,
        hostName: 'Ali',
        game: GameKind.snakes,
        players: 2,
        places: 8,
      ),
    );
    await found(2);
    expect(saraRadio.isLooking, isFalse, reason: 'Nobody looks any more');
    await stand.close();
    expect((await sara.find().first).valueOrNull, isEmpty);
  });

  test('notes of any length go both ways', () async {
    final stand = (await ali.host(table)).valueOrNull!;
    final here = (await sara.join(table)).valueOrNull!;
    final there = await stand.lines.first;
    final long = 'شاباش' * 20000;
    here
      ..send({'n': 1, 'text': long})
      ..send({'n': 2});
    expect(await there.notes.take(2).toList(), [
      {'n': 1, 'text': long},
      {'n': 2},
    ]);
    expect(saraRadio.mostSent, NearbyRadio.mostBytes);
    there.send({'n': 3});
    expect(await here.notes.first, {'n': 3});
    await there.close();
  });

  test('both hear it when one hangs up', () async {
    final stand = (await ali.host(table)).valueOrNull!;
    final here = (await sara.join(table)).valueOrNull!;
    final there = await stand.lines.first;
    final heard = there.notes.toList();
    await here.close();
    expect(await heard, isEmpty);
    // And it can be done again.
    expect((await sara.join(table)).isOk, isTrue);
  });

  test('without permission there is a clear answer', () async {
    saraRadio.allowed = NearbyAccess.mustAsk;
    expect(await sara.access(), NearbyAccess.mustAsk);
    expect((await sara.find().first).failureOrNull, isA<NetworkFailure>());
    expect((await sara.join(table)).failureOrNull, isA<NetworkFailure>());
    expect(await sara.askAccess(), NearbyAccess.ready);
    expect((await sara.find().first).isOk, isTrue);
  });
}
