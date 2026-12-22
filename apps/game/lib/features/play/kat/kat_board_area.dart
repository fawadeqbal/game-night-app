import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/features/play/board_size.dart';
import 'package:game_night/features/play/kat/kat_game.dart';
import 'package:game_night/features/play/kat/kat_hand.dart';
import 'package:game_night/features/play/kat/kat_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/turn_call.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// The board of Kat, with taps on it and a line under it.
///
/// Your own move is on the board the moment you make it. When the referee
/// tells it back, it isn't shown a second time.
class KatBoardArea extends ConsumerStatefulWidget {
  const KatBoardArea(this.table, {super.key});

  final PlayTable table;

  @override
  ConsumerState<KatBoardArea> createState() => _KatBoardAreaState();
}

class _KatBoardAreaState extends ConsumerState<KatBoardArea>
    with SingleTickerProviderStateMixin {
  static const double _largest = 720;

  late final _time = AnimationController(vsync: this)..addListener(_onTime);
  KatFilm? _film;

  /// The move of the referee that is on the board now.
  ({RoomEvent event, KatEvent move})? _told;
  bool _hasLanded = false;
  int _films = 0;
  KatRows? _rows;

  PlayTable get _table => widget.table;
  KatHands get _hands => ref.read(katHandProvider.notifier);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_told == null && _table.view.isShowing) _tell();
  }

  @override
  void didUpdateWidget(KatBoardArea old) {
    super.didUpdateWidget(old);
    final view = _table.view;
    if (view.isShowing) {
      if (view.last!.id != _told?.event.id) _tell();
      return;
    }
    final wasTold = _told != null;
    _told = null;
    // The referee said no, or the move came some other way.
    final isRefused = !view.isLocked && ref.read(katHandProvider).isWhole;
    if (!wasTold && !isRefused) return;
    _film = null;
    if (ref.read(katHandProvider) != KatHand.empty) {
      unawaited(Future.microtask(() => mounted ? _hands.clear() : null));
    }
  }

  /// A move of the referee, which may be the one this player just made.
  void _tell() {
    final event = _table.view.last!;
    final move = KatEvent.fromMap(event.data);
    _told = (event: event, move: move);
    final mine = _hands.on(_table, KatGame.stateOf(_table)).move;
    final made = move.turn?.move;
    if (mine != null && made?.to == mine.to && made?.from == mine.from) {
      _hasLanded = true;
      return;
    }
    _show(KatFilm.of(move));
  }

  void _show(KatFilm film) {
    _film = film;
    _films++;
    _hasLanded = false;
    if (Motion.of(context).isReduced) {
      _time.value = 1;
      _land();
      return;
    }
    _time.duration = Motion.of(context).paced(film.total);
    unawaited(_time.forward(from: 0));
  }

  void _onTime() {
    final film = _film;
    if (film == null || _hasLanded) return;
    if (film.total * _time.value >= film.landing) setState(_land);
  }

  void _land() {
    _hasLanded = true;
    final film = _film!;
    if (film.showsStep) _lightRows(film);
  }

  /// The rows the piece closed, if any.
  void _lightRows(KatFilm film) {
    final move = film.move;
    if (move == null) return;
    final board = KatGame.stateOf(_table).book.board;
    final from = move.from;
    final pieces =
        (from == null ? film.mine : film.mine & ~(1 << from)) | 1 << move.to;
    final rows = [
      for (final (at, bits) in board.millBits.indexed)
        if (bits >> move.to & 1 == 1 && bits & pieces == bits) board.mills[at],
    ];
    if (rows.isEmpty) return;
    _rows = (id: _films, rows: rows);
    ref.read(buzzProvider)(BuzzKind.medium);
  }

  void _onTap(int point) {
    final state = KatGame.stateOf(_table);
    final before = _hands.on(_table, state);
    final position = state.position;
    final tap = _hands.tap(_table, state, point);
    final move = ref.read(katHandProvider).move;
    void film({required bool showsStep}) => setState(
      () => _show(
        KatFilm(
          mine: position.of(position.side),
          theirs: before.move == null
              ? position.of(position.side.other)
              : [for (final gone in before.move!.takes) ~(1 << gone)].fold(
                  position.of(position.side.other),
                  (all, mask) => all & mask,
                ),
          side: position.side,
          showsStep: showsStep,
          hasFlown: state.book.canFly(position, position.side),
          move: KatMove(
            move!.to,
            from: move.from,
            takes: showsStep ? const [] : [point],
          ),
        ),
      ),
    );
    switch (tap) {
      case KatTap.nothing || KatTap.chosen:
        ref.read(buzzProvider)(BuzzKind.light);
      case KatTap.undone:
        setState(() => _film = null);
      case KatTap.moved || KatTap.closed:
        film(showsStep: true);
      case KatTap.taken:
        film(showsStep: false);
    }
    final hand = ref.read(katHandProvider);
    if (hand.isWhole) _table.onPlay(hand.move);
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
    ref.watch(katHandProvider);
    final state = KatGame.stateOf(_table);
    final hand = _hands.on(_table, state);
    final (:text, :tone) = _story(words, state, hand);
    return Column(
      children: [
        const Spacer(),
        SizedBox.square(
          dimension: BoardSize.of(context, largest: _largest),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: _board(words, state, hand)),
              Positioned.fill(
                child: BoardPop(
                  id: (_films, _told?.event.id, _hasLanded),
                  pop: _pop(words, state, hand),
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

  Widget _board(AppLocalizations words, KatState state, KatHand hand) {
    final KatState(:book, :position) = state;
    final board = book.board;
    final film = _film;
    final mine = _table.view.snapshot.players.where(_table.isMe).firstOrNull;
    final (light, dark) = hand.piecesOn(state);
    return KatBoardView(
      board: board,
      pieces: (light, dark),
      bottom: mine != null
          ? state.sideOf(mine.seat)
          : _table.isShared
          ? position.side
          : KatSide.light,
      marks: _table.canPlay
          ? hand.marksOn(state, isLanded: _hasLanded)
          : KatBoardView.noMarks,
      isMyTurn: _table.isMyTurn && !hand.isWhole,
      showing: film == null ? null : (film: film, time: _time),
      rows: _rows,
      labelOf: (point) => words.pointOf(
        board,
        point,
        light >> point & 1 == 1
            ? KatSide.light
            : dark >> point & 1 == 1
            ? KatSide.dark
            : null,
      ),
      onTap: _table.canPlay && !hand.isWhole ? _onTap : null,
    );
  }

  KatStory _story(AppLocalizations words, KatState state, KatHand hand) {
    const nothing = (text: null, tone: StatusTone.plain);
    if (_told case (:final event, :final move) when _hasLanded) {
      if (move.end case final end?) {
        return (
          text: '${_winner(words, state, move)} · ${_end(words, state, move)}',
          tone: end == KatEnd.agree ? StatusTone.plain : StatusTone.good,
        );
      }
      return words.storyOf(move, name: _nameOf(event.seat)) ?? nothing;
    }
    final view = _table.view;
    if (view.isPlaying && !view.hasStarted) {
      return (text: words.waitingForBoards, tone: StatusTone.plain);
    }
    if (hand.nudge case final nudge?) {
      return (text: words.nudgeOf(nudge), tone: StatusTone.warning);
    }
    if (hand.isTaking && _hasLanded) {
      return (
        text: hand.move!.takes.isEmpty ? words.katClosed : words.katClosedTwo,
        tone: StatusTone.good,
      );
    }
    if (hand.isWhole) {
      final hasNone =
          hand.move!.takes.isEmpty &&
          state.book.prizeFor(hand.millsOn(state)) > 0;
      return hasNone
          ? (text: words.katNoneToTake, tone: StatusTone.warning)
          : nothing;
    }
    if (!_table.isMyTurn || hand.move != null) return _late(words) ?? nothing;
    final KatState(:position, :book) = state;
    if (position.made == 0) {
      return (
        text: book.isSmallest ? words.katFirstSmall : words.katFirst,
        tone: StatusTone.mine,
      );
    }
    if (book.canFly(position, position.side) && hand.chosen == null) {
      return (text: words.katCanFly, tone: StatusTone.mine);
    }
    return _late(words) ?? nothing;
  }

  /// The clock made the last move: it says so until the next one.
  KatStory? _late(AppLocalizations words) {
    final last = _table.view.last;
    if (last == null || !KatEvent.isIn(last.data)) return null;
    final move = KatEvent.fromMap(last.data);
    return move.turn?.isAuto ?? false
        ? words.storyOf(move, name: _nameOf(last.seat))
        : null;
  }

  String _winner(AppLocalizations words, KatState state, KatEvent move) =>
      words.wonBy(
        move,
        winner: _nameOf(switch (move.winner) {
          null => null,
          final winner => state.seatOf(winner),
        }),
      );

  String _end(AppLocalizations words, KatState state, KatEvent move) =>
      words.endOf(
        move.end!,
        loser: _nameOf(switch (move.winner) {
          null => null,
          final winner => state.seatOf(winner.other),
        }),
      );

  PopText? _pop(AppLocalizations words, KatState state, KatHand hand) {
    if (!_hasLanded) return null;
    if (_told case (:final event, :final move)) {
      if (move.end != null) {
        return PopText(
          _winner(words, state, move),
          PopKind.big,
          detail: _end(words, state, move),
        );
      }
      final takes = move.turn?.move.takes.length ?? 0;
      final name = _nameOf(event.seat);
      if (takes == 0 || name == null) return null;
      return PopText(
        words.katPop,
        PopKind.big,
        detail: words.katTook(takes, name),
      );
    }
    return hand.isTaking && hand.move!.takes.isEmpty
        ? PopText(words.katPop, PopKind.big, detail: words.katTakeTitle)
        : null;
  }

  Widget _call(AppLocalizations words, KatState state) {
    final onTurn = _table.onTurn;
    if (onTurn == null) return const SizedBox.shrink();
    final KatState(:position) = state;
    final side = words.side(position.side);
    final isFirst = position.made == 0;
    final (title, detail) = isFirst
        ? (
            words.katPop,
            words.katFirstWith(
              _table.isYou ? words.youGoFirst : words.goesFirst(onTurn.name),
              side,
            ),
          )
        : (
            _table.isYou ? words.yourTurn : words.turnOf(onTurn.name),
            position.handOf(position.side) > 0
                ? words.katTurnPlace(side)
                : words.katTurnMove(side),
          );
    return TurnCall(
      turn: state.turn,
      isMine: _table.isMyTurn,
      isFirst: isFirst,
      title: title,
      detail: detail,
    );
  }
}
