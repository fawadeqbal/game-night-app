import 'package:gn_data/gn_data.dart';
import 'package:test/test.dart';

void main() {
  test('a config without a key is not complete', () {
    expect(
      const BackendConfig(url: 'https://x', anonKey: '').isComplete,
      isFalse,
    );
    expect(
      const BackendConfig(url: 'https://x', anonKey: 'k').isComplete,
      isTrue,
    );
  });
}
