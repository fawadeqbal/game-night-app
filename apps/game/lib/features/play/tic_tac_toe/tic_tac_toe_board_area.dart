import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/features/play/board_size.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/tic_tac_toe/tic_tac_toe_game.dart';
import 'package:game_night/features/play/tic_tac_toe/tic_tac_toe_hand.dart';
import 'package:game_night/features/play/tic_tac_toe/tic_tac_toe_words.dart';
import 'package:game_night/features/play/turn_call.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// The board of Tic tac toe, with taps on it and a line under it.
///
/// Your own mark is on the board the moment you make it. When the referee
/// tells it back, it isn't shown a second time.
class TicTacToeBoardArea extends ConsumerStatefulWidget {
  const TicTacToeBoardArea(this.table, {super.key});

  final PlayTable table;

  @override
  ConsumerState<TicTacToeBoardArea> createState() => _TicTacToeBoardAreaState();
}

class _TicTacToeBoardAreaState extends ConsumerState<TicTacToeBoardArea>
    with SingleTickerProviderStateMixin {
  static const double _largest = 620;

  late final _time = AnimationController(vsync: this)..addListener(_onTime);
  TicTacToeFilm? _film;

  /// The mark of the referee that is on the board now.
  ({RoomEvent event, TicTacToeEvent move})? _told;
  bool _hasLanded = false;

  /// The last tap was on a cell that is taken.
  bool _isNudged = false;
  int _films = 0;

  PlayTable get _table => widget.table;
  TicTacToeHand get _hand => ref.read(ticTacToeHandProvider.notifier);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_told == null && _table.view.isShowing) _tell();
  }

  @override
  void didUpdateWidget(TicTacToeBoardArea old) {
    super.didUpdateWidget(old);
    final view = _table.view;
    if (view.isShowing) {
      if (view.last!.id != _told?.event.id) _tell();
      return;
    }
    final wasTold = _told != null;
    _told = null;
    // The referee said no, or the move came some other way.
    final isRefused = !view.isLocked && ref.read(ticTacToeHandProvider) != null;
    if (!wasTold && !isRefused) return;
    _film = null;
    if (ref.read(ticTacToeHandProvider) != null) {
      unawaited(Future.microtask(() => mounted ? _hand.clear() : null));
    }
  }

  /// A mark of the referee, which may be the one this player just made.
  void _tell() {
    final event = _table.view.last!;
    final move = TicTacToeEvent.fromMap(event.data);
    _told = (event: event, move: move);
    _isNudged = false;
    final mine = _hand.on(_table, TicTacToeGame.stateOf(_table));
    if (mine == move.cell && _film != null) return;
    _show(TicTacToeFilm.of(move));
  }

  void _show(TicTacToeFilm film) {
    _film = film;
    _films++;
    _hasLanded = false;
    if (Motion.of(context).isReduced) {
      _time.value = 1;
      _hasLanded = true;
      return;
    }
    _time.duration = Motion.of(context).paced(film.total);
    unawaited(_time.forward(from: 0));
  }

  void _onTime() {
    final film = _film;
    if (film == null || _hasLanded) return;
    if (film.total * _time.value >= film.landing) {
      setState(() => _hasLanded = true);
    }
  }

  void _onTap(int cell) {
    final state = TicTacToeGame.stateOf(_table);
    if (_hand.on(_table, state) != null) return;
    if (!state.position.open.contains(cell)) {
      return setState(() => _isNudged = true);
    }
    _isNudged = false;
    _hand.mark(_table, state, cell);
    setState(
      () => _show(
        TicTacToeFilm(position: state.position.marked(cell), cell: cell),
      ),
    );
    ref.read(cueProvider)(Cue.place);
    _table.onPlay(TicTacToeMove(cell));
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  /// Null when it is you.
  String? _nameOf(int? seat) {
    final player = _table.view.snapshot.players
        .where((player) => player.seat == seat)
        .firstOrNull;
    return player == null || _table.isMe(player) ? null : player.name;
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    ref.watch(ticTacToeHandProvider);
    final state = TicTacToeGame.stateOf(_table);
    final cell = _hand.on(_table, state);
    final (:text, :tone) = _story(words, state);
    return Column(
      children: [
        const Spacer(),
        SizedBox.square(
          dimension: BoardSize.of(context, largest: _largest),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: _board(words, state, cell)),
              Positioned.fill(
                child: BoardPop(
                  id: (_films, _hasLanded),
                  pop: _pop(words, state),
                ),
              ),
              Positioned.fill(child: _call(words, state)),
            ],
          ),
        ),
        const SizedBox(height: BoardSize.gap),
        StatusPill(text, tone: tone),
        const Spacer(),
      ],
    );
  }

  Widget _board(AppLocalizations words, TicTacToeState state, int? cell) {
    final film = _film;
    final position = cell == null
        ? state.position
        : state.position.marked(cell);
    return TicTacToeBoardView(
      position: position,
      isMyTurn: _table.isMyTurn && cell == null,
      showing: film == null ? null : (film: film, time: _time),
      labelOf: (at) => words.cellOf(at, position.marks[at]),
      onTap: _table.canPlay && cell == null ? _onTap : null,
    );
  }

  ({String? text, StatusTone tone}) _story(
    AppLocalizations words,
    TicTacToeState state,
  ) {
    const nothing = (text: null, tone: StatusTone.plain);
    if (_told case (event: _, :final move) when _hasLanded) {
      if (move.end case final end?) {
        return (
          text: '${_winner(words, state, move)} · ${words.endsWith(end)}',
          tone: move.winner == null ? StatusTone.plain : StatusTone.good,
        );
      }
    }
    final view = _table.view;
    if (view.isPlaying && !view.hasStarted) {
      return (text: words.waitingForBoards, tone: StatusTone.plain);
    }
    if (_isNudged && _table.canPlay) {
      return (text: words.tttTaken, tone: StatusTone.warning);
    }
    if (_table.canPlay && state.position.made == 0) {
      return (text: words.tttFirst, tone: StatusTone.mine);
    }
    return _late(words) ?? nothing;
  }

  /// The clock made the last move: it says so until the next one.
  ({String? text, StatusTone tone})? _late(AppLocalizations words) {
    final last = _table.view.last;
    if (last == null || last.data['auto'] != true) return null;
    final name = _nameOf(last.seat);
    return (
      text: name == null ? words.katAutoYou : words.katAuto(name),
      tone: StatusTone.warning,
    );
  }

  String _winner(
    AppLocalizations words,
    TicTacToeState state,
    TicTacToeEvent move,
  ) => words.wonRow(
    move,
    winner: switch (move.winner) {
      null => null,
      final mark => _nameOf(state.seatOf(mark)),
    },
  );

  PopText? _pop(AppLocalizations words, TicTacToeState state) =>
      switch (_told) {
        (event: _, :final move) when _hasLanded && move.end != null => PopText(
          _winner(words, state, move),
          PopKind.big,
          detail: words.endsWith(move.end!),
        ),
        _ => null,
      };

  Widget _call(AppLocalizations words, TicTacToeState state) {
    final onTurn = _table.onTurn;
    if (onTurn == null) return const SizedBox.shrink();
    final isFirst = state.position.made == 0;
    return TurnCall(
      // The turns are so short that only the first one is called. The bar and
      // the edge of the board tell the others.
      turn: isFirst ? state.turn : null,
      isMine: _table.isMyTurn,
      isFirst: isFirst,
      title: _table.isYou ? words.youGoFirst : words.goesFirst(onTurn.name),
      detail: words.tttPlays(words.signOf(state.position.next)),
    );
  }
}
