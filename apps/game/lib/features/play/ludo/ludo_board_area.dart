import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/features/play/board_size.dart';
import 'package:game_night/features/play/ludo/ludo_corners.dart';
import 'package:game_night/features/play/ludo/ludo_game.dart';
import 'package:game_night/features/play/ludo/ludo_layout.dart';
import 'package:game_night/features/play/ludo/ludo_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/turn_call.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// The board with the players at its corners, and a line under it that says
/// what happens.
class LudoBoardArea extends ConsumerStatefulWidget {
  const LudoBoardArea(this.table, {super.key});

  final PlayTable table;

  @override
  ConsumerState<LudoBoardArea> createState() => _LudoBoardAreaState();
}

/// A move while it crosses the board.
typedef _Crossing = ({RoomEvent event, LudoEvent move, LudoFilm film});

class _LudoBoardAreaState extends ConsumerState<LudoBoardArea>
    with SingleTickerProviderStateMixin {
  /// To see what was rolled, before the only piece that can go does.
  static const _look = Duration(milliseconds: 350);

  /// Before the same piece is sent again, when it didn't get there.
  static const _again = Duration(seconds: 3);
  static const _hopVolume = .35;

  late final _time = AnimationController(vsync: this)..addListener(_onTime);
  _Crossing? _crossing;
  LudoStage _stage = LudoStage.done;
  int _hops = 0;

  /// The last one, with the move it was for. It fades while the game goes on.
  ({int id, PopText pop})? _pop;
  Timer? _going;

  /// The roll after which a piece went by itself.
  int? _wentAfter;

  PlayTable get _table => widget.table;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_crossing == null && _table.view.isShowing) _cross();
    _goAlone();
  }

  @override
  void didUpdateWidget(LudoBoardArea old) {
    super.didUpdateWidget(old);
    final view = _table.view;
    if (!view.isShowing) {
      _crossing = null;
    } else if (view.last!.id != _crossing?.event.id) {
      _cross();
    }
    _goAlone();
  }

  void _cross() {
    final event = _table.view.last!;
    final move = LudoEvent.fromMap(event.data);
    final film = LudoFilm(move);
    _crossing = (event: event, move: move, film: film);
    _hops = 0;
    if (Motion.of(context).isReduced) {
      _stage = LudoStage.done;
      _time.value = 1;
      _popUp();
      return;
    }
    _stage = film.stageAt(Duration.zero);
    _time.duration = Motion.of(context).paced(film.total);
    unawaited(_time.forward(from: 0));
  }

  /// There is nothing to choose when only one piece can go, or when all that
  /// can stand on the same square.
  int? get _onlyChoice {
    if (!_table.canPlay) return null;
    final state = LudoGame.stateOf(_table);
    final choices = state.choices;
    final steps = {for (final piece in choices) state.mover!.pieces[piece]};
    return steps.length == 1 ? choices.first : null;
  }

  void _goAlone() {
    if (_onlyChoice == null) {
      _going?.cancel();
      _going = null;
      return;
    }
    final roll = _table.view.last?.id;
    _going ??= Timer(roll != null && roll == _wentAfter ? _again : _look, () {
      _going = null;
      if (_onlyChoice case final piece? when mounted) {
        _wentAfter = _table.view.last?.id;
        _table.onPlay(LudoPick(piece));
      }
    });
  }

  void _onTime() {
    final crossing = _crossing;
    if (crossing == null) return;
    final time = crossing.film.total * _time.value;
    final hops = crossing.film.hopsAt(time);
    if (hops != _hops) {
      _hops = hops;
      ref.read(cueProvider)(Cue.place, volume: _hopVolume);
    }
    final stage = crossing.film.stageAt(time);
    if (stage == _stage) return;
    setState(() {
      _stage = stage;
      _popUp();
    });
    _feel(crossing, stage);
  }

  void _popUp() {
    final crossing = _crossing!;
    final id = crossing.event.id;
    if (_pop?.id == id) return;
    final pop = AppLocalizations.of(context)
        .ludoPop(crossing.move, _stage, _castOf(crossing));
    if (pop != null) _pop = (id: id, pop: pop);
  }

  void _feel(_Crossing crossing, LudoStage stage) {
    final give = ref.read(cueProvider);
    switch ((crossing.move, stage)) {
      case (LudoMoved(captures: [_, ...]), LudoStage.sentBack):
        final cast = _castOf(crossing);
        give(
          cast.isMeHit
              ? Cue.loss
              : cast.player == null || _table.isShared
              ? Cue.great
              : Cue.knock,
        );
      case (LudoMoved(to: LudoTrack.home), LudoStage.done):
        give(Cue.great);
      default:
    }
  }

  @override
  void dispose() {
    _going?.cancel();
    _time.dispose();
    super.dispose();
  }

  LudoCast _castOf(_Crossing crossing) {
    final (:event, :move, film: _) = crossing;
    final state = LudoGame.stateOf(_table);
    final players = _table.view.snapshot.players;
    final me = players.where(_table.isMe).firstOrNull;
    final mine = state.at(me?.seat);
    final mover = state.at(event.seat);
    final hit = {
      if (move case LudoMoved(:final captures))
        for (final one in captures) one.seat,
    };
    final winners = [
      for (final player in players)
        if (state.at(player.seat) case final seat?
            when mover != null && state.areTogether(seat, mover))
          firstNameOf(player.name),
    ];
    return (
      player: me != null && event.userId == me.userId
          ? null
          : event.data['name'] as String? ?? '',
      winner: mine != null && mover != null && state.areTogether(mine, mover)
          ? null
          : winners.join(' & '),
      hit: [
        for (final player in players)
          if (hit.contains(player.seat)) player.name,
      ],
      isMeHit: hit.contains(me?.seat),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final state = LudoGame.stateOf(_table);
    final layout = LudoLayout.of(context, hasTeams: state.rules.teams);
    final (:text, :tone) = _story(words, state);
    Widget corners({required bool isTop}) => LudoCorners(_table, isTop: isTop);
    return Column(
      children: [
        const Spacer(),
        if (layout.hasCorners) ...[
          corners(isTop: true),
          const SizedBox(height: LudoLayout.cornerGap),
        ],
        SizedBox.fromSize(
          size: layout.board,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: _board(words, state)),
              Positioned.fill(
                child: IgnorePointer(
                  child: BoardPop(id: _pop?.id, pop: _pop?.pop),
                ),
              ),
              Positioned.fill(child: IgnorePointer(child: _call(words, state))),
            ],
          ),
        ),
        if (layout.hasCorners) ...[
          const SizedBox(height: LudoLayout.cornerGap),
          corners(isTop: false),
        ],
        const SizedBox(height: BoardSize.gap),
        StatusPill(text, tone: tone),
        // The die stands out of the bar into this, and it rolls as well.
        Expanded(
          child: GestureDetector(
            excludeFromSemantics: true,
            behavior: HitTestBehavior.opaque,
            onTap: _table.canPlay && state.die == null ? _table.onPlay : null,
            child: const SizedBox.expand(),
          ),
        ),
      ],
    );
  }

  Widget _board(AppLocalizations words, LudoState state) {
    final crossing = _crossing;
    return Semantics(
      container: true,
      label: [
        for (final player in _table.view.snapshot.players)
          if (state.at(player.seat) case final seat?)
            '${_table.isMe(player) ? words.you : player.name}: '
                '${words.homeOf(seat.home, seat.pieces.length)}',
      ].join(', '),
      child: LudoBoardView(
        look: LudoLook.on(GameColors.of(context).board),
        state: state,
        isMyTurn: _table.isMyTurn,
        showing: crossing == null ? null : (film: crossing.film, time: _time),
        labelOf: (piece) =>
            words.ludoPieceAt(piece, state.mover!.pieces[piece]),
        onTap: _table.canPlay && state.die != null
            ? (piece) => _table.onPlay(LudoPick(piece))
            : null,
      ),
    );
  }

  LudoStory _story(AppLocalizations words, LudoState state) {
    if (_crossing case final crossing?) {
      return words.ludoStory(crossing.move, _stage, _castOf(crossing));
    }
    final view = _table.view;
    final onTurn = _table.onTurn;
    if (view.isPlaying && !view.hasStarted) {
      return (text: words.waitingForBoards, tone: StatusTone.plain);
    }
    if (onTurn == null) return (text: null, tone: StatusTone.plain);
    final name = onTurn.name;
    final isYou = _table.isYou;
    if (state.die case final face?) {
      final canChoose = _table.isMyTurn && _onlyChoice == null;
      return (
        text: switch ((canChoose, isYou)) {
          (true, true) => words.ludoTapPiece('$face'),
          (true, false) => words.ludoTapPieceOf('$face', name),
          (false, true) => words.snkRolled('$face'),
          (false, false) => words.snkRolledOf('$face', name),
        },
        tone: _table.isMyTurn ? StatusTone.mine : StatusTone.plain,
      );
    }
    if (view.isThrowing || !_table.isMyTurn) {
      return (
        text: isYou ? words.snkRollingNow : words.isRolling(name),
        tone: isYou ? StatusTone.mine : StatusTone.plain,
      );
    }
    return (text: _askOf(words, state, onTurn), tone: StatusTone.mine);
  }

  /// Asks the player on turn to roll, and says why when there is a reason.
  String _askOf(AppLocalizations words, LudoState state, RoomPlayer onTurn) {
    final last = _table.view.last;
    final isAgain =
        last?.seat == onTurn.seat && LudoEvent.fromMap(last!.data).rollsAgain;
    if (isAgain) {
      return _table.isYou
          ? words.ludoRollAgain
          : words.ludoRollAgainOf(onTurn.name);
    }
    if (!_table.isYou) return words.turnOf(onTurn.name);
    final mover = state.mover;
    if (mover == null || mover.seat == onTurn.seat) return words.snkTapDie;
    final partner = _table.view.snapshot.players.firstWhere(
      (player) => player.seat == mover.seat,
    );
    return words.ludoForPartner(partner.name);
  }

  /// Turns are short, so only your own is called out.
  Widget _call(AppLocalizations words, LudoState state) {
    final onTurn = _table.onTurn;
    if (onTurn == null) return const SizedBox.shrink();
    final isFirst = state.seats.every((seat) => seat.tally.rolls == 0);
    final (title, detail) = isFirst
        ? (
            words.ludoRace,
            _table.isYou ? words.youGoFirst : words.goesFirst(onTurn.name),
          )
        : (
            _table.isYou ? words.yourTurn : words.turnOf(onTurn.name),
            words.homeOf(state.at(onTurn.seat)?.home ?? 0, state.rules.pieces),
          );
    return TurnCall(
      turn: _table.isMyTurn || isFirst ? state.turn : null,
      isMine: _table.isMyTurn,
      isFirst: isFirst,
      title: title,
      detail: detail,
    );
  }
}
