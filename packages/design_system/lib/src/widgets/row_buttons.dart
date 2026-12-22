import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/rolling_dice.dart';
import 'package:material_ui/material_ui.dart';

/// `.kickb`: a small cross that takes something out of a list.
class RemoveButton extends StatelessWidget {
  const RemoveButton({required this.label, required this.onPressed, super.key});

  /// Read out, with who or what goes.
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Pressable(
      label: label,
      onTap: onPressed,
      builder: (context, {required pressed}) => SizedBox.square(
        dimension: HitTarget.button,
        child: Center(
          child: CustomPaint(
            size: const Size.square(10),
            painter: _CrossPainter(pressed ? c.bad : c.muted),
          ),
        ),
      ),
    );
  }
}

/// `.fbtn.more`: three dots, for the rest of what can be done.
class MoreButton extends StatelessWidget {
  const MoreButton({required this.label, required this.onPressed, super.key});

  /// Read out, with who or what it is about.
  final String label;
  final VoidCallback onPressed;

  static const double _dot = 4;

  @override
  Widget build(BuildContext context) => Pressable(
    label: label,
    onTap: onPressed,
    builder: (context, {required pressed}) => SizedBox(
      width: HitTarget.button,
      height: HitTarget.button,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: _dot,
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              width: _dot,
              height: _dot,
              decoration: BoxDecoration(
                color: GameColors.of(context).muted
                    .withValues(alpha: pressed ? .6 : 1),
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    ),
  );
}

class _CrossPainter extends CustomPainter {
  const _CrossPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 2.4
      ..color = color;
    canvas
      ..drawLine(Offset.zero, size.bottomRight(Offset.zero), paint)
      ..drawLine(
        size.topRight(Offset.zero),
        size.bottomLeft(Offset.zero),
        paint,
      );
  }

  @override
  bool shouldRepaint(_CrossPainter old) => old.color != color;
}

/// A round WhatsApp button on a place nobody has taken.
class InviteDot extends StatelessWidget {
  const InviteDot({required this.label, required this.onPressed, super.key});

  /// Read out.
  final String label;
  final VoidCallback onPressed;

  static const double _size = 34;

  @override
  Widget build(BuildContext context) => Pressable(
    label: label,
    onTap: onPressed,
    builder: (context, {required pressed}) => SizedBox.square(
      dimension: HitTarget.button,
      child: Center(
        child: Container(
          width: _size,
          height: _size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: GameColors.whatsApp.withValues(alpha: pressed ? .8 : 1),
            shape: BoxShape.circle,
          ),
          child: const GameIcon(
            GameIcons.whatsApp,
            size: 20,
            color: GameColors.whatsAppInk,
          ),
        ),
      ),
    ),
  );
}

/// `.fbtn`: a small button at the end of a row, 40 px in a 48 px tap box.
class RowButton extends StatelessWidget {
  const RowButton({
    required this.label,
    required this.onPressed,
    this.spokenLabel,
    this.isAccent = false,
    this.isQuiet = false,
    this.isBusy = false,
    super.key,
  });

  final String label;

  /// Read out instead of [label], to say for whom.
  final String? spokenLabel;

  /// Null once it is done: a quiet outline.
  final VoidCallback? onPressed;

  /// In the board's accent (`.ojoin`), where gold would shout from every row.
  final bool isAccent;

  /// Only an outline, for the lesser of two.
  final bool isQuiet;

  /// The dice instead of [label], and no taps.
  final bool isBusy;

  static const double _height = 40;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isOutline = isQuiet || (onPressed == null && !isBusy);
    final (fill, ink) = isAccent
        ? (c.accent, c.accentInk)
        : (GameColors.gold, GameColors.goldInk);
    return Pressable(
      label: spokenLabel ?? label,
      onTap: isBusy ? null : onPressed,
      builder: (context, {required pressed}) => Padding(
        padding: const EdgeInsets.symmetric(
          vertical: (HitTarget.button - _height) / 2,
        ),
        child: Opacity(
          opacity: pressed ? .8 : 1,
          child: Container(
            constraints: const BoxConstraints(minHeight: _height),
            padding: const EdgeInsets.symmetric(
              horizontal: Space.x14,
              vertical: Space.x6,
            ),
            decoration: BoxDecoration(
              color: isOutline ? null : fill,
              borderRadius: BorderRadius.circular(Radii.chip),
              border: isOutline ? Border.all(color: c.line, width: 2) : null,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: isBusy
                  ? const RollingDice(size: RollingDice.small)
                  : Text(
                      label,
                      style: GameType.body(
                        FontSizes.bodyL,
                        weight: GameFonts.black,
                      ).copyWith(color: isOutline ? c.muted : ink),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
