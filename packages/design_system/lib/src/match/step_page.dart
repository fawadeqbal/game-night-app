import 'package:gn_design_system/src/board/page_backdrop.dart';
import 'package:gn_design_system/src/match/lit_card.dart';
import 'package:gn_design_system/src/theme/page_motion.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `.qstep`: one card on the bare felt, in the middle of the screen. Another
/// [child] fades in over the last one.
class StepPage extends StatelessWidget {
  const StepPage({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => PageBackdrop(
    child: Scaffold(
      backgroundColor: const Color(0x00000000),
      body: SafeArea(
        minimum: const EdgeInsets.all(Space.x14),
        child: PageArrival(
          child: Center(
            child: SingleChildScrollView(
              child: AnimatedSwitcher(
                duration: Motion.of(context).glow,
                child: SizedBox(
                  key: child.key,
                  width: LitCard.maxWidth,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
