import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/rolling_dice.dart';
import 'package:material_ui/material_ui.dart';

/// `.plist li`: a player in a list, with what they are or can be done to them
/// at the end.
class PlayerRow extends StatelessWidget {
  const PlayerRow({
    required this.avatar,
    required this.name,
    this.tag,
    this.detail,
    this.isGood = false,
    this.trailing,
    super.key,
  });

  final Widget avatar;
  final String name;

  /// Next to the name, such as "Bot".
  final String? tag;

  /// Under the name.
  final String? detail;

  /// [detail] is good news, such as "Online now".
  final bool isGood;
  final Widget? trailing;

  static const double _height = 56;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      constraints: const BoxConstraints(minHeight: _height),
      padding: const EdgeInsetsDirectional.only(
        start: Space.x12,
        end: Space.x12,
      ),
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: BorderRadius.circular(Radii.button),
      ),
      child: Row(
        spacing: Space.x10,
        children: [
          ExcludeSemantics(child: avatar),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  spacing: Space.x6,
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GameType.body(
                          FontSizes.base,
                          weight: GameFonts.extraBold,
                        ).copyWith(color: c.ink),
                      ),
                    ),
                    if (tag case final tag?) QuietTag(tag),
                  ],
                ),
                if (detail case final detail?)
                  Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        GameType.body(
                          FontSizes.label,
                          weight: isGood ? GameFonts.black : GameFonts.bold,
                        ).copyWith(
                          color: isGood
                              ? (isDark ? _goodDark : _goodLight)
                              : c.muted,
                        ),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }

  static const _goodLight = Color(0xFF14703A);
  static const _goodDark = Color(0xFF5AD68C);
}

/// `.ghost`: a place nobody has taken yet.
class EmptyRow extends StatelessWidget {
  const EmptyRow(this.text, {this.trailing, super.key});

  final String text;

  /// Such as an [InviteDot].
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return CustomPaint(
      painter: DashedBorder(color: c.line, radius: Radii.button),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: Space.x14,
          end: trailing == null ? Space.x14 : Space.x6,
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.x12),
                child: Text(
                  text,
                  style: GameType.body(
                    FontSizes.base,
                    weight: GameFonts.bold,
                  ).copyWith(color: c.muted),
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// A 2 px dashed line just inside a rounded box.
class DashedBorder extends CustomPainter {
  const DashedBorder({required this.color, required this.radius});

  final Color color;
  final double radius;

  static const double _width = 2;
  static const double _dash = 6;
  static const double _gap = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final box = (Offset.zero & size).deflate(_width / 2);
    final edge = Path()
      ..addRRect(RRect.fromRectAndRadius(box, Radius.circular(radius)));
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _width
      ..color = color;
    for (final line in edge.computeMetrics()) {
      for (var at = 0.0; at < line.length; at += _dash + _gap) {
        canvas.drawPath(line.extractPath(at, at + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorder old) =>
      old.color != color || old.radius != radius;
}

/// `.pill.playing`: a gold word at the end of a row, such as "Host".
class GoldPill extends StatelessWidget {
  const GoldPill(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: Space.x10, vertical: 3),
    decoration: BoxDecoration(
      color: GameColors.gold,
      borderRadius: BorderRadius.circular(Radii.pill),
    ),
    child: Text(
      text,
      style: GameType.body(
        FontSizes.label,
        weight: GameFonts.black,
      ).copyWith(color: GameColors.goldInk),
    ),
  );
}

/// `.botb`: a small quiet word next to a name.
class QuietTag extends StatelessWidget {
  const QuietTag(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Text(
        text,
        style: GameType.body(
          FontSizes.caption,
          weight: GameFonts.extraBold,
        ).copyWith(color: c.muted),
      ),
    );
  }
}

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

  /// The dice instead of [label], and no taps.
  final bool isBusy;

  static const double _height = 40;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isDone = onPressed == null && !isBusy;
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
              color: isDone ? null : fill,
              borderRadius: BorderRadius.circular(Radii.chip),
              border: isDone ? Border.all(color: c.line, width: 2) : null,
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
                      ).copyWith(color: isDone ? c.muted : ink),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
