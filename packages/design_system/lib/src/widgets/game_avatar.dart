import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/looks/avatar_frame.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// A ring around an avatar (`box-shadow: 0 0 0 Npx colour`).
@immutable
final class AvatarRing {
  const AvatarRing(this.color, this.width);

  /// The winner's ring.
  static const gold = AvatarRing(GameColors.gold, 5);

  final Color color;
  final double width;
}

/// A player's avatar (`.av`): a coloured circle with their initial in
/// Lilita One, or their photo, with an optional ring.
class GameAvatar extends StatelessWidget {
  const GameAvatar({
    required this.name,
    required this.color,
    this.size = 36,
    this.ring,
    this.frame = AvatarFrame.none,
    this.image,
    this.fontSize,
    this.isOnline = false,
    super.key,
  });

  final String name;
  final Color color;
  final double size;

  /// The initial's size; half of [size] unless set.
  final double? fontSize;
  final AvatarRing? ring;
  final ImageProvider? image;

  /// From the locker. A [ring] takes its place.
  final AvatarFrame frame;

  /// `.on::after`: a green dot in the corner.
  final bool isOnline;

  static const _online = Color(0xFF2FBF62);

  /// The web's avatar colours (`COLORS` in js/app.js), by seat.
  static const colors = [
    Color(0xFF2EC4B6), Color(0xFFFFC94D), Color(0xFFFF8FA3), //
    Color(0xFF8ECAE6), Color(0xFFB9E769), Color(0xFFF4A261),
    Color(0xFFCDB4DB), Color(0xFFFFD6A5), Color(0xFFA0E7E5),
    Color(0xFFFFADAD), Color(0xFFCAFFBF), Color(0xFFBDB2FF),
  ];

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty
        ? '?'
        : String.fromCharCode(name.trim().runes.first).toUpperCase();
    final face = Semantics(
      label: name,
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: ring == null
              ? null
              : [BoxShadow(color: ring!.color, spreadRadius: ring!.width)],
        ),
        // The letter shows until the photo is there, and when it can't be had.
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: Text(
                initial,
                // It fills a circle that keeps its size.
                textScaler: TextScaler.noScaling,
                style: GameType.display(
                  fontSize ?? size / 2,
                  letterSpacing: 0,
                ).copyWith(color: GameColors.pip, height: 1.5),
              ),
            ),
            if (image case final image?)
              ClipOval(
                child: Image(
                  image: ResizeImage.resizeIfNeeded(
                    (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
                    null,
                    image,
                  ),
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
          ],
        ),
      ),
    );
    final framed = ring == null
        ? FramedAvatar(frame: frame, size: size, child: face)
        : face;
    if (!isOnline) return framed;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        framed,
        PositionedDirectional(
          end: -2,
          bottom: -2,
          child: Container(
            width: size * .4,
            height: size * .4,
            decoration: BoxDecoration(
              color: _online,
              shape: BoxShape.circle,
              border: Border.all(color: GameColors.of(context).card, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
