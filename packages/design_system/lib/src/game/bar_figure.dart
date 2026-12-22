import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

/// `.skme`: the number on the left of the bottom bar, and what it counts.
class BarFigure extends StatelessWidget {
  const BarFigure({
    required this.figure,
    required this.label,
    this.isLabelFirst = false,
    super.key,
  });

  final String figure;
  final String label;

  /// The label is over the number instead of under it.
  final bool isLabelFirst;

  @override
  Widget build(BuildContext context) {
    final name = Text(
      label,
      maxLines: isLabelFirst ? 1 : 2,
      overflow: TextOverflow.ellipsis,
      style: GameType.body(
        FontSizes.small,
        weight: GameFonts.extraBold,
        height: 1.1,
      ).copyWith(color: GameColors.onFelt.withValues(alpha: .8)),
    );
    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isLabelFirst) name,
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              figure,
              style: GameType.display(
                FontSizes.h1,
                letterSpacing: 0,
              ).copyWith(height: 1.1, color: GameColors.onFelt),
            ),
          ),
          if (!isLabelFirst) name,
        ],
      ),
    );
  }
}
