import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/graphics.dart';

void main() {
  /// Whether a phone counts as slow after pictures of which every [every]th is
  /// late.
  bool isSlow({required int every, int pictures = 1200}) {
    final judge = FrameJudge();
    for (var at = 1; at <= pictures; at++) {
      final time = Duration(milliseconds: at % every == 0 ? 30 : 8);
      if (judge.add(build: const Duration(milliseconds: 3), raster: time)) {
        return true;
      }
    }
    return false;
  }

  test('a phone that keeps up is left alone', () {
    expect(isSlow(every: 50), isFalse);
  });

  test('a phone that stutters gets less to draw', () {
    expect(isSlow(every: 5), isTrue);
  });

  test('one busy moment is not enough', () {
    final judge = FrameJudge();
    const fast = Duration(milliseconds: 8);
    const slow = Duration(milliseconds: 40);
    for (var at = 0; at < 1500; at++) {
      final time = at > 300 && at < 500 ? slow : fast;
      expect(judge.add(build: fast, raster: time), isFalse);
    }
  });
}
