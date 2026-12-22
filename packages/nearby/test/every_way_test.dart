import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_nearby/gn_nearby.dart';
import 'package:gn_nearby/testing.dart';
import 'package:test/test.dart';

void main() {
  late PretendAir wifi;
  late PretendAir radio;
  late EveryWay every;

  setUp(() {
    wifi = PretendAir();
    radio = PretendAir();
    every = EveryWay([wifi, radio]);
  });

  const table = NearbyTable(
    id: 'near-1',
    version: 1,
    hostName: 'Ali',
    game: GameKind.kat,
    players: 1,
    places: 2,
  );

  test('a table is open on every way and found once', () async {
    final stand = (await every.host(table)).valueOrNull!;
    expect([wifi.tables.length, radio.tables.length], [1, 1]);
    final seen = await every.find().take(2).toList();
    expect(seen.last.valueOrNull, hasLength(1));

    final guests = stand.lines.take(2).toList();
    expect((await wifi.join(table)).isOk, isTrue);
    expect((await radio.join(table)).isOk, isTrue);
    expect(await guests, hasLength(2));

    await stand.close();
    expect([...wifi.tables, ...radio.tables], isEmpty);
  });

  test('one way is enough', () async {
    await radio.host(table);
    expect(
      (await every.find().firstWhere((r) => r.valueOrNull!.isNotEmpty)).isOk,
      isTrue,
    );
    expect((await every.join(table)).isOk, isTrue);
    radio.isDead = true;
    expect((await every.join(table)).failureOrNull, isA<NetworkFailure>());
  });

  test('what is still to ask for is said first', () async {
    expect(await every.access(), NearbyAccess.ready);
    radio.allowed = NearbyAccess.missing;
    expect(await every.access(), NearbyAccess.ready);
    radio
      ..allowed = NearbyAccess.mustAsk
      ..answer = NearbyAccess.refused;
    expect(await every.access(), NearbyAccess.mustAsk);
    expect(await every.askAccess(), NearbyAccess.refused);
  });
}
