import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';

/// Someone on [VoiceFaces].
@immutable
final class VoiceFace {
  const VoiceFace({
    required this.avatar,
    this.isMuted = false,
    this.isWaiting = false,
  });

  /// [VoiceFaces.avatarSize] wide.
  final Widget avatar;
  final bool isMuted;

  /// Not connected yet.
  final bool isWaiting;
}

/// Who is in voice (`.vfaces`), in the room's strip: a few faces and how many
/// more there are. It never gets wider than with [_most] of them.
class VoiceFaces extends StatelessWidget {
  const VoiceFaces(
    this.faces, {
    required this.label,
    required this.onPressed,
    super.key,
  });

  final List<VoiceFace> faces;
  final String label;
  final VoidCallback onPressed;

  static const double avatarSize = 28;
  static const _most = 3;
  static const _more = Color(0xFF453A4A);
  static const _off = Color(0xFFD93C31);

  /// Between the left edges of two.
  static const double _step = 22;
  static const double _pressed = .7;
  static const double _waiting = .45;

  @override
  Widget build(BuildContext context) {
    final shown = faces.length > _most ? _most - 1 : faces.length;
    final places = faces.length > _most ? _most : faces.length;
    return Pressable(
      label: label,
      onTap: onPressed,
      builder: (context, {required pressed}) => Opacity(
        opacity: pressed ? _pressed : 1,
        child: Container(
          height: HitTarget.button,
          constraints: const BoxConstraints(minWidth: HitTarget.button),
          alignment: Alignment.center,
          child: SizedBox(
            width: avatarSize + _step * (places - 1),
            height: avatarSize,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (final (index, face) in faces.take(shown).indexed)
                  PositionedDirectional(
                    start: _step * index,
                    child: _face(face),
                  ),
                if (faces.length > shown)
                  PositionedDirectional(
                    start: _step * shown,
                    child: _count(faces.length - shown),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _face(VoiceFace face) => Stack(
    clipBehavior: Clip.none,
    children: [
      Opacity(opacity: face.isWaiting ? _waiting : 1, child: face.avatar),
      if (face.isMuted)
        const PositionedDirectional(
          start: -3,
          bottom: -3,
          child: DecoratedBox(
            decoration: BoxDecoration(color: _off, shape: BoxShape.circle),
            child: Padding(
              padding: EdgeInsets.all(Space.x2),
              child: GameIcon(
                GameIcons.micoff,
                size: 10,
                color: GameColors.onFelt,
              ),
            ),
          ),
        ),
    ],
  );

  Widget _count(int count) => Container(
    width: avatarSize,
    height: avatarSize,
    alignment: Alignment.center,
    decoration: const BoxDecoration(color: _more, shape: BoxShape.circle),
    child: Text(
      '+$count',
      // It fills a circle that keeps its size.
      textScaler: TextScaler.noScaling,
      style: GameType.body(
        FontSizes.small,
        weight: GameFonts.black,
      ).copyWith(color: GameColors.onFelt),
    ),
  );
}
