import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:material_ui/material_ui.dart';

/// Cards you swipe through (`.tdeck`), with dots under them. The one in
/// the middle stands up; its neighbours lean in, smaller and dimmer.
///
/// Swipe, tap a neighbour, or use the arrow keys to move.
class SwipePager extends StatefulWidget {
  const SwipePager({
    required this.count,
    required this.itemWidth,
    required this.itemBuilder,
    this.initial = 0,
    this.onChanged,
    this.onTap,
    super.key,
  });

  final int count;

  /// A card's width (`--tsw`); its neighbours show at the sides.
  final double itemWidth;

  /// Builds a card; `current` is true for the one in the middle.
  final Widget Function(
    BuildContext context,
    int index, {
    required bool current,
  })
  itemBuilder;
  final int initial;
  final ValueChanged<int>? onChanged;

  /// A tap on the card already in the middle.
  final ValueChanged<int>? onTap;

  static const double gap = 6;

  /// Room round the cards for their shadows (`.tdtrack` padding less its
  /// negative margins).
  static const above = 10.0;
  static const below = 10.0;

  @override
  State<SwipePager> createState() => _SwipePagerState();
}

class _SwipePagerState extends State<SwipePager> {
  late int _current = widget.initial;
  PageController? _controller;
  double _fraction = 0;

  /// The controller for a deck [width] wide. A new width (rotation) needs a
  /// new one, opened on the same card.
  PageController _controllerFor(double width) {
    final fraction = (widget.itemWidth + SwipePager.gap) / width;
    final old = _controller;
    if (old != null && fraction == _fraction) return old;
    _fraction = fraction;
    if (old != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
    return _controller = PageController(
      initialPage: _current,
      viewportFraction: fraction,
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= widget.count) return;
    final motion = Motion.of(context);
    if (motion.isReduced) {
      _controller!.jumpToPage(index);
    } else {
      unawaited(
        _controller!.animateToPage(
          index,
          duration: motion.swipe,
          curve: Curves.easeOut,
        ),
      );
    }
  }

  void _changed(int index) {
    setState(() => _current = index);
    widget.onChanged?.call(index);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => -1,
      LogicalKeyboardKey.arrowRight => 1,
      _ => 0,
    };
    if (step == 0) return KeyEventResult.ignored;
    // The strip runs the other way in right-to-left languages.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    _goTo(_current + (rtl ? -step : step));
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Focus(
            onKeyEvent: _onKey,
            child: LayoutBuilder(
              builder: (context, box) {
                final controller = _controllerFor(box.maxWidth);
                return PageView.builder(
                  key: ValueKey(_fraction),
                  controller: controller,
                  clipBehavior: Clip.none,
                  itemCount: widget.count,
                  onPageChanged: _changed,
                  itemBuilder: (context, i) => _slide(context, controller, i),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        // The room for them stays, so one card sits where one of many would.
        Visibility.maintain(
          visible: widget.count > 1,
          child: _Dots(count: widget.count, current: _current),
        ),
      ],
    );
  }

  Widget _slide(BuildContext context, PageController controller, int i) {
    final current = i == _current;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final page = controller.position.haveDimensions
            ? controller.page!
            : controller.initialPage.toDouble();
        final pitch = widget.itemWidth + SwipePager.gap;
        final from = (rtl ? page - i : i - page) * pitch;
        final look = SlideLook.at(from, widget.itemWidth);
        return Opacity(
          opacity: look.opacity,
          child: Transform(
            alignment: Alignment.center,
            transform: look.transform,
            child: child,
          ),
        );
      },
      child: Center(
        child: Padding(
          padding: const EdgeInsets.only(
            top: SwipePager.above,
            bottom: SwipePager.below,
          ),
          child: SizedBox(
            width: widget.itemWidth,
            child: Semantics(
              button: true,
              selected: current,
              child: GestureDetector(
                onTap: () => current ? widget.onTap?.call(i) : _goTo(i),
                child: widget.itemBuilder(context, i, current: current),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How a card looks at a distance from the middle of the deck: the closer,
/// the straighter, bigger and brighter (`look()` in the web's tableDeck).
@immutable
final class SlideLook {
  const SlideLook._(this.transform, this.opacity);

  /// A card [width] wide whose middle is [from] px right of the deck's.
  factory SlideLook.at(double from, double width) {
    final d = (from / width).clamp(-2.0, 2.0);
    final a = math.min(1, d.abs());
    // It turns about the edge nearest the middle.
    final hinge = d < 0 ? width / 2 : -width / 2;
    // The deck's 900 px perspective is centred on the deck, not the card.
    final transform = Matrix4.translationValues(-from, 0, 0)
      ..multiply(Matrix4.identity()..setEntry(3, 2, -1 / perspective))
      ..multiply(Matrix4.translationValues(from + hinge, 0, 0))
      ..rotateY(-d * 20 * math.pi / 180)
      ..multiply(Matrix4.diagonal3Values(1 - a * .14, 1 - a * .14, 1))
      ..multiply(Matrix4.translationValues(-hinge, 0, 0));
    return SlideLook._(transform, 1 - a * .42);
  }

  static const double perspective = 900;

  final Matrix4 transform;
  final double opacity;
}

/// `.tddots`: a dot per card, the current one long and gold.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final line = GameColors.of(context).line;
    return ExcludeSemantics(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 5,
        runSpacing: 5,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: Motion.of(context).fade,
              width: i == current ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == current ? GameColors.gold : line,
                borderRadius: BorderRadius.circular(Radii.pill),
              ),
            ),
        ],
      ),
    );
  }
}
