import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/game_button.dart';

/// `.koffer`: a question from another player that lies over the board until it
/// is answered.
class QuestionBar extends StatelessWidget {
  const QuestionBar({
    required this.text,
    required this.yes,
    required this.no,
    required this.onYes,
    required this.onNo,
    super.key,
  });

  final String text;
  final String yes;
  final String no;
  final VoidCallback onYes;
  final VoidCallback onNo;

  static const _fill = Color(0xF0180E08);

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    container: true,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _fill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GameColors.gold, width: 2),
        boxShadow: [cssShadow(0, 10, 24, const Color(0x73000000))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Flexible(
            child: Text(
              text,
              style: GameType.body(
                15,
                weight: GameFonts.extraBold,
                height: 1.2,
              ).copyWith(color: GameColors.onFelt),
            ),
          ),
          GameButton(
            label: yes,
            kind: GameButtonKind.gold,
            compact: true,
            fullWidth: false,
            onPressed: onYes,
          ),
          GameButton(
            label: no,
            kind: GameButtonKind.soft,
            compact: true,
            fullWidth: false,
            onPressed: onNo,
          ),
        ],
      ),
    ),
  );
}
