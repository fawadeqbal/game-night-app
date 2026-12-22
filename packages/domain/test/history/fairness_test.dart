import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

void main() {
  test('a few dice prove nothing', () {
    expect([20, 20, 20, 20, 20, 19].verdict, FairnessVerdict.tooFew);
  });

  test('near even is fair, and a loaded die is not', () {
    expect([170, 165, 181, 160, 172, 168].verdict, FairnessVerdict.fair);
    expect([300, 140, 140, 140, 140, 140].verdict, FairnessVerdict.uneven);
  });

  test('shares add up to one', () {
    final shares = [1, 2, 3, 4, 5, 5].shares;
    expect(shares.first, .05);
    expect(shares.reduce((a, b) => a + b), closeTo(1, 1e-9));
  });
}
