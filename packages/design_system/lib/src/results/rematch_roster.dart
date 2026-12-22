import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/waiting.dart';
import 'package:material_ui/material_ui.dart';

/// `.rmros`: everyone who is still here, with a tick once they are in.
class RematchRoster extends StatelessWidget {
  const RematchRoster(this.players, {super.key});

  final List<RematchFace> players;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: Space.x12,
    runSpacing: Space.x8,
    children: players,
  );
}

/// One player of a [RematchRoster].
class RematchFace extends StatelessWidget {
  const RematchFace({
    required this.avatar,
    required this.name,
    required this.isIn,
    required this.label,
    super.key,
  });

  static const double avatarSize = 42;

  /// [avatarSize] big.
  final Widget avatar;
  final String name;
  final bool isIn;

  /// What a screen reader says, such as "Sara is in".
  final String label;

  static const double _badge = 20;
  static const double _tick = 13;
  static const double _faint = .6;
  static const double _width = 64;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        width: _width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Opacity(
                  opacity: isIn ? 1 : _faint,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: isIn
                          ? const [
                              BoxShadow(
                                color: GameColors.gold,
                                spreadRadius: 3,
                              ),
                            ]
                          : null,
                    ),
                    child: avatar,
                  ),
                ),
                PositionedDirectional(
                  end: -3,
                  bottom: -4,
                  child: Container(
                    width: _badge,
                    height: _badge,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isIn ? GameColors.gold : c.soft,
                      boxShadow: [BoxShadow(color: c.card, spreadRadius: 2)],
                    ),
                    child: isIn
                        ? const GameIcon(
                            GameIcons.resultCheck,
                            size: _tick,
                            color: GameColors.goldInk,
                          )
                        : const SizedBox(
                            width: _tick,
                            child: FittedBox(child: WaitingDots()),
                          ),
                  ),
                ),
              ],
            ),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GameType.body(
                FontSizes.small,
                weight: GameFonts.extraBold,
              ).copyWith(color: c.muted),
            ),
          ],
        ),
      ),
    );
  }
}
