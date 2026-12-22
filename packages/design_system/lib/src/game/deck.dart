import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/game/swipe_pager.dart';
import 'package:gn_design_system/src/game/table_card.dart';
import 'package:gn_design_system/src/tokens/breakpoints.dart';

/// The [TableCard]s in the middle of a page (`.tpd`), as big as the room
/// allows, with the dots close under them. A picture never needs scrolling to.
class CardDeck extends StatelessWidget {
  const CardDeck({
    required this.count,
    required this.cardBuilder,
    this.initial = 0,
    this.onChanged,
    this.onTap,
    this.isGames = false,
    this.hasStatus = false,
    super.key,
  });

  final int count;
  final Widget Function(
    BuildContext context,
    int index, {
    required bool current,
  })
  cardBuilder;
  final int initial;
  final ValueChanged<int>? onChanged;
  final ValueChanged<int>? onTap;

  /// Games to pick, not tables.
  final bool isGames;

  /// Some card has a line under its numbers.
  final bool hasStatus;

  static const double _dots = 16;
  static const _around = SwipePager.above + SwipePager.below + _dots;
  static const double _least = 180;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final text = MediaQuery.textScalerOf(context);
    double heightFor(double width) =>
        TableCard.heightFor(width, text, isGame: isGames, hasStatus: hasStatus);
    return LayoutBuilder(
      builder: (context, box) {
        final wide = width >= Breakpoints.tablet;
        final most = wide
            ? math.min(width * .6, isGames ? 460.0 : 440.0)
            : math.min(width * .84, isGames ? 360.0 : 350.0);
        // What is left of the height for the picture, at its 16 by 10.
        final spare = box.maxHeight - _around - heightFor(0);
        final card = math.max(_least, math.min(most, spare * 1.6));
        final height = math.min(heightFor(card) + _around, box.maxHeight);
        return Center(
          child: SizedBox(
            height: height,
            // To the edges of the screen, past the page's margins.
            child: OverflowBox(
              maxWidth: math.min(width, box.maxWidth + 340),
              child: SwipePager(
                count: count,
                itemWidth: card,
                initial: initial,
                onChanged: onChanged,
                onTap: onTap,
                itemBuilder: (context, i, {required current}) => FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: card,
                    child: cardBuilder(context, i, current: current),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
