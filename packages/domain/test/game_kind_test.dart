import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

void main() {
  test('every game round-trips through its backend id', () {
    for (final kind in GameKind.values) {
      expect(GameKind.fromId(kind.id), kind);
    }
  });

  test('an unknown id is null, not a crash', () {
    expect(GameKind.fromId('chess'), isNull);
  });

  test('with coins a card table is by invitation', () {
    for (final kind in GameKind.values) {
      expect(kind.mayBePublic(hasCoins: false), isTrue);
      expect(kind.mayBePublic(hasCoins: true), !kind.hasHands);
    }
    expect(GameKind.values.where((kind) => kind.hasHands), [
      GameKind.rung,
      GameKind.callBreak,
      GameKind.bluff,
    ]);
  });

  test('Call Break counts in tenths', () {
    expect(GameKind.callBreak.scoreText(32), '3.2');
    expect(GameKind.callBreak.scoreText(0), '0.0');
    expect(GameKind.callBreak.scoreText(-30), '\u200E-3.0');
    expect(GameKind.ludo.scoreText(32), '32');
  });
}
