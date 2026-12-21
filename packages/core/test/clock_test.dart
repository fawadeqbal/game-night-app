import 'package:gn_core/gn_core.dart';
import 'package:test/test.dart';

void main() {
  test('a fixed clock only moves when told to', () {
    final clock = FixedClock(DateTime.utc(2026, 12, 18, 15, 30));
    expect(clock.now(), DateTime.utc(2026, 12, 18, 15, 30));
    clock.advance(const Duration(minutes: 5));
    expect(clock.now(), DateTime.utc(2026, 12, 18, 15, 35));
  });

  test('the system clock is close to now', () {
    final gap = const SystemClock().now().difference(DateTime.now()).abs();
    expect(gap, lessThan(const Duration(seconds: 1)));
  });
}
