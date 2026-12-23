import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// A count bubble (`.tiles .badge`, `.ib .dot`): gold pill with a number.
class CountBadge extends StatelessWidget {
  const CountBadge({
    required this.count,
    this.size = 22,
    this.hasRing = false,
    super.key,
  }) : _isAlert = false,
       _isLive = false,
       _isOnFelt = true;

  /// White on red with a ring of the card, for the menu (`.mi .badge`).
  const CountBadge.alert({required this.count, super.key})
    : size = 21,
      hasRing = true,
      _isAlert = true,
      _isLive = false,
      _isOnFelt = false;

  /// White on red with a thin ring of the felt, for the bell (`.nbadge`).
  const CountBadge.bell({required this.count, super.key})
    : size = 19,
      hasRing = true,
      _isAlert = true,
      _isLive = false,
      _isOnFelt = true;

  /// Green, for what is open right now (`.ocount`).
  const CountBadge.live({required this.count, super.key})
    : size = 18,
      hasRing = false,
      _isAlert = false,
      _isLive = true,
      _isOnFelt = true;

  static const alertFill = Color(0xFFFF3B4F);

  final int count;
  final bool _isAlert;
  final bool _isLive;
  final bool _isOnFelt;

  static const _liveFill = Color(0xFF31C46C);
  static const _liveInk = Color(0xFF06301A);

  /// 22 on menu tiles, 16 on icon buttons.
  final double size;

  /// A ring of what is under it, so it stands off.
  final bool hasRing;

  @override
  Widget build(BuildContext context) => Container(
    height: _isAlert ? size : null,
    constraints: BoxConstraints(minWidth: size, minHeight: size),
    padding: EdgeInsets.symmetric(
      horizontal: size > 19
          ? 6
          : size > 18
          ? 5
          : 3,
    ),
    decoration: BoxDecoration(
      color: _isAlert
          ? alertFill
          : _isLive
          ? _liveFill
          : GameColors.gold,
      borderRadius: BorderRadius.circular(Radii.pill),
      boxShadow: hasRing
          ? [
              if (!_isOnFelt) cssShadow(0, 2, 4, const Color(0x33000000)),
              BoxShadow(
                color: _isOnFelt
                    ? GameColors.of(context).felt
                    : GameColors.of(context).card,
                spreadRadius: !_isAlert
                    ? 3
                    : _isOnFelt
                    ? 2
                    : 2.5,
              ),
            ]
          : null,
    ),
    // As big as the number asks for, however much room there is.
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: Text(
        count > 99 ? '99+' : '$count',
        style:
            GameType.body(
              !_isOnFelt
                  ? FontSizes.chip
                  : size > 19
                  ? FontSizes.label
                  : FontSizes.caption,
              weight: GameFonts.black,
              height: 1,
            ).copyWith(
              color: _isAlert
                  ? GameColors.onFelt
                  : _isLive
                  ? _liveInk
                  : GameColors.goldInk,
            ),
      ),
    ),
  );
}
