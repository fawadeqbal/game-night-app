import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/features/play/bluff/bluff_game.dart';
import 'package:game_night/features/play/bluff/bluff_words.dart';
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

/// The table of Bluff: the pile in the middle, and a hand to choose cards
/// from. What they are is said with the next tap, and nobody checks it until
/// someone calls.
class BluffBoard extends ConsumerStatefulWidget {
  const BluffBoard(this.table, {super.key});

  final PlayTable table;

  @override
  ConsumerState<BluffBoard> createState() => _BluffBoardState();
}

class _BluffBoardState extends ConsumerState<BluffBoard> {
  final _chosen = <PlayingCard>{};

  /// The cards are chosen, and now what they are said to be.
  bool _isNaming = false;

  /// The last tap was one card too many.
  bool _isNudged = false;

  PlayTable get _table => widget.table;

  @override
  void didUpdateWidget(BluffBoard old) {
    super.didUpdateWidget(old);
    final state = BluffGame.stateOf(_table);
    final side = _sideOf(state);
    final hand = state.handOf(side.mine) ?? const [];
    _chosen.removeWhere((card) => !hand.contains(card));
    if (!_table.canPlay || state.rank != null) _isNaming = false;
    if (_chosen.length < BluffState.mostAtOnce) _isNudged = false;
  }

  CardSide _sideOf(BluffState state) =>
      CardSide.of(_table, [for (final seat in state.seats) seat.seat]);

  void _onTap(PlayingCard card) => setState(() {
    _isNudged = false;
    if (_chosen.remove(card)) {
      if (_chosen.isEmpty) _isNaming = false;
      return;
    }
    if (_chosen.length == BluffState.mostAtOnce) {
      _isNudged = true;
    } else {
      _chosen.add(card);
    }
  });

  void _onPlay(BluffState state) {
    final rank = state.rank;
    rank == null ? setState(() => _isNaming = true) : _say(rank);
  }

  void _say(int rank) {
    _table.onPlay(BluffPlay(_chosen.toList(), rank));
    setState(() => _isNaming = false);
  }

  void _call(BluffState state) {
    const move = BluffCall();
    _table.isMyTurn ? _table.onPlay(move) : _table.onCutIn?.call(move);
  }

  @override
  Widget build(BuildContext context) => MoveFilm(
    table: _table,
    timesOf: (event) {
      final film = PileFilm(BluffEvent.fromMap(event.data));
      return (total: film.total, marks: [film.landing, film.end]);
    },
    onMark: (event, passed) {
      if (passed > 1) return;
      switch (BluffEvent.fromMap(event.data)) {
        case BluffPlayed():
          ref.read(cueProvider)(Cue.place);
        case BluffCalled(:final to):
          final isMine = to == _sideOf(BluffGame.stateOf(_table)).mine;
          ref.read(cueProvider)(isMine ? Cue.loss : Cue.points);
        case BluffPassed():
      }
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
    final state = BluffGame.stateOf(_table);
    final side = _sideOf(state);
    final move = event == null ? null : BluffEvent.fromMap(event.data);
    final hand = state.handOf(side.mine);
    final isSaid = event != null && move != null && passed > 0;
    final canChoose = hand != null && !_table.view.isShowing && !_isEnd(state);
    return CardTable(
      table: _table,
      side: side,
      most: PlayingCard.pack.length ~/ BluffState.leastPlayers,
      story: _isNudged
          ? (text: words.blfMost, tone: StatusTone.warning)
          : isSaid
          ? words.bluffNews(_table, move, event.seat!)
          : move is BluffCalled
          ? (
              text: switch (CardSide.nameOf(_table, event!.seat!)) {
                null => words.blfCallsYou,
                final name => words.blfCalls(name),
              },
              tone: StatusTone.warning,
            )
          : words.bluffStory(_table, state),
      popId: (event?.id, passed),
      isPopLow: move is BluffCalled && passed == 1,
      pop: isSaid
          ? words.bluffPop(_table, move, event.seat!, isEnd: passed > 1)
          : null,
      hand: hand == null
          ? null
          : (
              cards: PlayingCard.sortedByRank([
                for (final card in hand)
                  // Those on their way to the pile are out of it already.
                  if (move is! BluffPlayed ||
                      event!.seat != side.mine ||
                      !_chosen.contains(card))
                    card,
              ]),
              playable: null,
              raised: _chosen,
              onTap: canChoose ? _onTap : null,
            ),
      panel: _isNaming && _table.canPlay
          ? ChoiceKeys(
              title: words.blfNameThem(_chosen.length),
              best: commonRank(_chosen),
              keys: {
                for (final rank in bluffRanks)
                  rank: (Text(rankPrint(rank)), words.rankName(rank)),
              },
              onChosen: _say,
            )
          : null,
      actions: _actions(words, state, side),
      middle: (spots, _) => PileTableView(
        spots: spots,
        pile: state.pile,
        last: state.last,
        claimed: state.rank,
        showing: event == null || move == null
            ? null
            : (
                film: PileFilm(move),
                time: time,
                from: side.placeOf(event.seat!),
                to: move is BluffCalled ? side.placeOf(move.to) : null,
              ),
      ),
    );
  }

  static bool _isEnd(BluffState state) => state.turn == null;

  List<Widget> _actions(
    AppLocalizations words,
    BluffState state,
    CardSide side,
  ) {
    final mine = side.mine;
    if (mine == null || _table.isReplay) return const [];
    final isIdle = !_table.view.isLocked && _table.view.hasStarted;
    final canCall =
        isIdle &&
        state.mayCall(mine) &&
        (_table.isMyTurn || _table.onCutIn != null);
    final canPlay = _table.canPlay && state.mayPlay(mine);
    final rank = state.rank;
    return [
      if (_table.canPlay && state.mayPass(mine))
        Flexible(
          child: GameButton(
            label: words.blfPass,
            kind: GameButtonKind.soft,
            compact: true,
            isTight: true,
            onPressed: () => _table.onPlay(const BluffPass()),
          ),
        ),
      if (canPlay && !_isNaming)
        Flexible(
          flex: 2,
          child: GameButton(
            label: _chosen.isEmpty
                ? words.blfPick
                : rank == null
                ? words.blfPut(_chosen.length)
                : words.blfPutAs(words.claimOf(_chosen.length, rank)),
            compact: true,
            isTight: true,
            onPressed: _chosen.isEmpty ? null : () => _onPlay(state),
          ),
        ),
      if (canCall)
        Flexible(
          child: GameButton(
            label: words.blfCall,
            kind: GameButtonKind.gold,
            compact: true,
            isTight: true,
            onPressed: () => _call(state),
          ),
        ),
    ];
  }
}
