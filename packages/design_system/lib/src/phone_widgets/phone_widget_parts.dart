import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// One line that gets smaller before it is cut.
class WidgetLine extends StatelessWidget {
  const WidgetLine(this.text, {required this.style, super.key});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(text, maxLines: 1, style: style),
  );
}

/// The styles of words on a widget.
abstract final class WidgetType {
  static TextStyle title([double size = FontSizes.titleL]) =>
      GameType.display(size);

  static TextStyle strong([double size = FontSizes.body]) =>
      GameType.body(size, weight: GameFonts.extraBold, height: 1.25);

  static TextStyle quiet(BuildContext context, {bool onFelt = false}) =>
      GameType.body(
        FontSizes.dock,
        weight: GameFonts.bold,
        height: 1.25,
      ).copyWith(
        color: onFelt
            ? GameColors.onFelt.withValues(alpha: GameColors.onFeltSoft)
            : GameColors.of(context).muted,
      );
}

/// The gold button of the app, smaller. The whole of it is only a picture.
class WidgetButton extends StatelessWidget {
  const WidgetButton(
    this.label, {
    this.icon,
    this.isBig = false,
    this.isSnug = false,
    super.key,
  });

  final String label;
  final GameIconData? icon;
  final bool isBig;

  /// As wide as its words.
  final bool isSnug;

  static const double _edge = 3;

  @override
  Widget build(BuildContext context) => Container(
    height: isBig ? 42 : 36,
    margin: const EdgeInsets.only(bottom: _edge),
    padding: const EdgeInsets.symmetric(horizontal: Space.x14),
    alignment: isSnug ? null : Alignment.center,
    decoration: BoxDecoration(
      color: GameColors.gold,
      borderRadius: BorderRadius.circular(Radii.chip),
      boxShadow: [cssShadow(0, _edge, 0, GameColors.goldEdge)],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x6,
      children: [
        if (icon case final icon?)
          GameIcon(icon, size: isBig ? 18 : 15, color: GameColors.goldInk),
        Flexible(
          child: WidgetLine(
            label,
            style: WidgetType.title(isBig ? FontSizes.button : FontSizes.bodyL)
                .copyWith(color: GameColors.goldInk),
          ),
        ),
      ],
    ),
  );
}

/// A small flat button in a row.
class WidgetTag extends StatelessWidget {
  const WidgetTag(this.label, {this.isAccent = false, super.key});

  final String label;
  final bool isAccent;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x12,
        vertical: Space.x8,
      ),
      decoration: BoxDecoration(
        color: isAccent ? c.accent : GameColors.gold,
        borderRadius: BorderRadius.circular(Radii.buttonSmall),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: WidgetType.strong(FontSizes.label)
            .copyWith(color: isAccent ? c.accentInk : GameColors.goldInk),
      ),
    );
  }
}

/// A few quiet words in a pill.
class WidgetPill extends StatelessWidget {
  const WidgetPill(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x8,
        vertical: Space.x4,
      ),
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: WidgetLine(
        label,
        style: GameType.body(
          FontSizes.caption,
          weight: GameFonts.black,
          height: 1.2,
        ).copyWith(color: c.ink),
      ),
    );
  }
}

/// How far something is, 0 to 1.
class WidgetBar extends StatelessWidget {
  const WidgetBar(this.share, {super.key});

  final double share;

  static const double _height = 8;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(Radii.pill),
      child: ColoredBox(
        color: c.line,
        child: SizedBox(
          height: _height,
          child: FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: share.clamp(0, 1),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: share >= 1 ? GameColors.gold : c.accent,
                borderRadius: BorderRadius.circular(Radii.pill),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The flame of a daily streak, or the ice that keeps one.
class StreakMark extends StatelessWidget {
  const StreakMark({this.size = 34, this.isFrozen = false, super.key});

  final double size;
  final bool isFrozen;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: isFrozen ? const _IcePainter() : const _FlamePainter(),
  );
}

class _FlamePainter extends CustomPainter {
  const _FlamePainter();

  static const _outer = Color(0xFFF2663F);
  static final _flame = svgPath(
    'M21 1c2 9 15 14 15 27a16 16 0 0 1-32 1c0-7 4-10 6-15 2 3 3 4 5 5 0-7 '
    '1-12 6-18z',
  );
  static final _heart = svgPath(
    'M21 19c1 6 8 8 8 15a9 9 0 0 1-18 0c0-4 3-6 4-8 1 1 2 2 3 2 0-4 1-6 3-9z',
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.height / 46)
      ..translate(3, 0)
      ..drawPath(_flame, Paint()..color = _outer)
      ..drawPath(_heart, Paint()..color = GameColors.gold);
  }

  @override
  bool shouldRepaint(_FlamePainter old) => false;
}

class _IcePainter extends CustomPainter {
  const _IcePainter();

  static const _ice = Color(0xFF5CC8EA);
  static final _flake = svgPath(
    'M12 2.5v19M3.8 7.2l16.4 9.6M20.2 7.2 3.8 16.8M9.5 4 12 6.2 14.5 4'
    'M9.5 20 12 17.8 14.5 20',
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 24)
      ..drawPath(
        _flake,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.3
          ..strokeCap = StrokeCap.round
          ..color = _ice,
      );
  }

  @override
  bool shouldRepaint(_IcePainter old) => false;
}
