import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';

/// `.rerb2`: throws the last roll away and rolls again, for a price. It sits
/// beside what there is to roll for and asks for a second tap.
class RerollButton extends StatefulWidget {
  const RerollButton({
    required this.label,
    required this.confirmLabel,
    required this.price,
    required this.onConfirmed,
    this.isTicket = false,
    super.key,
  });

  /// Read out, with the price in words.
  final String label;
  final String confirmLabel;

  /// In gems, or how many tickets there are when [isTicket].
  final int price;
  final bool isTicket;
  final VoidCallback onConfirmed;

  static const double height = 32;

  /// The same at any price.
  static const double width = 76;
  static const wait = Duration(seconds: 4);

  @override
  State<RerollButton> createState() => _RerollButtonState();
}

class _RerollButtonState extends State<RerollButton> {
  static const _light = Color(0xFFC9F3FF);
  static const _deep = Color(0xFF5CC8EA);
  static const _ink = Color(0xFF0B3C50);

  Timer? _armed;

  bool get _isArmed => _armed?.isActive ?? false;

  void _onTap() {
    if (_isArmed) {
      _armed?.cancel();
      widget.onConfirmed();
    } else {
      _armed = Timer(RerollButton.wait, () => setState(() {}));
    }
    setState(() {});
  }

  @override
  void dispose() {
    _armed?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ink = _isArmed ? GameColors.goldInk : _ink;
    return Semantics(
      liveRegion: _isArmed,
      child: Pressable(
        label: _isArmed ? widget.confirmLabel : widget.label,
        onTap: _onTap,
        // It can be touched a little over what is drawn.
        builder: (context, {required pressed}) => Container(
          width: RerollButton.width,
          height: HitTarget.button,
          alignment: Alignment.bottomCenter,
          child: Transform.scale(
            scale: pressed ? .94 : 1,
            child: Container(
              height: RerollButton.height,
              padding: const EdgeInsets.symmetric(horizontal: Space.x8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(RerollButton.height / 2),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: _isArmed
                      ? const [GameColors.gold, GameColors.gold]
                      : const [_light, _deep],
                ),
                boxShadow: [cssShadow(0, 4, 10, const Color(0x66000000))],
              ),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    spacing: 3,
                    children: [
                      GameIcon(GameIcons.playRedo, size: 17, color: ink),
                      const SizedBox(width: 2),
                      if (widget.isTicket)
                        Text('×', style: _price(ink))
                      else
                        const GemIcon(size: 14),
                      Text('${widget.price}', style: _price(ink)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Inside a button of one height, so it doesn't grow with the text.
  static TextStyle _price(Color ink) => GameType.body(
    FontSizes.body,
    weight: GameFonts.black,
    height: 1.1,
  ).copyWith(color: ink);
}
