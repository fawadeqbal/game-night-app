import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// `.tpnote`: a quiet line on the felt.
class FeltNote extends StatelessWidget {
  const FeltNote(this.text, {super.key});

  final String text;

  static const _ink = Color(0xD9FFFFFF);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: GameType.body(
      FontSizes.label,
      weight: GameFonts.bold,
    ).copyWith(color: _ink),
  );
}

/// `.tlh`: what the cards under it are, on the felt.
class FeltHeading extends StatelessWidget {
  const FeltHeading(this.text, {this.count, super.key});

  final String text;
  final int? count;

  static const double _size = 19;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.only(top: Space.x6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: Space.x8,
        children: [
          Flexible(
            child: Text(
              text,
              style: GameType.display(
                _size,
                letterSpacing: 0,
              ).copyWith(color: GameColors.onFelt),
            ),
          ),
          if (count case final count?)
            Text(
              '$count',
              style: GameType.body(
                FontSizes.label,
                weight: GameFonts.black,
              ).copyWith(color: FeltNote._ink),
            ),
        ],
      ),
    ),
  );
}
