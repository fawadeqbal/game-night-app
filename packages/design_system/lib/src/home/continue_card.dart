import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/home/card_parts.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/pulse_dot.dart';
import 'package:material_ui/material_ui.dart';

/// What a [ContinueCard] is about.
enum ContinueKind {
  /// A room or a search.
  room,

  /// The player's own tournament match.
  cup,

  /// Someone else's match, to watch.
  live,
}

/// `.contc`: something going on, and one button to step into it.
class ContinueCard extends StatelessWidget {
  const ContinueCard({
    required this.kind,
    required this.caption,
    required this.title,
    required this.action,
    required this.onPressed,
    this.onCancel,
    this.cancelLabel,
    super.key,
  }) : assert(
         onCancel == null || cancelLabel != null,
         'A cross needs words for screen readers',
       );

  final ContinueKind kind;
  final String caption;
  final String title;

  /// On the button, such as "Continue".
  final String action;
  final VoidCallback onPressed;

  /// Shows a cross that ends it.
  final VoidCallback? onCancel;
  final String? cancelLabel;

  static const _cupCaption = Color(0xFFF7E2B5);
  static const _liveCaption = Color(0xFFFFC2C9);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    const white = GameColors.onFelt;
    final (colors, edge, captionInk, ink, dot, fill, fillInk) = switch (kind) {
      ContinueKind.room => (
        [c.card, c.card],
        null,
        c.muted,
        c.ink,
        c.accent,
        c.accent,
        c.accentInk,
      ),
      ContinueKind.cup => (
        [c.trophyHi, c.trophy],
        GameColors.goldEdge,
        _cupCaption,
        white,
        c.accent,
        GameColors.gold,
        GameColors.goldInk,
      ),
      ContinueKind.live => (
        [mixOklab(c.shade, PulseDot.live, .84), c.shade],
        PulseDot.live,
        _liveCaption,
        white,
        PulseDot.live,
        PulseDot.live,
        white,
      ),
    };
    // The cross is a button of its own, so it stands beside the rest.
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        Space.x12,
        Space.x8,
        Space.x8,
        Space.x8,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        border: edge == null ? null : Border.all(color: edge, width: 2),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [cssShadow(0, 10, 24, const Color(0x40000000))],
      ),
      child: Row(
        spacing: Space.x4,
        children: [
          Expanded(
            child: Pressable(
              label: '$caption, $title. $action',
              onTap: onPressed,
              builder: (context, {required pressed}) => ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  spacing: onCancel == null ? Space.x12 : Space.x8,
                  children: [
                    PulseDot(color: dot, size: 12),
                    Expanded(child: _words(captionInk, ink)),
                    CardTag(
                      action,
                      fill: fill,
                      ink: fillInk,
                      isPressed: pressed,
                      radius: 12,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (onCancel case final onCancel?)
            CloseCross(
              label: cancelLabel!,
              color: captionInk,
              onPressed: onCancel,
            ),
        ],
      ),
    );
  }

  Widget _words(Color captionInk, Color ink) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        caption,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: GameType.body(
          FontSizes.small,
          weight: GameFonts.extraBold,
        ).copyWith(color: captionInk),
      ),
      Text(
        title,
        maxLines: kind == ContinueKind.live ? 2 : 1,
        overflow: TextOverflow.ellipsis,
        style: GameType.body(
          FontSizes.base,
          weight: GameFonts.bold,
        ).copyWith(color: ink),
      ),
    ],
  );
}
