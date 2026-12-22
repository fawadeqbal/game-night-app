import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/looks/title_tag.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.plist li`: a player in a list, with what they are or can be done to them
/// at the end.
class PlayerRow extends StatelessWidget {
  const PlayerRow({
    required this.avatar,
    required this.name,
    this.tag,
    this.title,
    this.detail,
    this.isGood = false,
    this.trailing,
    this.actions = const [],
    this.onOpen,
    super.key,
  });

  final Widget avatar;
  final String name;

  /// Next to the name, such as "Bot".
  final String? tag;

  /// From the locker, next to the name too.
  final String? title;

  /// Under the name.
  final String? detail;

  /// [detail] is good news, such as "Online now".
  final bool isGood;
  final Widget? trailing;

  /// Buttons under the name, when they ask for an answer or have no room next
  /// to it.
  final List<Widget> actions;

  /// Shows who they are, on a tap on their picture or name.
  final VoidCallback? onOpen;

  static const double _height = 56;
  static const double _target = 48;
  static const double _pressed = .7;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final person = Row(
      spacing: Space.x10,
      children: [
        ExcludeSemantics(child: avatar),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: TallScript.gap(context),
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
                  if (title case final title?) Flexible(child: TitleTag(title)),
                ],
              ),
              if (detail case final detail?)
                Text(
                  detail,
                  maxLines: isLargeText(context) ? 2 : 1,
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
      ],
    );
    final row = Row(
      spacing: Space.x10,
      children: [
        Expanded(
          child: onOpen == null
              ? person
              : Pressable(
                  onTap: onOpen,
                  label: [name, ?tag, ?title, ?detail].join('. '),
                  builder: (context, {required pressed}) => Opacity(
                    opacity: pressed ? _pressed : 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: _target),
                      child: person,
                    ),
                  ),
                ),
        ),
        ?trailing,
      ],
    );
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
      child: actions.isEmpty
          ? row
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.x6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  row,
                  if (isLargeText(context))
                    ...actions
                  else
                    Row(
                      spacing: Space.x8,
                      children: [
                        for (final action in actions) Expanded(child: action),
                      ],
                    ),
                ],
              ),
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
