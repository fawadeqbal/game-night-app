import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/play/cards/card_cover.dart';
import 'package:game_night/features/play/cards/card_side.dart';
import 'package:game_night/features/play/cards/card_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/play_seats.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// What is said under the table.
typedef CardStory = ({String? text, StatusTone tone});

/// What this player holds and may do with it.
typedef CardsInHand = ({
  List<PlayingCard> cards,

  /// Null when everything can be played.
  Set<PlayingCard>? playable,
  Set<PlayingCard> raised,
  ValueChanged<PlayingCard>? onTap,
});

/// A card table: everyone in their place, something in the [middle], and this
/// player's own cards at the foot. Every card game is played on it.
class CardTable extends ConsumerStatefulWidget {
  const CardTable({
    required this.table,
    required this.side,
    required this.middle,
    required this.story,
    required this.most,
    this.hand,
    this.badges = const {},
    this.tags = const {},
    this.panel,
    this.actions,
    this.pop,
    this.popId,
    this.isPopLow = false,
    this.over,
    super.key,
  });

  final PlayTable table;
  final CardSide side;

  /// What lies on the table. It gets where everyone sits, and where a card of
  /// this player's hand is.
  final Widget Function(
    CardSpots spots,
    Offset? Function(PlayingCard card) inHand,
  )
  middle;
  final CardStory story;

  /// How many cards a hand has at most, so that the table keeps its place.
  final int most;

  /// Null when this phone doesn't know any: someone watches.
  final CardsInHand? hand;

  /// By seat.
  final Map<int, Widget> badges;
  final Map<int, String> tags;

  /// Something to choose, over the foot of the table.
  final Widget? panel;

  /// What can be done beside playing a card. Null for a game without that.
  final List<Widget>? actions;
  final PopText? pop;

  /// It comes up under the middle of the table, and not over it.
  final bool isPopLow;
  final Object? popId;

  /// Over everything, such as how a hand ended.
  final Widget? over;

  static const double _widest = 620;
  static const double _gap = 6;
  static const double _actions = 48;

  @override
  ConsumerState<CardTable> createState() => _CardTableState();
}

class _CardTableState extends ConsumerState<CardTable> {
  /// On a phone that goes round: whose cards may be seen now.
  int? _open;

  PlayTable get _table => widget.table;

  bool get _isCovered =>
      _table.isShared && widget.side.mine != null && widget.side.mine != _open;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = math.min(box.maxWidth, CardTable._widest);
      final hand = widget.hand;
      final foot = hand == null
          ? TableSeat.heightIn(context)
          : HandLayout(hand.cards.length, width, keep: widget.most).height;
      final actions = widget.actions == null
          ? 0.0
          : CardTable._actions + CardTable._gap;
      final high =
          box.maxHeight -
          foot -
          actions -
          StatusPill.heightIn(context) -
          2 * CardTable._gap;
      final spots = CardSpots(
        Size(width, math.max(high, 120)),
        players: widget.side.seats.length,
        seat: Size(TableSeat.width, TableSeat.heightIn(context)),
      );
      return Center(
        child: SizedBox(
          width: width,
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              // Short screens with large text: the foot stays in sight.
              OverflowBox(
                alignment: Alignment.bottomCenter,
                minHeight: 0,
                maxHeight: double.infinity,
                child: _column(spots, foot, actions),
              ),
              ?widget.over,
            ],
          ),
        ),
      );
    },
  );

  Widget _column(CardSpots spots, double foot, double actions) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: CardTable._gap,
    children: [
      SizedBox.fromSize(size: spots.size, child: _top(spots)),
      StatusPill(widget.story.text, tone: widget.story.tone),
      if (actions > 0)
        SizedBox(
          height: CardTable._actions,
          child: _isCovered
              ? null
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: Space.x8,
                  children: widget.actions!,
                ),
        ),
      SizedBox(height: foot, child: _foot()),
    ],
  );

  Widget _top(CardSpots spots) {
    final seats = widget.side.seats;
    final Size(:width, :height) = spots.seat;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final (place, seat) in seats.indexed)
          if (place > 0)
            Positioned.fromRect(
              key: ValueKey(seat),
              rect: Rect.fromCenter(
                center: spots.seatAt(place),
                width: width,
                height: height,
              ),
              child: _seat(seat),
            ),
        Positioned.fill(
          child: IgnorePointer(
            child: widget.middle(spots, (card) => _inHand(spots, card)),
          ),
        ),
        Positioned.fill(
          // Not over the cards that were turned over for everyone to see.
          top: widget.isPopLow
              ? spots.center.dy + spots.card * cardHeight * .42
              : 0,
          child: OverflowBox(
            maxHeight: double.infinity,
            child: BoardPop(id: widget.popId, pop: widget.pop),
          ),
        ),
        if (widget.panel case final panel? when !_isCovered)
          Positioned(left: 0, right: 0, bottom: 0, child: Center(child: panel)),
      ],
    );
  }

  /// The middle of [card] in the hand, as the table sees it.
  Offset? _inHand(CardSpots spots, PlayingCard card) {
    final cards = widget.hand?.cards ?? const [];
    final index = cards.indexOf(card);
    if (index < 0) return null;
    final layout = HandLayout(
      cards.length,
      spots.size.width,
      keep: widget.most,
    );
    final between =
        StatusPill.heightIn(context) +
        2 * CardTable._gap +
        (widget.actions == null ? 0 : CardTable._actions + CardTable._gap);
    return layout.middleOf(index) + Offset(0, spots.size.height + between);
  }

  Widget _seat(int seat) {
    final words = AppLocalizations.of(context);
    final game = playGames[_table.view.room.game]!;
    return TableSeat(
      seatInfoOf(
        ref,
        _table,
        CardSide.playerIn(_table, seat),
        words,
        gap: game.backdropColor(GameColors.of(context)),
        hasMarker: false,
      ),
      badge: widget.badges[seat],
      tag: widget.tags[seat],
    );
  }

  Widget _foot() {
    final words = AppLocalizations.of(context);
    final hand = widget.hand;
    if (hand == null) return Center(child: _seat(widget.side.seats.first));
    if (_isCovered) {
      return CardCover(
        name: _table.onTurn?.name ?? '',
        onShow: () => setState(() => _open = widget.side.mine),
      );
    }
    return CardHand(
      cards: hand.cards,
      keep: widget.most,
      playable: hand.playable,
      raised: hand.raised,
      onTap: hand.onTap,
      labelOf: words.cardName,
    );
  }
}
