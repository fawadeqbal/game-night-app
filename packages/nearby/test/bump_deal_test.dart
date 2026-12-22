import 'package:gn_domain/gn_domain.dart';
import 'package:gn_nearby/gn_nearby.dart';
import 'package:test/test.dart';

void main() {
  late BumpDeal host;
  late BumpDeal guest;

  setUp(() {
    host = BumpDeal(isHost: true);
    guest = BumpDeal(isHost: false);
  });

  /// As it comes out at the other phone.
  BumpOffer sent(BumpOffer offer) => BumpOffer.read(offer.write())!;

  test('one asks and the other says yes', () {
    guest.hear(sent(host.want(GameKind.kat, isOnline: true)));
    expect(guest.theirs!.game, GameKind.kat);
    expect(guest.agreed, isNull);
    host.hear(sent(guest.want(GameKind.kat, isOnline: true)));
    expect([host.agreed, guest.agreed], [GameKind.kat, GameKind.kat]);
    expect(host.areBothOnline && guest.areBothOnline, isTrue);
  });

  test('without the internet on one phone, both know', () {
    guest.hear(sent(host.want(GameKind.kat, isOnline: true)));
    host.hear(sent(guest.want(GameKind.kat, isOnline: false)));
    expect(host.areBothOnline || guest.areBothOnline, isFalse);
  });

  for (final isHostFirst in [true, false]) {
    test('another game is a new question, ${isHostFirst ? 1 : 2}', () {
      final (first, second) = isHostFirst ? (host, guest) : (guest, host);
      second.hear(sent(first.want(GameKind.kat, isOnline: true)));
      first.hear(sent(second.want(GameKind.carrom, isOnline: true)));
      expect([first.agreed, second.agreed], [null, null]);
      expect(first.mine, isNull);
      expect(first.theirs!.game, GameKind.carrom);
      second.hear(sent(first.want(GameKind.carrom, isOnline: true)));
      expect([first.agreed, second.agreed], [GameKind.carrom, GameKind.carrom]);
    });
  }

  test('two games at the same moment: the host asks', () {
    final hosts = sent(host.want(GameKind.kat, isOnline: true));
    final guests = sent(guest.want(GameKind.carrom, isOnline: true));
    host.hear(guests);
    guest.hear(hosts);
    expect(host.mine!.game, GameKind.kat);
    expect(guest.mine, isNull);
    host.hear(sent(guest.want(GameKind.kat, isOnline: true)));
    expect([host.agreed, guest.agreed], [GameKind.kat, GameKind.kat]);
  });

  test('one game at the same moment is agreed', () {
    final hosts = sent(host.want(GameKind.kat, isOnline: true));
    final guests = sent(guest.want(GameKind.kat, isOnline: true));
    host.hear(guests);
    guest.hear(hosts);
    expect([host.agreed, guest.agreed], [GameKind.kat, GameKind.kat]);
  });

  test('reads nothing that is not an offer', () {
    expect(BumpOffer.read({'play': 'chess', 'online': true}), isNull);
    expect(BumpOffer.read({'play': 'kat'}), isNull);
    expect(BumpOffer.read({}), isNull);
  });
}
