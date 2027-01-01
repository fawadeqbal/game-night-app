import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/src/cards/card_view.dart';

/// Where each card of a hand lies. Many cards lie in rows over each other, so
/// that every corner can be read and tapped.
@immutable
final class HandLayout {
  const HandLayout._(this.width, this.card, this._rows);

  /// Room for [count] cards on a place [width] wide. With [keep] it is as high
  /// as for that many, so that nothing moves while cards are played.
  factory HandLayout(int count, double width, {int keep = 0}) {
    final card = (width * _share).clamp(_smallest, _biggest).floorToDouble();
    final most = math.max(count, keep);
    final height = _rowsOf(most);
    final rows = math.min(height, _rowsOf(count));
    return HandLayout._(width, card, (
      count: rows,
      height: height,
      cards: [
        for (var row = 0; row < rows; row++)
          (count * (row + 1) / rows).round() - (count * row / rows).round(),
      ],
    ));
  }

  static const _share = .165;
  static const double _smallest = 48;
  static const double _biggest = 84;
  static const _inOne = 7;
  static const _inTwo = 18;

  /// What is seen of a card under the next row.
  static const _strip = .56;

  /// Room over the first row for a card that is chosen.
  static const double rise = 12;
  static const double _gap = 4;

  static int _rowsOf(int count) => count <= _inOne
      ? 1
      : count <= _inTwo
      ? 2
      : 3;

  final double width;

  /// How wide a card is.
  final double card;
  final ({int count, int height, List<int> cards}) _rows;

  double get _cardHeight => card * cardHeight;
  double get height => rise + _cardHeight * (1 + _strip * (_rows.height - 1));

  /// The top left corner of card number [index].
  Offset at(int index) {
    var row = 0;
    var before = 0;
    while (index - before >= _rows.cards[row]) {
      before += _rows.cards[row++];
    }
    final inRow = _rows.cards[row];
    final step = inRow == 1
        ? 0.0
        : math.min(card + _gap, (width - card) / (inRow - 1));
    final left = (width - card - step * (inRow - 1)) / 2;
    final up = _rows.count - 1 - row;
    return Offset(
      left + step * (index - before),
      height - _cardHeight - up * _strip * _cardHeight,
    );
  }

  Offset middleOf(int index) => at(index) + Offset(card / 2, _cardHeight / 2);
}

/// The cards this player holds.
class CardHand extends StatelessWidget {
  const CardHand({
    required this.cards,
    required this.labelOf,
    this.keep = 0,
    this.playable,
    this.raised = const {},
    this.onTap,
    super.key,
  });

  final List<PlayingCard> cards;

  /// See [HandLayout].
  final int keep;

  /// What can be played now. The others are darker. Null is all of them.
  final Set<PlayingCard>? playable;

  /// Chosen, or on their way to the table.
  final Set<PlayingCard> raised;

  /// Null when taps do nothing.
  final ValueChanged<PlayingCard>? onTap;
  final String Function(PlayingCard card) labelOf;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final layout = HandLayout(cards.length, box.maxWidth, keep: keep);
      final time = Motion.of(context).turn;
      return SizedBox(
        height: layout.height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (index, card) in cards.indexed)
              _place(layout, index, card, time),
          ],
        ),
      );
    },
  );

  Widget _place(HandLayout layout, int index, PlayingCard card, Duration time) {
    final at = layout.at(index);
    final isRaised = raised.contains(card);
    final canPlay = playable?.contains(card) ?? true;
    final onTap = this.onTap;
    final tap = onTap == null || !canPlay ? null : () => onTap(card);
    return AnimatedPositioned(
      key: ValueKey(card.code),
      duration: time,
      curve: Curves.easeOut,
      left: at.dx,
      top: at.dy - (isRaised ? HandLayout.rise : 0),
      child: Semantics(
        button: onTap != null,
        enabled: tap != null,
        selected: isRaised,
        label: labelOf(card),
        onTap: tap,
        child: GestureDetector(
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          // A card that can't be played says why, so its tap counts too.
          onTap: onTap == null ? null : () => onTap(card),
          child: RepaintBoundary(
            child: CardView(
              card,
              width: layout.card,
              isVeiled: !canPlay,
              edge: isRaised ? CardColors.chosen : null,
            ),
          ),
        ),
      ),
    );
  }
}
