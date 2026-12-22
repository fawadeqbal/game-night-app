import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';
import 'package:material_ui/material_ui.dart';

/// `.wb`: how many coins or gems there are, on their own metal.
class BalanceCard extends StatelessWidget {
  const BalanceCard.coins({
    required this.amount,
    required this.label,
    required this.spokenLabel,
    super.key,
  }) : _isGems = false;

  const BalanceCard.gems({
    required this.amount,
    required this.label,
    required this.spokenLabel,
    super.key,
  }) : _isGems = true;

  /// Kept short, such as "12.4K".
  final String amount;
  final String label;

  /// With the whole amount.
  final String spokenLabel;
  final bool _isGems;

  static const _gold = [Color(0xFFFFE48A), Color(0xFFFFC94D)];
  static const _goldInk = Color(0xFF3A2200);
  static const _goldEdge = Color(0xFFC9962A);
  static const _ice = [Color(0xFFDFF8FF), Color(0xFF8FE0F5)];
  static const _iceInk = Color(0xFF0B3C50);
  static const _iceEdge = Color(0xFF3F9FBD);
  static const double _icon = 34;
  static const double _amount = 36;
  static const double _radius = 20;

  @override
  Widget build(BuildContext context) {
    final ink = _isGems ? _iceInk : _goldInk;
    return Semantics(
      label: spokenLabel,
      excludeSemantics: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: Space.x6),
        padding: const EdgeInsets.all(Space.x14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_radius),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _isGems ? _ice : _gold,
          ),
          boxShadow: [
            cssShadow(0, 12, 22, const Color(0x40000000)),
            cssShadow(0, 6, 0, _isGems ? _iceEdge : _goldEdge),
          ],
        ),
        child: Column(
          spacing: Space.x2,
          children: [
            if (_isGems)
              const GemIcon(size: _icon)
            else
              const CoinIcon(size: _icon),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                amount,
                style: GameType.display(
                  _amount,
                  letterSpacing: 0,
                ).copyWith(color: ink),
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GameType.body(
                FontSizes.chip,
                weight: GameFonts.black,
              ).copyWith(color: ink),
            ),
          ],
        ),
      ),
    );
  }
}
