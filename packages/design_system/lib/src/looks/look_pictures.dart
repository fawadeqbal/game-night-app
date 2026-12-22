import 'package:gn_design_system/src/color/board_palette.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/die_face.dart';
import 'package:gn_design_system/src/looks/dice_skin.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// `.mdie`: two dice of a [skin].
class DicePicture extends StatelessWidget {
  const DicePicture(this.skin, {super.key});

  final DiceSkin skin;

  static const double _die = 46;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: Space.x8,
    children: [
      for (final face in const [5, 6])
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_die * .18),
            boxShadow: const [
              BoxShadow(
                color: Color(0x4D000000),
                offset: Offset(0, 3),
                blurRadius: 8,
              ),
            ],
          ),
          child: DieFace(value: face, size: _die, skin: skin),
        ),
    ],
  );
}

/// `.bprev`: the felt of a [board], with a few squares of its Snakes and
/// ladders board. [isBig] is to try it on.
class BoardPicture extends StatelessWidget {
  const BoardPicture(
    this.board, {
    this.skin = DiceSkin.classic,
    this.isBig = false,
    super.key,
  });

  final Board board;

  /// Of the die on it.
  final DiceSkin skin;
  final bool isBig;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final BoardPalette(:felt, :felt2, :rim, :feltDark, :felt2Dark, :rimDark) =
        board.palette;
    final die = isBig ? 64.0 : 30.0;
    return Container(
      height: isBig ? 132 : 64,
      padding: EdgeInsets.symmetric(horizontal: isBig ? Space.x18 : Space.x10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(isBig ? Radii.card : Radii.button),
        border: Border.all(
          color: isDark ? rimDark ?? rim : rim,
          width: isBig ? 9 : 5,
        ),
        gradient: RadialGradient(
          center: const Alignment(0, -.2),
          radius: 1.1,
          colors: [
            isDark ? felt2Dark ?? felt2 : felt2,
            isDark ? feltDark ?? felt : felt,
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          DieFace(value: 6, size: die, skin: skin),
          ExcludeSemantics(
            child: _Squares(board.snakes, size: isBig ? 32 : 14),
          ),
        ],
      ),
    );
  }
}

/// `.sktiles`: two rows of four squares.
class _Squares extends StatelessWidget {
  const _Squares(this.palette, {required this.size});

  final SnakesPalette palette;
  final double size;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var row = 0; row < 2; row++)
        Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          children: [
            for (var at = 0; at < 4; at++)
              Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                color: palette.tiles[(row * 5 + at) % palette.tiles.length],
                child: Text(
                  '${row * 4 + at + 1}',
                  textScaler: TextScaler.noScaling,
                  style: GameType.display(
                    size * .56,
                    letterSpacing: 0,
                  ).copyWith(color: palette.number, height: 1),
                ),
              ),
          ],
        ),
    ],
  );
}

/// `.tprev.ip`: an emoji on a soft square, with how many there are.
class EmojiPicture extends StatelessWidget {
  const EmojiPicture(this.emoji, {this.count, super.key});

  final String emoji;
  final String? count;

  static const double _width = 72;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: _width,
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.soft,
            borderRadius: BorderRadius.circular(Radii.button),
          ),
          child: Text(
            emoji,
            textScaler: TextScaler.noScaling,
            style: const TextStyle(fontSize: 34),
          ),
        ),
        if (count case final count?)
          PositionedDirectional(
            end: -4,
            bottom: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
              decoration: BoxDecoration(
                color: GameColors.gold,
                borderRadius: BorderRadius.circular(Radii.pill),
              ),
              child: Text(
                count,
                textScaler: TextScaler.noScaling,
                style: GameType.body(
                  FontSizes.label,
                  weight: GameFonts.black,
                ).copyWith(color: GameColors.goldInk),
              ),
            ),
          ),
      ],
    );
  }
}
