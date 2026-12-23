import 'package:gn_design_system/src/board/page_backdrop.dart';
import 'package:gn_design_system/src/theme/page_motion.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/widgets/screen_bar.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.center.authw`: a page before there is a home to go back to, with a card
/// in the middle.
class WelcomePage extends StatelessWidget {
  const WelcomePage({required this.child, super.key});

  /// Inside the card.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return Scaffold(
      body: PageBackdrop(
        child: PageArrival(
          child: SingleChildScrollView(
            child: SafeArea(
              minimum: const EdgeInsets.symmetric(horizontal: Space.x16),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: height * .7),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: GamePage.narrow,
                      ),
                      child: GameCard(child: child),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
