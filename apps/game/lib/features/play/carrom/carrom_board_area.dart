import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/features/play/board_size.dart';
import 'package:game_night/features/play/carrom/carrom_aim.dart';
import 'package:game_night/features/play/carrom/carrom_bench.dart';
import 'package:game_night/features/play/carrom/carrom_game.dart';
import 'package:game_night/features/play/carrom/carrom_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/turn_call.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// The carrom board, what happens on it, and a line under it.
///
/// Your own shot runs the moment you let go. When the referee tells it back,
/// it isn't shown a second time.
class CarromBoardArea extends ConsumerStatefulWidget {
  const CarromBoardArea(this.table, {super.key});

  final PlayTable table;

  @override
  ConsumerState<CarromBoardArea> createState() => _CarromBoardAreaState();
}

/// Something the player tried that can't be done.
enum _Nudge { blocked, pullMore }

class _CarromBoardAreaState extends ConsumerState<CarromBoardArea>
    with SingleTickerProviderStateMixin {
  static const double _largest = 720;

  /// What happened stays under the board for this long into the next turn.
  static const _linger = Duration(milliseconds: 1800);

  /// A shot is the game itself, so it runs with reduced motion too.
  late final _time = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  )..addListener(_onTime);

  /// The turn on the board, of this player or as the referee told it.
  CarromFilm? _film;

  /// Whose it is. Null for this player's own.
  String? _name;
  int? _toldId;
  bool _hasLanded = false;
  bool _isWon = false;
  int _films = 0;
  int _heard = 0;
  Duration _lastKnock = -_betweenKnocks;

  static const _betweenKnocks = Duration(milliseconds: 35);

  /// Nobody hears a piece that is barely touched.
  static const _softest = .06;

  /// What the last turn came to, while that is still worth reading.
  CarromStory? _news;
  Timer? _newsTimer;
  _Nudge? _nudge;

  PlayTable get _table => widget.table;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_toldId == null && _table.view.isShowing) _tell();
  }

  @override
  void didUpdateWidget(CarromBoardArea old) {
    super.didUpdateWidget(old);
    final view = _table.view;
    if (view.isShowing) {
      if (view.last!.id != _toldId) _tell();
      return;
    }
    final film = _film;
    if (film == null) return;
    // The referee said no, or the turn came some other way.
    final isRefused = _toldId == null && !view.isLocked;
    if (_toldId == null && !isRefused) return;
    if (!isRefused) {
      _newsTimer?.cancel();
      if (film.event.verdict.winner == null) {
        _news = _storyOf(film);
        _newsTimer = Timer(_linger, () => setState(() => _news = null));
      }
    }
    _toldId = null;
    _film = null;
    _time.stop();
  }

  CarromStory _storyOf(CarromFilm film) =>
      AppLocalizations.of(context).storyOf(film.event, name: _name);

  /// A turn of the referee, which may be the one this player just played.
  void _tell() {
    final move = _table.view.last!;
    final isMine =
        _film != null &&
        _toldId == null &&
        CarromStroke.tryParse(move.data)?.shot == _film!.event.stroke.shot;
    _toldId = move.id;
    if (isMine) return;
    final film = CarromGameScreen.filmOf(
      move,
      CarromGameScreen.stateOf(_table).game,
      isReplay: _table.isReplay,
    );
    final player = _table.view.snapshot.players
        .where((player) => player.seat == move.seat)
        .firstOrNull;
    if (film != null) {
      ref.read(cueProvider)(Cue.otherShot);
      _show(film, player == null || _table.isMe(player) ? null : player.name);
    }
  }

  void _show(CarromFilm film, String? name) {
    _film = film;
    _name = name;
    _films++;
    _heard = 0;
    _lastKnock = -_betweenKnocks;
    _hasLanded = false;
    _isWon = false;
    _nudge = null;
    _news = null;
    _time.duration = Motion.of(context).paced(film.total);
    unawaited(_time.forward(from: 0));
  }

  void _onTime() {
    final film = _film;
    if (film == null) return;
    final now = film.total * _time.value;
    final moments = film.moments;
    while (_heard < moments.length && moments[_heard].$1 <= now) {
      switch (moments[_heard++].$2) {
        case CarromPocketed(id: null):
          ref.read(cueProvider)(Cue.loss);
        case CarromPocketed():
          ref.read(cueProvider)(Cue.pocket);
        case CarromKnock(:final force):
          _knock(now, force);
      }
    }
    if (!_hasLanded && now >= film.landing) setState(() => _hasLanded = true);
    if (!_isWon && film.event.verdict.winner != null && now >= film.winning) {
      setState(() => _isWon = true);
      ref.read(cueProvider)(Cue.win);
    }
  }

  /// A break is dozens of knocks at once: only those that can be told apart.
  void _knock(Duration now, double force) {
    if (force < _softest || now - _lastKnock < _betweenKnocks) return;
    _lastKnock = now;
    ref.read(cueProvider)(Cue.knock, volume: force.clamp(.15, 1));
  }

  void _shoot(CarromPose? pose) {
    final state = CarromGameScreen.stateOf(_table);
    if (pose == null || CarromBoard.isTaken(state.pieces, pose.x, pose.y)) {
      return setState(
        () => _nudge = pose == null ? _Nudge.pullMore : _Nudge.blocked,
      );
    }
    const engine = CarromEngine();
    final stroke = engine.strokeOf(
      state,
      CarromShot.toward(
        from: (pose.x, pose.y),
        dx: pose.dx,
        dy: pose.dy,
        power: pose.power,
      ),
    );
    if (!engine.allows(state, stroke)) return;
    final event = CarromEvent.tryParse(
      engine.play(state, stroke).event,
      state.game,
    )!;
    setState(
      () => _show(
        CarromFilm(event, side: state.game.sideOf(state.turn!)),
        _table.isShared ? _table.onTurn!.name : null,
      ),
    );
    ref.read(cueProvider)(Cue.shot);
    _table.onPlay(stroke);
  }

  @override
  void dispose() {
    _newsTimer?.cancel();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final state = CarromGameScreen.stateOf(_table);
    final size = BoardSize.of(context, largest: _largest);
    final film = _film;
    return Column(
      children: [
        const Spacer(),
        SizedBox(
          height: size,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CarromBench(
                  table: _table,
                  state: state,
                  size: size,
                  showing: film == null ? null : (film: film, time: _time),
                  onShoot: _shoot,
                ),
              ),
              Positioned.fill(
                child: BoardPop(
                  id: (_films, _hasLanded),
                  pop: film != null && _hasLanded
                      ? words.popOf(film.event)
                      : null,
                ),
              ),
              Positioned.fill(child: _call(words, state)),
              if (film != null && _isWon)
                SizedBox.square(dimension: size, child: _won(words, state)),
            ],
          ),
        ),
        const SizedBox(height: BoardSize.gap),
        _line(words, state),
        const Spacer(),
      ],
    );
  }

  Widget _line(AppLocalizations words, CarromState state) => Consumer(
    builder: (context, ref, _) {
      ref.watch(carromAimProvider);
      final isBackHit = _table.canPlay && _film == null && _isFoul(state);
      final (:text, :tone) = _story(words, state, isBackHit: isBackHit);
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: FrameMetrics.of(context).pad),
        child: StatusPill(text, tone: tone),
      );
    },
  );

  /// The line goes straight to a piece at the player's own baseline.
  bool _isFoul(CarromState state) {
    final side = state.game.sideOf(state.turn ?? 0);
    final aim = ref.read(carromAimProvider.notifier).on(_table, state);
    return CarromSight.of(
      aim.poseFrom(side),
      state.pieces,
      side: side,
    ).isBackHit;
  }

  CarromStory _story(
    AppLocalizations words,
    CarromState state, {
    required bool isBackHit,
  }) {
    const nothing = (text: null, tone: StatusTone.plain);
    if (_film case final film?) {
      // The card says who won the board.
      final isTold = _hasLanded && film.event.verdict.winner == null;
      return isTold ? _storyOf(film) : nothing;
    }
    final view = _table.view;
    if (view.isPlaying && !view.hasStarted) {
      return (text: words.waitingForBoards, tone: StatusTone.plain);
    }
    if (isBackHit) return (text: words.crmBackWarn, tone: StatusTone.bad);
    if (_nudge case final nudge? when _table.canPlay) {
      return (
        text: switch (nudge) {
          _Nudge.blocked => words.crmBlockedWarn,
          _Nudge.pullMore => words.crmPullMore,
        },
        tone: StatusTone.warning,
      );
    }
    if (_news case final news?) return news;
    final turn = state.turn;
    return _table.isMyTurn && turn != null
        ? (
            text: words.taskOf(state.game, state.game.teamOf(turn)),
            tone: StatusTone.mine,
          )
        : nothing;
  }

  Widget _won(AppLocalizations words, CarromState state) {
    final event = _film!.event;
    final verdict = event.verdict;
    final side = CarromWords.sideOf(state.game, verdict.winner!, _table);
    final isMine = side.any(_table.isMe);
    final names = side.map((player) => player.name).join(' & ');
    final isTeam = side.length > 1;
    return ClipRRect(
      borderRadius: BorderRadius.circular(Radii.card),
      child: RoundCard(
        round: words.crmBoardNumber('${event.number}'),
        title: switch ((isMine, isTeam)) {
          (true, true) => words.crmWonTeam,
          (true, false) => words.crmWonYou,
          (false, true) => words.crmWonTeams(names),
          (false, false) => words.crmWon(names),
        },
        points: '+${verdict.points}',
        why: words.whyWon(verdict),
        next: verdict.isOver ? null : words.crmNextBoard('${event.number + 1}'),
        isMine: isMine,
      ),
    );
  }

  Widget _call(AppLocalizations words, CarromState state) {
    final onTurn = _table.onTurn;
    if (onTurn == null) return const SizedBox.shrink();
    final game = state.game;
    final color = words.colorOf(game.colorOf(game.teamOf(onTurn.seat)));
    final isBreak = !game.hasBroken && game.breakTries == 0;
    final isFirst = isBreak && game.number == 1;
    final whose = _table.isYou ? words.yourTurn : words.turnOf(onTurn.name);
    return TurnCall(
      turn: (onTurn.seat, game.number),
      isMine: _table.isMyTurn,
      isFirst: isFirst,
      title: isFirst
          ? words.gameCarrom
          : isBreak
          ? words.crmBoardNumber('${game.number}')
          : whose,
      detail: !isBreak
          ? color
          : _table.isYou
          ? words.crmYouBreak(color)
          : words.crmBreaks(color, onTurn.name),
    );
  }
}
