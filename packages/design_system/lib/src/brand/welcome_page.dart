import 'package:gn_design_system/src/board/page_backdrop.dart';
import 'package:gn_design_system/src/brand/brand_mark.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/screen_bar.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.center.authw`: a page before there is a home to go back to. The mark on
/// top, then a card in the middle.
class WelcomePage extends StatelessWidget {
  const WelcomePage({required this.child, this.header, this.footer, super.key});

  /// Inside the card.
  final Widget child;
  final Widget? header;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return Scaffold(
      body: PageBackdrop(
        child: SingleChildScrollView(
          child: SafeArea(
            minimum: const EdgeInsets.symmetric(horizontal: Space.x16),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (header != null)
                    const Padding(
                      padding: EdgeInsets.only(
                        top: Space.x12,
                        bottom: Space.x12 + 3,
                      ),
                      child: BrandLine(),
                    ),
                  ConstrainedBox(
                    constraints: BoxConstraints(minHeight: height * .7),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: Space.x8,
                      children: [
                        ?header,
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: GamePage.narrow,
                          ),
                          child: GameCard(child: child),
                        ),
                        if (footer case final footer?)
                          Padding(
                            padding: const EdgeInsets.only(top: Space.x6),
                            child: Text(
                              footer,
                              style:
                                  GameType.body(
                                    FontSizes.small,
                                    weight: GameFonts.bold,
                                  ).copyWith(
                                    color: GameColors.onFelt.withValues(
                                      alpha: .62,
                                    ),
                                    letterSpacing: FontSizes.small * .02,
                                  ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
