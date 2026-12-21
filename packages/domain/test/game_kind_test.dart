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
}
