import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/features/play/board_size.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/snakes/snakes_game.dart';
import 'package:game_night/features/play/snakes/snakes_layout.dart';
import 'package:game_night/features/play/snakes/snakes_words.dart';
import 'package:game_night/features/play/turn_call.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// The board with a line under it that says what happens.
class SnakesBoardArea extends ConsumerStatefulWidget {
  const SnakesBoardArea(this.table, {super.key});

  final PlayTable table;

  @override
  ConsumerState<SnakesBoardArea> createState() => _SnakesBoardAreaState();
}

/// A move while it crosses the board.
typedef _Crossing = ({RoomEvent event, SnakesRoll roll, SnakesWalk walk});

class _SnakesBoardAreaState extends ConsumerState<SnakesBoardArea>
    with SingleTickerProviderStateMixin {
  late final _time = AnimationController(vsync: this)..addListener(_onTime);
  _Crossing? _crossing;
  SnakesStage _stage = SnakesStage.done;

  PlayTable get _table => widget.table;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_crossing == null && _table.view.isShowing) _cross();
  }

  @override
  void didUpdateWidget(SnakesBoardArea old) {
    super.didUpdateWidget(old);
    final view = _table.view;
    if (!view.isShowing) {
      _crossing = null;
    } else if (view.last!.id != _crossing?.event.id) {
      _cross();
    }
  }

  void _cross() {
    final event = _table.view.last!;
    final roll = SnakesRoll.fromMap(event.data);
    final walk = SnakesWalk(roll, SnakesGame.stateOf(_table).rules.level);
    _crossing = (event: event, roll: roll, walk: walk);
    _stage = SnakesStage.rolling;
    if (Motion.of(context).isReduced) {
      _stage = SnakesStage.done;
      _time.value = 1;
      return;
    }
    _time.duration = Motion.of(context).paced(walk.total);
    unawaited(_time.forward(from: 0));
  }

  void _onTime() {
    final crossing = _crossing;
    if (crossing == null) return;
    final stage = crossing.walk.stageAt(crossing.walk.total * _time.value);
    if (stage == _stage) return;
    setState(() => _stage = stage);
    _feel(crossing.roll, stage);
  }

  void _feel(SnakesRoll roll, SnakesStage stage) {
    final give = ref.read(cueProvider);
    switch ((stage, roll.move.via)) {
      case (SnakesStage.carried, SnakesVia.ladder):
        give(Cue.great);
      case (SnakesStage.carried, SnakesVia.snake):
        give(Cue.loss);
      case (SnakesStage.done, _) when roll.place != null || roll.rollsAgain:
        give(Cue.great);
      case (SnakesStage.done, _) when roll.move.via == null:
        give(Cue.otherPoints);
      default:
    }
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  /// Null when it is your own move.
  String? _nameOf(RoomEvent event) =>
      !_table.isShared && event.userId == _table.userId
      ? null
      : event.data['name'] as String? ?? _table.onTurn?.name ?? '';

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final state = SnakesGame.stateOf(_table);
    final crossing = _crossing;
    final (:text, :tone) = _story(words, state);
    final layout = SnakesLayout.of(context);
    return Column(
      children: [
        const Spacer(),
        SizedBox.square(
          dimension: layout.board,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: _board(words, state)),
              Positioned.fill(
                child: BoardPop(
                  id: (crossing?.event.id, _stage),
                  pop: crossing == null
                      ? null
                      : words.popOf(
                          crossing.roll,
                          _stage,
                          name: _nameOf(crossing.event),
                        ),
                ),
              ),
              Positioned.fill(child: _call(words, state)),
            ],
          ),
        ),
        const SizedBox(height: BoardSize.gap),
        StatusPill(text, tone: tone),
        // The die stands out of the bar into this, and it rolls as well.
        Expanded(
          child: GestureDetector(
            excludeFromSemantics: true,
            behavior: HitTestBehavior.opaque,
            onTap: _table.canPlay ? _table.onPlay : null,
            child: const SizedBox.expand(),
          ),
        ),
      ],
    );
  }

  Widget _board(AppLocalizations words, SnakesState state) {
    final players = _table.view.snapshot.players;
    final crossing = _crossing;
    return Semantics(
      label: [
        for (final player in players)
          '${_table.isMe(player) ? words.you : player.name}: '
              '${words.squareOf(state.at(player.seat)?.square ?? 0)}',
      ].join(', '),
      image: true,
      excludeSemantics: true,
      child: SnakesBoardView(
        level: state.rules.level,
        start: words.snkStart.toUpperCase(),
        isMyTurn: _table.isMyTurn,
        walk: crossing == null
            ? null
            : (seat: crossing.event.seat!, walk: crossing.walk, time: _time),
        pawns: [
          for (final player in players)
            SnakesPawn(
              seat: player.seat,
              square: state.at(player.seat)?.square ?? 0,
              color: PlayerAvatar.seatColor(player.seat),
              isMine: _table.isMe(player),
              isOnTurn: player.seat == state.turn,
              tag: _table.isMe(player)
                  ? words.you.toUpperCase()
                  : _table.isShared
                  ? player.name
                  : null,
            ),
        ],
      ),
    );
  }

  SnakesStory _story(AppLocalizations words, SnakesState state) {
    if (_crossing case final crossing?) {
      return words.story(crossing.roll, _stage, name: _nameOf(crossing.event));
    }
    final onTurn = _table.onTurn;
    if (_table.view.isPlaying && !_table.view.hasStarted) {
      return (text: words.waitingForBoards, tone: StatusTone.plain);
    }
    if (onTurn == null) return (text: null, tone: StatusTone.plain);
    if (_table.view.isThrowing || !_table.isMyTurn) {
      return (
        text: _table.isYou ? words.snkRollingNow : words.isRolling(onTurn.name),
        tone: _table.isYou ? StatusTone.mine : StatusTone.plain,
      );
    }
    return (
      text: state.sixes > 0
          ? (_table.isYou
                ? words.snkSixAgain
                : words.snkSixAgainOf(onTurn.name))
          : (_table.isYou ? words.snkTapDie : words.turnOf(onTurn.name)),
      tone: StatusTone.mine,
    );
  }

  Widget _call(AppLocalizations words, SnakesState state) {
    final onTurn = _table.onTurn;
    if (onTurn == null) return const SizedBox.shrink();
    final isFirst = state.seats.every((seat) => seat.moves.isEmpty);
    final (title, detail) = isFirst
        ? (
            words.snkRace,
            _table.isYou ? words.youGoFirst : words.goesFirst(onTurn.name),
          )
        : (
            _table.isYou ? words.yourTurn : words.turnOf(onTurn.name),
            words.squareOf(state.at(onTurn.seat)?.square ?? 0),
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
