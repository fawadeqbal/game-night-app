import 'package:gn_core/gn_core.dart';
import 'package:test/test.dart';

void main() {
  test('parses known names', () {
    expect(Flavor.parse('prod'), Flavor.prod);
    expect(Flavor.parse('dev'), Flavor.dev);
  });

  test('unknown or empty names fall back to dev, never prod', () {
    expect(Flavor.parse(''), Flavor.dev);
    expect(Flavor.parse('production'), Flavor.dev);
  });

  test('a build without defines is dev', () {
    expect(Flavor.current, Flavor.dev);
    expect(Flavor.current.isProd, isFalse);
  });
}
