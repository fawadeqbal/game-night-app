import 'dart:math' as math;

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/match/lit_card.dart';
import 'package:gn_design_system/src/match/searching.dart';
import 'package:gn_design_system/src/match/versus_badge.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/game_avatar.dart';
import 'package:material_ui/material_ui.dart';

/// `.mmp` and `.gsp`: a player on the card of a match, big, with their name.
class MatchFace extends StatelessWidget {
  const MatchFace({
    required this.avatar,
    required this.name,
    this.note,
    this.isFirst = false,
    this.isWaiting = false,
    super.key,
  });

  /// [faceSize] wide, with [ring] around it.
  final Widget avatar;
  final String name;

  /// Under the name, such as a [LevelChip].
  final Widget? note;

  /// They have the first move: a gold ring.
  final bool isFirst;

  /// Nobody sits here yet: [name] says so, fading in and out.
  final bool isWaiting;

  static const ring = AvatarRing(GameColors.onFelt, 3);

  /// The same player with something else under the name.
  MatchFace withNote(Widget note) => MatchFace(
    avatar: avatar,
    name: name,
    note: note,
    isFirst: isFirst,
    isWaiting: isWaiting,
  );

  /// Smaller on the narrowest phones and with more than two players.
  static double faceSize(BuildContext context, {int players = 2}) =>
      players > 2 || MediaQuery.sizeOf(context).width <= 360 ? 54 : 72;

  @override
  Widget build(BuildContext context) => LitWell(
    isGold: isFirst,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x6,
      children: [
        ExcludeSemantics(child: avatar),
        if (isWaiting)
          WaitingWord(name)
        else
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GameType.body(FontSizes.bodyL, weight: GameFonts.black),
          ),
        if (note case final note?)
          FittedBox(fit: BoxFit.scaleDown, child: note),
      ],
    ),
  );
}

/// The players of a match against each other, stepping in from both sides.
class MatchFaces extends StatelessWidget {
  const MatchFaces(this.sides, {this.beats = false, super.key});

  final List<Widget> sides;

  /// The badge between them is alive while someone is awaited.
  final bool beats;

  static const _far = Offset(40, 0);
  static const double _widest = 92;
  static const _mostInRow = 4;

  @override
  Widget build(BuildContext context) {
    if (sides.length != 2) {
      return LayoutBuilder(
        builder: (context, box) {
          final inRow = math.min(sides.length, _mostInRow);
          final width = (box.maxWidth - (inRow - 1) * Space.x6) / inRow;
          return Wrap(
            alignment: WrapAlignment.center,
            spacing: Space.x6,
            runSpacing: Space.x6,
            children: [
              for (final side in sides)
                StepIn(
                  scale: .6,
                  child: SizedBox(
                    width: math.min(width.floorToDouble(), _widest),
                    child: side,
                  ),
                ),
            ],
          );
        },
      );
    }
    Widget side(int i, Offset from) => Expanded(
      child: StepIn(from: from, child: sides[i]),
    );
    return Row(
      spacing: Space.x6,
      children: [
        side(0, -_far),
        VersusBadge(size: 48, beats: beats),
        side(1, _far),
      ],
    );
  }
}

/// `.mmlv`: "Level 24" with a star.
class LevelChip extends StatelessWidget {
  const LevelChip(this.label, {this.icon = GameIcons.star, super.key});

  final String label;
  final GameIconData icon;

  static const _fill = Color(0x2EFFFFFF);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
    decoration: BoxDecoration(
      color: _fill,
      borderRadius: BorderRadius.circular(Radii.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x4,
      children: [
        GameIcon(icon, size: 12),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            style: GameType.body(
              FontSizes.small,
              weight: GameFonts.black,
            ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ),
      ],
    ),
  );
}
