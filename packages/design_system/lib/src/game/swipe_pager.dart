import 'dart:async';

import 'package:flutter/services.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:material_ui/material_ui.dart';

/// Cards you swipe through (`.tdeck`), with dots under them. The one in
/// the middle is the biggest; its neighbours are a little smaller.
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
  void didUpdateWidget(SwipePager old) {
    super.didUpdateWidget(old);
    // Its first card may be known only later, such as when the coins of the
    // player arrive. It goes there unless they went somewhere themselves.
    final initial = widget.initial;
    if (initial == old.initial || _current != old.initial) return;
    _current = initial;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = _controller;
      if (mounted && controller != null && controller.hasClients) {
        controller.jumpToPage(initial);
      }
    });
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
        return Transform(
          alignment: Alignment.center,
          transform: SlideLook.at(from, widget.itemWidth).transform,
          child: child,
        );
      },
      // Inside what moves, so that a swipe doesn't paint the card again.
      child: RepaintBoundary(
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
      ),
    );
  }
}

/// How a card looks at a distance from the middle of the deck: the closer, the
/// bigger. It stays flat and solid, because a card that turns or fades has to
/// be put together anew for every step of a swipe.
@immutable
final class SlideLook {
  const SlideLook._(this.transform);

  /// A card [width] wide whose middle is [from] px right of the deck's.
  factory SlideLook.at(double from, double width) {
    final d = (from / width).clamp(-1.0, 1.0);
    final scale = 1 - d.abs() * _shrink;
    return SlideLook._(
      // It stays as near to the one in the middle as a card of full size.
      Matrix4.translationValues(-d * width * _shrink / 2, 0, 0)
        ..multiply(Matrix4.diagonal3Values(scale, scale, 1)),
    );
  }

  static const double _shrink = .1;

  final Matrix4 transform;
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
