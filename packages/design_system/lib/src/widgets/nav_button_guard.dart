import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the whole app clear of Android's navigation buttons (back, home,
/// recents), and gives them a plain dark strip of their own.
///
/// It goes around every screen, sheet and message at once. To [child] the
/// screen simply ends where the buttons begin, so no page has to know of them.
/// A gesture bar is thin and see-through: the felt goes on under it, and the
/// pages keep clear of it by themselves, as on an iPhone.
class NavButtonGuard extends StatelessWidget {
  const NavButtonGuard({required this.child, super.key});

  final Widget child;

  /// Buttons take about 48 px, a gesture bar 32 at most.
  static const double _leastButtons = 40;

  /// What the buttons take of the screen. On a phone on its side they can be
  /// at the left or the right.
  static EdgeInsets _buttons(MediaQueryData media) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return EdgeInsets.zero;
    }
    double taken(double inset) => inset >= _leastButtons ? inset : 0;
    final edges = media.viewPadding;
    // With anything at the bottom, what is at the sides is a camera.
    return edges.bottom > 0
        ? EdgeInsets.only(bottom: taken(edges.bottom))
        : EdgeInsets.only(left: taken(edges.left), right: taken(edges.right));
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final buttons = _buttons(media);
    final shade = GameColors.of(context).shade;
    EdgeInsets rest(EdgeInsets insets) => EdgeInsets.fromLTRB(
      math.max(0, insets.left - buttons.left),
      insets.top,
      math.max(0, insets.right - buttons.right),
      // The keyboard's height counts from the bottom of the screen.
      math.max(0, insets.bottom - buttons.bottom),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        // Always the first, so it keeps its state when the phone turns.
        Padding(
          padding: buttons,
          child: MediaQuery(
            data: media.copyWith(
              size: buttons.deflateSize(media.size),
              padding: rest(media.padding),
              viewPadding: rest(media.viewPadding),
              viewInsets: rest(media.viewInsets),
            ),
            child: child,
          ),
        ),
        if (buttons.bottom > 0)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: buttons.bottom,
            child: _Strip(shade),
          ),
        if (buttons.left > 0)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: buttons.left,
            child: _Strip(shade),
          ),
        if (buttons.right > 0)
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: buttons.right,
            child: _Strip(shade),
          ),
      ],
    );
  }
}

/// Behind the buttons, which are white on it.
class _Strip extends StatelessWidget {
  const _Strip(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: SystemUiOverlayStyle(
      systemNavigationBarColor: color,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarContrastEnforced: false,
    ),
    child: ColoredBox(color: color),
  );
}
