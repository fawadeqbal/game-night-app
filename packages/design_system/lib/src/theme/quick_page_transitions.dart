import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:material_ui/material_ui.dart';

/// How a screen comes in on Android: a short way from the side while it fades
/// in, and out the same way. Android's own takes twice as long, and a game's
/// menus are walked through quickly.
class QuickPageTransitions extends PageTransitionsBuilder {
  const QuickPageTransitions();

  /// As a part of the screen's width.
  static const double _way = .08;

  @override
  Duration get transitionDuration => Motion.open;

  @override
  Duration get reverseTransitionDuration => Motion.close;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final coming = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: coming,
      child: SlideTransition(
        position: coming.drive(
          Tween(begin: const Offset(_way, 0), end: Offset.zero),
        ),
        textDirection: Directionality.of(context),
        child: child,
      ),
    );
  }
}
