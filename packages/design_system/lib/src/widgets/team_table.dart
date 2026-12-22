import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/player_rows.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// The colours of the two teams, wherever teams are shown.
abstract final class TeamColors {
  static const first = Color(0xFF2EC4B6);
  static const second = Color(0xFFFFC94D);

  static Color of(int team) => team == 0 ? first : second;
}

/// One place of a [TeamTable].
@immutable
final class TeamPlace {
  /// Someone sits here.
  const TeamPlace.taken({
    required Widget this.avatar,
    required this.name,
    required this.label,
    this.note,
    this.isChosen = false,
    this.onTap,
    this.removeLabel,
    this.onRemove,
  });

  /// Nobody sits here; [name] says what a tap does.
  const TeamPlace.free(this.name, {this.onTap})
    : avatar = null,
      label = name,
      note = null,
      isChosen = false,
      removeLabel = null,
      onRemove = null;

  final Widget? avatar;
  final String name;

  /// Read out.
  final String label;

  /// A small word under the name, such as "Host".
  final String? note;

  /// Picked up, to be put somewhere else.
  final bool isChosen;
  final VoidCallback? onTap;
  final String? removeLabel;
  final VoidCallback? onRemove;
}

/// `.teams`: two teams of two, side by side. [places] go round the table, so
/// partners are two apart.
class TeamTable extends StatelessWidget {
  const TeamTable({required this.titles, required this.places, super.key})
    : assert(places.length == 4, 'Two teams of two');

  final (String, String) titles;
  final List<TeamPlace> places;

  @override
  Widget build(BuildContext context) => Row(
    spacing: Space.x8,
    children: [
      Expanded(child: _team(0, titles.$1)),
      const ExcludeSemantics(child: _Versus()),
      Expanded(child: _team(1, titles.$2)),
    ],
  );

  Widget _team(int team, String title) =>
      _Team(team, title: title, places: [places[team], places[team + 2]]);
}

class _Team extends StatelessWidget {
  const _Team(this.team, {required this.title, required this.places});

  final int team;
  final String title;
  final List<TeamPlace> places;

  static const double _radius = 18;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final color = TeamColors.of(team);
    return Container(
      padding: const EdgeInsets.all(Space.x10),
      decoration: BoxDecoration(
        color: mixOklab(color, c.card, .22),
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(
          color: color,
          width: 2,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: GameType.display(
                FontSizes.title,
                letterSpacing: 0,
              ).copyWith(color: c.ink),
            ),
          ),
          for (final place in places) _Place(place),
        ],
      ),
    );
  }
}

class _Place extends StatelessWidget {
  const _Place(this.place);

  final TeamPlace place;

  static const double _height = 104;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final avatar = place.avatar;
    final isFree = avatar == null;
    final box = Container(
      constraints: const BoxConstraints(minHeight: _height),
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x6,
        vertical: Space.x8,
      ),
      alignment: Alignment.center,
      decoration: isFree
          ? null
          : BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(Radii.button),
            ),
      foregroundDecoration: place.isChosen
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(Radii.button),
              border: Border.all(color: c.accent, width: 3),
            )
          : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x4,
        children: [
          avatar ??
              Text(
                '+',
                style: GameType.display(
                  FontSizes.h1,
                  letterSpacing: 0,
                ).copyWith(color: c.ink, height: 1),
              ),
          Text(
            place.name,
            maxLines: isFree ? null : 1,
            overflow: isFree ? null : TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GameType.body(
              FontSizes.body,
              weight: GameFonts.extraBold,
              height: 1.2,
            ).copyWith(color: c.ink),
          ),
          if (place.note case final note?)
            Text(
              note,
              style: GameType.body(
                FontSizes.small,
                weight: GameFonts.extraBold,
              ).copyWith(color: c.muted),
            ),
        ],
      ),
    );
    return Stack(
      children: [
        Semantics(
          selected: place.isChosen,
          child: Pressable(
            label: place.label,
            onTap: place.onTap,
            builder: (context, {required pressed}) => Opacity(
              opacity: pressed ? .8 : 1,
              child: isFree
                  ? CustomPaint(
                      painter: DashedBorder(
                        color: c.ink.withValues(alpha: .35),
                        radius: Radii.button,
                      ),
                      child: box,
                    )
                  : box,
            ),
          ),
        ),
        if (place.onRemove case final onRemove?)
          PositionedDirectional(
            top: 0,
            end: 0,
            child: RemoveButton(
              label: place.removeLabel ?? '',
              onPressed: onRemove,
            ),
          ),
      ],
    );
  }
}

/// `.vsx`: the gold disc between two sides.
class _Versus extends StatelessWidget {
  const _Versus();

  static const double _size = 40;
  static const _light = Color(0xFFFFD977);
  static const _dark = Color(0xFFE0A92C);

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: -.14,
    child: Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_light, _dark],
        ),
        boxShadow: [cssShadow(0, 4, 0, GameColors.goldEdge)],
      ),
      child: Text(
        'VS',
        textScaler: TextScaler.noScaling,
        style: GameType.display(
          FontSizes.title,
          letterSpacing: 0,
        ).copyWith(color: GameColors.goldInk),
      ),
    ),
  );
}
