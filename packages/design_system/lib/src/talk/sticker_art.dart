import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

/// The colours of a sticker.
enum StickerTone {
  gold(
    [Color(0xFFFFF6D8), Color(0xFFFFD977)],
    Color(0xFF4A2A00), //
    Color(0xFFC9962A),
  ),
  red(
    [Color(0xFFFFE0DC), Color(0xFFFF9A8A)],
    Color(0xFF5A0E05), //
    Color(0xFFC0503A),
  ),
  teal(
    [Color(0xFFDCFBF7), Color(0xFF7FE3D9)],
    Color(0xFF06302C), //
    Color(0xFF2A9A8F),
  ),
  pink(
    [Color(0xFFFFE6F7), Color(0xFFFF9AD5)],
    Color(0xFF5A0638), //
    Color(0xFFC4448C),
  ),
  blue(
    [Color(0xFFEEF4FF), Color(0xFFA8C4FF)],
    Color(0xFF0C2258), //
    Color(0xFF4A6CC0),
  ),
  royal(
    [Color(0xFF3D145E), Color(0xFF6A2A9A)],
    Color(0xFFFFE9A8), //
    Color(0xFFC8A13A),
  );

  const StickerTone(this._fill, this._ink, this._edge);

  final List<Color> _fill;
  final Color _ink;
  final Color _edge;
}

/// `.stk`: a sticker: a big emoji over a word, a little askew.
class StickerArt extends StatelessWidget {
  const StickerArt(
    this.emoji,
    this.text, {
    this.tone = StickerTone.gold,
    this.isSmall = false,
    super.key,
  });

  final String emoji;
  final String text;
  final StickerTone tone;

  /// As it is in the tray, a little smaller than in the chat.
  final bool isSmall;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: -3 * math.pi / 180,
    child: Container(
      padding: isSmall
          ? const EdgeInsets.symmetric(horizontal: 8, vertical: 5)
          : const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: tone._fill,
        ),
        borderRadius: BorderRadius.circular(14),
        border: tone == StickerTone.royal
            ? Border.all(color: tone._edge, width: 2)
            : null,
        boxShadow: [BoxShadow(color: tone._edge, offset: const Offset(0, 3))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 2,
        children: [
          ExcludeSemantics(
            child: Text(
              emoji,
              style: GameType.body(isSmall ? FontSizes.h2 : FontSizes.h1)
                  .copyWith(height: 1.1),
            ),
          ),
          Text(
            text,
            maxLines: 1,
            style: GameType.display(
              isSmall ? FontSizes.label : FontSizes.bodyL,
              letterSpacing: 0,
            ).copyWith(color: tone._ink, height: 1.4),
          ),
        ],
      ),
    ),
  );
}
