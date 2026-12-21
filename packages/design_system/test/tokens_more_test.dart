import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('a CSS shadow blurs with the same sigma as the browser', () {
    for (final blur in [14.0, 24, 36, 50]) {
      final s = cssShadow(0, 0, blur.toDouble(), const Color(0xFF000000));
      expect(s.blurSigma, closeTo(blur / 2, 1e-9));
    }
    expect(cssShadow(0, 5, 0, const Color(0xFF000000)).blurRadius, 0);
  });

  test('card padding is clamp(18px, 3vw, 28px)', () {
    expect(Surfaces.cardPadding(390), 18);
    expect(Surfaces.cardPadding(800), 24);
    expect(Surfaces.cardPadding(1400), 28);
  });

  testWidgets('reduced motion turns every timing to zero', (tester) async {
    late Motion motion;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Builder(
          builder: (context) {
            motion = Motion.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(motion.isReduced, isTrue);
    expect([
      motion.press,
      motion.fade,
      motion.glow,
      motion.sheet,
    ], everyElement(Duration.zero));
    expect(Motion.full.press, const Duration(milliseconds: 120));
  });
}
