import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/features/play/cards/card_side.dart';
import 'package:game_night/features/play/cards/card_table.dart';
import 'package:game_night/features/play/cards/card_words.dart';
import 'package:game_night/features/play/cards/move_film.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// A move of a game with tricks: a card, or null for something that was said.
typedef TrickMove = ({
  PlayingCard? card,

  /// The seat of who took the trick with it.
  int? winner,
  bool isHandOver,
  bool isOver,
  bool isAuto,
});

/// What a game with tricks shows on its table now.
typedef TrickStand = ({
  /// The trick that lies there, and who led it.
  List<PlayingCard> trick,
  int lead,
  CardSuit? trumps,

  /// What this player holds. Null when this phone doesn't know.
  List<PlayingCard>? hand,

  /// What the player on turn may play. Null when nobody plays a card now.
  List<PlayingCard>? allowed,
});

/// A table of four who play tricks, for Rung and for Call Break.
class TrickBoard extends ConsumerStatefulWidget {
  const TrickBoard({
    required this.table,
    required this.stand,
    required this.moveOf,
    required this.onCard,
    required this.storyOf,
    required this.popOf,
    this.badges = const {},
    this.tags = const {},
    this.panel,
    this.overOf,
    super.key,
  });

  final PlayTable table;
  final TrickStand stand;
  final TrickMove Function(RoomEvent move) moveOf;
  final ValueChanged<PlayingCard> onCard;

  /// What is said under the table, with the move that has just landed.
  final CardStory Function(RoomEvent? landed) storyOf;
  final PopText? Function(RoomEvent landed) popOf;
  final Map<int, Widget> badges;
  final Map<int, String> tags;
  final Widget? panel;

  /// How the hand went, when it ended with that move.
  final Widget? Function(RoomEvent move)? overOf;

  static const seats = [0, 1, 2, 3];

  /// As many as a hand has.
  static const _most = 13;

  static TrickFilm filmOf(TrickMove move) => TrickFilm(
    isCard: move.card != null,
    isFull: move.winner != null,
    isHandOver: move.isHandOver,
    isOver: move.isOver,
  );

  @override
  ConsumerState<TrickBoard> createState() => _TrickBoardState();
}

class _TrickBoardState extends ConsumerState<TrickBoard> {
  /// Tapped, and on its way to the referee.
  PlayingCard? _sent;

  /// The last tap was on a card that can't be played.
  bool _isNudged = false;

  PlayTable get _table => widget.table;

  @override
  void didUpdateWidget(TrickBoard old) {
    super.didUpdateWidget(old);
    if (_table.view.isShowing || _table.canPlay) _sent = null;
    if (!_table.isMyTurn) _isNudged = false;
  }

  void _onTap(PlayingCard card) {
    if (!_table.canPlay) return;
    if (!(widget.stand.allowed?.contains(card) ?? false)) {
      return setState(() => _isNudged = true);
    }
    setState(() {
      _sent = card;
      _isNudged = false;
    });
    widget.onCard(card);
  }

  @override
  Widget build(BuildContext context) => MoveFilm(
    table: _table,
    timesOf: (event) {
      final film = TrickBoard.filmOf(widget.moveOf(event));
      return (
        total: film.total,
        marks: [film.landing, if (film.isFull) film.end],
      );
    },
    onMark: (event, passed) {
      final move = widget.moveOf(event);
      if (move.card == null || passed > 1) return;
      final mine = CardSide.of(_table, TrickBoard.seats).mine;
      final isMine = mine != null && move.winner == mine;
      ref.read(cueProvider)(isMine ? Cue.points : Cue.place);
    },
    builder: _build,
  );

  Widget _build(
    BuildContext context,
    RoomEvent? event,
    Animation<double> time,
    int passed,
  ) {
    final words = AppLocalizations.of(context);
    final stand = widget.stand;
    final side = CardSide.of(_table, TrickBoard.seats);
    final move = event == null ? null : widget.moveOf(event);
    final landed = passed > 0 ? event : null;
    final isMine = _table.isMyTurn && !_table.view.isShowing;
    final played = move?.card;
    final hand = stand.hand;
    final canTap = stand.allowed != null && _table.canPlay;
    return CardTable(
      table: _table,
      side: side,
      most: TrickBoard._most,
      badges: widget.badges,
      tags: widget.tags,
      panel: event == null ? widget.panel : null,
      story: _isNudged && canTap
          ? (text: _why(words), tone: StatusTone.warning)
          : widget.storyOf(landed),
      popId: (event?.id, passed),
      pop: landed == null ? null : widget.popOf(landed),
      over: passed > 1 && event != null ? widget.overOf?.call(event) : null,
      hand: hand == null
          ? null
          : (
              // The card that flies isn't in the hand any more.
              cards: PlayingCard.sorted([
                for (final card in hand)
                  if (event?.seat != side.mine || card != played) card,
              ]),
              playable: isMine && _sent == null ? stand.allowed?.toSet() : null,
              raised: {?_sent},
              onTap: canTap ? _onTap : null,
            ),
      middle: (spots, inHand) => TrickTableView(
        spots: spots,
        trick: [
          for (final (at, card) in stand.trick.indexed)
            (
              card: card,
              place: side.placeOf(TrickHistory.seatAt(stand.lead, at)),
            ),
        ],
        best: _best(side, passed > 0 ? played : null),
        showing: event == null || move == null
            ? null
            : (
                film: TrickBoard.filmOf(move),
                time: time,
                played: played == null
                    ? null
                    : (card: played, place: side.placeOf(event.seat!)),
                from: played == null ? null : _from(inHand, hand, played),
                winner: switch (move.winner) {
                  null => null,
                  final seat => side.placeOf(seat),
                },
              ),
      ),
    );
  }

  /// Where the card that flies was. The hand has closed up over it already.
  Offset? _from(
    Offset? Function(PlayingCard card) inHand,
    List<PlayingCard>? hand,
    PlayingCard played,
  ) {
    if (hand == null || !hand.contains(played)) return null;
    final sorted = PlayingCard.sorted(hand);
    final at = sorted.indexOf(played);
    final beside = at + 1 < sorted.length
        ? sorted[at + 1]
        : at > 0
        ? sorted[at - 1]
        : null;
    return beside == null ? null : inHand(beside);
  }

  /// The place of the best card that lies there.
  int? _best(CardSide side, PlayingCard? played) {
    final TrickStand(:trick, :lead, :trumps) = widget.stand;
    final best = Trick([...trick, ?played]).bestAt(trumps);
    return best == null ? null : side.placeOf(TrickHistory.seatAt(lead, best));
  }

  /// Why a card can't be played.
  String _why(AppLocalizations words) {
    final TrickStand(:trick, :allowed, :hand) = widget.stand;
    final suit = Trick(trick).suit;
    if (suit == null || allowed == null) return words.crdNotNow;
    final hasSuit = hand?.any((card) => card.suit == suit) ?? false;
    final mustWin =
        allowed.length <
        (hasSuit
            ? hand!.where((card) => card.suit == suit).length
            : hand?.length ?? 0);
    return hasSuit && !mustWin
        ? words.crdFollow(words.suitName(suit))
        : hasSuit
        ? words.crdFollowHigher(words.suitName(suit))
        : words.crdMustWin;
  }
}
