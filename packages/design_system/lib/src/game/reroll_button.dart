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
/// on the shoulder of the Roll button and asks for a second tap.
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

  static const double size = 44;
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
    final shade = GameColors.of(context).shade;
    final ink = _isArmed ? GameColors.goldInk : _ink;
    return Semantics(
      liveRegion: _isArmed,
      child: Pressable(
        label: _isArmed ? widget.confirmLabel : widget.label,
        onTap: _onTap,
        builder: (context, {required pressed}) => SizedBox.square(
          dimension: HitTarget.button,
          child: Center(
            child: Transform.scale(
              scale: pressed ? .92 : 1,
              child: Container(
                width: RerollButton.size,
                height: RerollButton.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: _isArmed
                        ? const [GameColors.gold, GameColors.gold]
                        : const [_light, _deep],
                  ),
                  boxShadow: [
                    cssShadow(0, 4, 10, const Color(0x66000000)),
                    cssShadow(0, 0, 0, shade, spread: 3),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GameIcon(GameIcons.playRedo, size: 17, color: ink),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 1,
                      children: [
                        if (widget.isTicket)
                          Text('×', style: _price(ink))
                        else
                          const GemIcon(size: 11),
                        Text('${widget.price}', style: _price(ink)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Inside a fixed circle, so it doesn't grow with the text.
  static TextStyle _price(Color ink) => GameType.body(
    FontSizes.caption,
    weight: GameFonts.black,
    height: 1.1,
  ).copyWith(color: ink);
}
