import 'package:gn_design_system/src/board/page_backdrop.dart';
import 'package:gn_design_system/src/brand/brand_mark.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/waiting.dart';
import 'package:material_ui/material_ui.dart';

/// `#splash`: the mark, the name and the dice until the app is ready. It goes
/// on from the phone's own launch screen, which has the same mark.
class StartPage extends StatelessWidget {
  const StartPage({required this.loading, required this.credit, super.key});

  /// "Loading…"
  final String loading;

  /// Who made it.
  final String credit;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PageBackdrop(
      child: SafeArea(
        minimum: const EdgeInsets.all(Space.x18),
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: Space.x8,
                  children: [
                    const BrandMark(size: 88),
                    Text(
                      'Game Night',
                      style: GameType.display(38).copyWith(
                        color: GameColors.onFelt,
                        shadows: [cssTextShadow(3, 0, const Color(0x33000000))],
                      ),
                    ),
                    LoadingDice(loading),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Text(
                credit,
                textAlign: TextAlign.center,
                style: GameType.body(
                  FontSizes.small,
                  weight: GameFonts.bold,
                ).copyWith(color: GameColors.onFelt.withValues(alpha: .7)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
