import 'package:gn_core/gn_core.dart';
import 'package:test/test.dart';

void main() {
  test('stakes are as short as they can be', () {
    expect(formatStake(500), '500');
    expect(formatStake(5000), '5K');
    expect(formatStake(2500), '2.5K');
    expect(formatStake(10000000), '10M');
  });

  test('formatShort matches the web', () {
    final cases = {
      0: '0',
      950: '950',
      9999: '9,999',
      -1250: '-1,250',
      10000: '10K',
      12345: '12.3K',
      99999: '99.9K',
      123456: '123K',
      1999999: '1.9M',
      2500000000: '2.5B',
      3000000000000: '3T',
      -45600: '-45.6K',
    };
    for (final MapEntry(key: n, value: want) in cases.entries) {
      expect(formatShort(n), want, reason: '$n');
    }
  });
}
