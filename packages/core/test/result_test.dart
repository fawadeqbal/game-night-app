import 'package:gn_core/gn_core.dart';
import 'package:test/test.dart';

void main() {
  test('Ok maps its value', () {
    const Result<int> r = Ok(2);
    expect(r.map((v) => v * 3).fold((v) => v, (_) => -1), 6);
  });

  test('Err keeps its failure through map', () {
    const Result<int> r = Err(RuleFailure('not_your_turn'));
    final mapped = r.map((v) => v * 3);
    expect(mapped.isOk, isFalse);
    expect(
      mapped.fold((_) => '', (f) => (f as RuleFailure).code),
      'not_your_turn',
    );
  });
}
