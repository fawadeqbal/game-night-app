import 'package:flutter/widgets.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';

/// A line of words with amounts of coins in it, such as "Entry 5,000 · Prize
/// 10K", with a coin before each. The words come from a translation, with
/// [CoinText.amount] in place of every number.
class CoinText extends StatelessWidget {
  const CoinText(
    this.text, {
    this.style,
    this.coinSize,
    this.spoken,
    super.key,
  });

  final String text;

  /// Read out instead of [text], when it doesn't say what the numbers are.
  final String? spoken;
  final TextStyle? style;

  /// A little bigger than the letters when null.
  final double? coinSize;

  static const _mark = '\u{E000}';
  static const _gem = '\u{E001}';
  static final _marks = RegExp('[$_mark$_gem]');

  /// Coins, shortened. A pot that can still grow has a plus. A [isStake] is
  /// round, so it can be shorter still.
  static String amount(
    int coins, {
    bool canGrow = false,
    bool isStake = false,
  }) =>
      '$_mark${isStake ? formatStake(coins) : formatShort(coins)}'
      '${canGrow ? '+' : ''}';

  static String gems(int gems) => '$_gem${formatShort(gems)}';

  /// [text] without the marks, for a screen reader.
  static String plain(String text) => text.replaceAll(_marks, '');

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.merge(this.style);
    final size = coinSize ?? (style.fontSize ?? 14) * 1.15;
    final signs = [for (final sign in _marks.allMatches(text)) sign[0]];
    return Text.rich(
      TextSpan(
        children: [
          for (final (i, part) in text.split(_marks).indexed) ...[
            if (i > 0)
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 3),
                  child: signs[i - 1] == _gem
                      ? GemIcon(size: size)
                      : CoinIcon(size: size),
                ),
              ),
            TextSpan(text: part),
          ],
        ],
      ),
      style: this.style,
      semanticsLabel: spoken ?? plain(text),
    );
  }
}
