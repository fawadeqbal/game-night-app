import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/looks/avatar_frame.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/game_avatar.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// Everyone's game in one card (`.rsst`): a title over [ResultRow]s.
class ResultRowsCard extends StatelessWidget {
  const ResultRowsCard({required this.title, required this.rows, super.key});

  final String title;

  /// [ResultRow]s.
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => GameCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: GameType.display(18)
                .copyWith(color: GameColors.of(context).ink),
          ),
        ),
        const SizedBox(height: 10),
        Column(spacing: 8, children: rows),
      ],
    ),
  );
}

/// One player's result (`.rsst li`): place, avatar, name, a note on how
/// they played, and their score.
class ResultRow extends StatelessWidget {
  const ResultRow({
    required this.place,
    required this.name,
    required this.color,
    required this.score,
    this.image,
    this.frame = AvatarFrame.none,
    this.note,
    this.tag,
    this.extra,
    this.winner = false,
    this.me = false,
    super.key,
  });

  /// "1", or a dash for someone who left.
  final String place;
  final String name;
  final Color color;
  final ImageProvider? image;

  /// The one they wear.
  final AvatarFrame frame;
  final String score;
  final String? note;

  /// A small word after the name, such as "you" or "bot".
  final String? tag;

  /// Under the note, such as the game's own chips.
  final Widget? extra;

  /// Gold-tinted.
  final bool winner;

  /// The local player: an accent outline.
  final bool me;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final radius = BorderRadius.circular(14);
    return MergeSemantics(
      child: Container(
        // The note's line is half a pixel taller than in CSS.
        padding: EdgeInsets.fromLTRB(10, 8, 10, note == null ? 8 : 7.5),
        decoration: BoxDecoration(
          color: winner ? mixOklab(GameColors.gold, c.card, .26) : c.soft,
          borderRadius: radius,
        ),
        foregroundDecoration: me
            ? BoxDecoration(
                borderRadius: radius,
                border: Shadows.selected(c.accent),
              )
            : null,
        child: Row(
          spacing: 10,
          children: [
            SizedBox(
              width: 22,
              child: Text(
                place,
                textAlign: TextAlign.center,
                style: GameType.display(
                  20,
                  letterSpacing: 0,
                ).copyWith(height: 1.5, color: c.ink),
              ),
            ),
            ExcludeSemantics(
              child: RoomForFrame(
                frame: frame,
                size: 38,
                builder: (size) => GameAvatar(
                  name: name,
                  color: color,
                  image: image,
                  frame: frame,
                  size: size,
                  fontSize: 17,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      text: name,
                      children: [
                        if (tag != null)
                          TextSpan(
                            text: ' ${tag!.toUpperCase()}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: GameFonts.extraBold,
                              letterSpacing: .6,
                              color: c.muted,
                            ),
                          ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GameType.body(
                      16,
                      weight: GameFonts.black,
                    ).copyWith(color: c.ink),
                  ),
                  if (note != null)
                    Text(
                      note!,
                      style: GameType.body(
                        13,
                        weight: GameFonts.bold,
                      ).copyWith(color: c.muted),
                    ),
                  ?extra,
                ],
              ),
            ),
            Text(
              score,
              style: GameType.display(
                26,
                letterSpacing: 0,
              ).copyWith(height: 1.5, color: c.ink),
            ),
          ],
        ),
      ),
    );
  }
}
