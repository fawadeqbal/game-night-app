import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/row_buttons.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.inv`: something that wants an answer now, over whatever is on the screen,
/// such as an invite.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.leading,
    required this.caption,
    required this.title,
    required this.action,
    required this.onAction,
    required this.dismissLabel,
    required this.onDismiss,
    super.key,
  });

  /// Who it is from, or a [NoticeBadge].
  final Widget leading;
  final String caption;
  final String title;
  final String action;
  final VoidCallback onAction;

  /// Read out for the cross.
  final String dismissLabel;
  final VoidCallback onDismiss;

  static const double _radius = 18;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final button = RowButton(
      label: action,
      spokenLabel: '$action. $title',
      isAccent: true,
      onPressed: onAction,
    );
    // Large text leaves no room for it next to the words.
    final isBelow = isLargeText(context);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(
          Space.x12,
          Space.x6,
          Space.x2,
          Space.x6,
        ),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(_radius),
          border: Border.all(color: c.accent, width: 2),
          boxShadow: [cssShadow(0, 14, 30, const Color(0x66000000))],
        ),
        child: Row(
          spacing: Space.x10,
          children: [
            ExcludeSemantics(child: leading),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GameType.body(
                      FontSizes.label,
                      weight: GameFonts.extraBold,
                    ).copyWith(color: c.muted),
                  ),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GameType.body(
                      FontSizes.base,
                      weight: GameFonts.black,
                    ).copyWith(color: c.ink),
                  ),
                  if (isBelow) button,
                ],
              ),
            ),
            if (!isBelow) button,
            RemoveButton(label: dismissLabel, onPressed: onDismiss),
          ],
        ),
      ),
    );
  }
}

/// `.rejd`: an icon in the board's accent, where a [NoticeCard] is from nobody.
class NoticeBadge extends StatelessWidget {
  const NoticeBadge(this.icon, {super.key});

  final GameIconData icon;

  static const double _size = 40;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
      child: GameIcon(icon, size: 20, color: c.accentInk),
    );
  }
}
