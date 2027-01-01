import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/card_colors.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';

/// Something to choose from, over a card table: a question and a key for each
/// answer.
class ChoiceKeys<T> extends StatelessWidget {
  const ChoiceKeys({
    required this.title,
    required this.keys,
    required this.onChosen,
    this.chosen,
    this.best,
    super.key,
  });

  final String title;

  /// What is on each key, and how a screen reader says it.
  final Map<T, (Widget face, String label)> keys;
  final ValueChanged<T> onChosen;
  final T? chosen;

  /// What the player's own cards speak for. It has a golden edge.
  final T? best;

  /// Round each key. It can be touched there too.
  static const double _gap = 3;

  /// With that room round it.
  static const double _most = 58;

  /// How many fit in a row on a small phone.
  static const _inRow = 7;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(7, 8, 7, 7),
    decoration: BoxDecoration(
      color: CardColors.panel,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: CardColors.panelEdge),
      boxShadow: Shadows.raised,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: GameType.display(
            FontSizes.base,
            letterSpacing: .02,
          ).copyWith(color: GameColors.onFelt, height: 1.2),
        ),
        LayoutBuilder(
          builder: (context, box) {
            final most = (box.maxWidth ~/ HitTarget.button).clamp(1, _inRow);
            final count = keys.length < most ? keys.length : most;
            final side = (box.maxWidth / count).floorToDouble().clamp(
              HitTarget.button,
              _most,
            );
            return Wrap(
              alignment: WrapAlignment.center,
              // The same order in every language, as on the cards.
              textDirection: TextDirection.ltr,
              children: [
                for (final MapEntry(:key, value: (face, label)) in keys.entries)
                  _Key(
                    side: side,
                    label: label,
                    isChosen: key == chosen,
                    isBest: key == best,
                    onTap: () => onChosen(key),
                    child: face,
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );
}

class _Key extends StatelessWidget {
  const _Key({
    required this.side,
    required this.label,
    required this.isChosen,
    required this.isBest,
    required this.onTap,
    required this.child,
  });

  final double side;
  final String label;
  final bool isChosen;
  final bool isBest;
  final VoidCallback onTap;
  final Widget child;

  static const _depth = 3.0;

  @override
  Widget build(BuildContext context) => Pressable(
    label: label,
    onTap: onTap,
    builder: (context, {required pressed}) => PressShift(
      pressed: pressed,
      depth: _depth,
      child: Container(
        width: side - 2 * ChoiceKeys._gap,
        height: side - 2 * ChoiceKeys._gap,
        margin: const EdgeInsets.all(ChoiceKeys._gap),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isChosen ? CardColors.chosen : CardColors.keyFill,
          borderRadius: BorderRadius.circular(12),
          border: isBest || isChosen
              ? Border.all(color: CardColors.chosen, width: 2.5)
              : null,
          boxShadow: [
            cssShadow(0, pressed ? 0 : _depth, 0, CardColors.keyEdge),
          ],
        ),
        child: DefaultTextStyle.merge(
          style: GameType.display(
            FontSizes.h2,
            letterSpacing: 0,
          ).copyWith(color: CardColors.black, height: 1),
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        ),
      ),
    ),
  );
}
