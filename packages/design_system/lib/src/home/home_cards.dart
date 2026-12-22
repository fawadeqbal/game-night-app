import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/home/card_parts.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.gsave`: reminds a guest to keep what they earned.
class SaveBanner extends StatelessWidget {
  const SaveBanner({
    required this.title,
    required this.action,
    required this.hideLabel,
    required this.onPressed,
    required this.onHide,
    super.key,
  });

  final String title;
  final String action;
  final String hideLabel;
  final VoidCallback onPressed;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return CustomPaint(
      foregroundPainter: const _DashedEdge(),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(_DashedEdge.radius),
        ),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Row(
            children: [
              Expanded(
                child: Pressable(
                  label: '$title, $action',
                  onTap: onPressed,
                  builder: (context, {required pressed}) => Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      Space.x8,
                      Space.x4,
                      Space.x6,
                      Space.x4,
                    ),
                    child: Row(
                      spacing: Space.x10,
                      children: [
                        const GameIcon(
                          GameIcons.star,
                          size: 22,
                          color: GameColors.gold,
                        ),
                        Expanded(
                          child: Text(
                            title,
                            style: GameType.body(
                              FontSizes.bodyL,
                              weight: GameFonts.bold,
                            ).copyWith(color: c.ink),
                          ),
                        ),
                        CardTag(
                          action,
                          fill: GameColors.gold,
                          ink: GameColors.goldInk,
                          isPressed: pressed,
                          radius: 10,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              CloseCross(label: hideLabel, color: c.muted, onPressed: onHide),
            ],
          ),
        ),
      ),
    );
  }
}

/// CSS `border: 2px dashed`.
class _DashedEdge extends CustomPainter {
  const _DashedEdge();

  static const double radius = 16;
  static const double _dash = 6;
  static const double _gap = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(radius),
        ).deflate(1),
      );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = GameColors.gold;
    for (final part in edge.computeMetrics()) {
      for (var at = 0.0; at < part.length; at += _dash + _gap) {
        canvas.drawPath(part.extractPath(at, at + _dash), line);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedEdge old) => false;
}

/// How a [NewsCard] is meant.
enum NewsTone {
  news('📣'),
  good('🎉'),
  warn('⚠️');

  const NewsTone(this.emoji);

  final String emoji;
}

/// `.annc`: a word from the team.
class NewsCard extends StatelessWidget {
  const NewsCard({
    required this.title,
    required this.hideLabel,
    required this.onHide,
    this.body,
    this.tone = NewsTone.news,
    this.action,
    this.onAction,
    super.key,
  });

  final String title;
  final String? body;
  final NewsTone tone;
  final String? action;
  final VoidCallback? onAction;
  final String hideLabel;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        Space.x12,
        Space.x8,
        Space.x6,
        Space.x8,
      ),
      decoration: BoxDecoration(
        color: c.card,
        border: Border.all(
          color: switch (tone) {
            NewsTone.news => c.line,
            NewsTone.good => GameColors.gold,
            NewsTone.warn => const Color(0xFFFF9F6B),
          },
          width: 2,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        spacing: Space.x10,
        children: [
          ExcludeSemantics(
            child: Text(tone.emoji, style: GameType.body(FontSizes.h2)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GameType.body(
                    FontSizes.bodyL,
                    weight: GameFonts.bold,
                  ).copyWith(color: c.ink),
                ),
                if (body case final body?)
                  Text(
                    body,
                    style: GameType.body(
                      FontSizes.label,
                      weight: GameFonts.bold,
                    ).copyWith(color: c.muted),
                  ),
              ],
            ),
          ),
          if (action case final action?)
            Pressable(
              label: action,
              onTap: onAction,
              builder: (context, {required pressed}) => ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                child: Center(
                  widthFactor: 1,
                  child: CardTag(
                    action,
                    fill: GameColors.gold,
                    ink: GameColors.goldInk,
                    isPressed: pressed,
                    radius: 10,
                  ),
                ),
              ),
            ),
          CloseCross(label: hideLabel, color: c.muted, onPressed: onHide),
        ],
      ),
    );
  }
}
