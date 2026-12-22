import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/board/page_backdrop.dart';
import 'package:gn_design_system/src/brand/brand_mark.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

/// A picture to send to friends: what happened, on the player's board, and
/// where to play. It looks the same on every phone, whatever its size and the
/// size of its text.
class ShareCard extends StatelessWidget {
  const ShareCard({
    required this.child,
    required this.invitation,
    required this.address,
    super.key,
  });

  /// A `ResultHero`. Made smaller when it doesn't fit.
  final Widget child;

  /// Such as "Play with us".
  final String invitation;

  /// Where, such as "play.fawadiqbal.dev".
  final String address;

  /// Fits a chat as well as a story. Three times this makes a sharp picture.
  static const size = Size(360, 500);

  @override
  Widget build(BuildContext context) => SizedBox.fromSize(
    size: size,
    child: MediaQuery(
      data: MediaQuery.of(context).copyWith(
        size: size,
        padding: EdgeInsets.zero,
        textScaler: TextScaler.noScaling,
      ),
      child: DefaultTextStyle(
        style: GameType.body(FontSizes.base),
        child: Stack(
          children: [
            const Positioned.fill(child: PageBackdrop()),
            Padding(
              padding: const EdgeInsets.all(Space.x14),
              child: Column(
                spacing: Space.x12,
                children: [
                  const _Brand(),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: size.width - 2 * Space.x14,
                        child: child,
                      ),
                    ),
                  ),
                  _Footer(invitation, address),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: Space.x8,
    children: [
      const BrandMark(size: 32),
      Text(
        'Game Night',
        style: GameType.display(24).copyWith(color: GameColors.onFelt),
      ),
    ],
  );
}

class _Footer extends StatelessWidget {
  const _Footer(this.invitation, this.address);

  final String invitation;
  final String address;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: Space.x16,
      vertical: Space.x8,
    ),
    decoration: BoxDecoration(
      color: GameColors.gold,
      borderRadius: BorderRadius.circular(Radii.pill),
    ),
    child: FittedBox(
      child: Row(
        spacing: Space.x8,
        children: [
          Text(
            invitation,
            style: GameType.body(
              FontSizes.body,
              weight: GameFonts.extraBold,
            ).copyWith(color: GameColors.goldInk),
          ),
          Text(
            address,
            textDirection: TextDirection.ltr,
            style: GameType.body(
              FontSizes.base,
              weight: GameFonts.black,
            ).copyWith(color: GameColors.goldInk),
          ),
        ],
      ),
    ),
  );
}
