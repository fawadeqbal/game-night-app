import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/play/archery/archery_aim.dart';
import 'package:game_night/features/play/archery/archery_controls.dart';
import 'package:game_night/features/play/archery/archery_eye.dart';
import 'package:game_night/features/play/archery/archery_hand.dart';
import 'package:game_night/features/play/archery/archery_show.dart';
import 'package:game_night/features/play/archery/archery_stage.dart';
import 'package:game_night/features/play/archery/archery_told.dart';
import 'package:game_night/features/play/archery/archery_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// What happens on the range, and the fingers that aim and shoot.
///
/// Your own arrow flies at once. When the referee tells it back, it isn't
/// shown a second time.
class ArcheryBoardArea extends ConsumerStatefulWidget {
  const ArcheryBoardArea(this.table, {super.key});

  final PlayTable table;

  @override
  ConsumerState<ArcheryBoardArea> createState() => _ArcheryBoardAreaState();
}

/// Something the player tried that came to nothing.
enum _Nudge { pullMore, tired }

class _ArcheryBoardAreaState extends ConsumerState<ArcheryBoardArea>
    with SingleTickerProviderStateMixin {
  /// What an arrow came to stays under the range this far into the next turn.
  static const _linger = Duration(milliseconds: 1800);

  /// Nothing moves fast while nobody aims, so it is drawn less often.
  static const _calm = .033;

  /// The sight goes this much slower than a finger on the range, and a wheel
  /// much slower still.
  static const _drag = .6;
  static const _roll = .22;

  late final Ticker _ticker = createTicker(_onTick);
  late final ArcheryStage _stage = ref.read(archeryStageProvider);
  final _ring = GlobalKey();
  double _now = 0;
  double _drawnAt = -1;
  double _rolledAt = -1;
  bool _isPlaced = false;

  _Nudge? _nudge;

  /// The arrow in the air or just in the target, and since when.
  ArcheryShow? _show;
  double _showFrom = 0;
  int? _toldId;
  int _shows = 0;
  bool _hasLanded = false;
  (String, StatusTone)? _news;
  Timer? _newsTimer;

  final _eye = ArcheryEye();

  PlayTable get _table => widget.table;
  ArcheryState get _state => _eye.stateOf(_table);
  ArcheryHand get _hand => ref.read(archeryHandProvider.notifier);
  bool get _canPlay => _table.canPlay && _show == null;

  @override
  void initState() {
    super.initState();
    unawaited(_stage.open(isFar: _state.rules.isFar));
    unawaited(_ticker.start());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_toldId == null && _table.view.isShowing) _tell();
  }

  @override
  void didUpdateWidget(ArcheryBoardArea old) {
    super.didUpdateWidget(old);
    _isPlaced = false;
    final view = _table.view;
    if (view.isShowing) {
      if (view.last!.id != _toldId) _tell();
      return;
    }
    if (!_table.canPlay) {
      _hand.letDown();
      _nudge = null;
    }
    final show = _show;
    if (show == null) return;
    // The referee said no, or the turn came some other way.
    final isRefused = _toldId == null && !view.isLocked;
    if (_toldId == null && !isRefused) return;
    if (!isRefused) _tellNews(show);
    _toldId = null;
    _show = null;
  }

  void _tellNews(ArcheryShow show) {
    final arrow = show.event.arrow;
    _newsTimer?.cancel();
    _news = (
      AppLocalizations.of(context).landed(arrow, name: show.name),
      ArcheryWords.toneOf(arrow),
    );
    _newsTimer = Timer(_linger, () => setState(() => _news = null));
  }

  /// An arrow of the referee, which may be the one this player just shot.
  void _tell() {
    final move = _table.view.last!;
    final isMine =
        _show != null &&
        _toldId == null &&
        '${ArcheryEvent.writeShot(_show!.event.shot!)}' ==
            '${switch (ArcheryEvent.shotIn(move.data)) {
              final shot? => ArcheryEvent.writeShot(shot),
              _ => null,
            }}';
    _toldId = move.id;
    if (isMine || !ArcheryEvent.isIn(move.data)) return;
    final player = _table.view.snapshot.players
        .where((player) => player.seat == move.seat)
        .firstOrNull;
    _begin(
      ArcheryShow(
        event: ArcheryEvent.fromMap(move.data),
        seat: move.seat ?? 0,
        before: _state,
        name: player == null || _table.isMe(player) ? null : player.name,
        hasLead: _table.isReplay || LocalTable.isBot(move.userId ?? ''),
      ),
    );
  }

  void _begin(ArcheryShow show) {
    _show = show;
    _showFrom = _now;
    _shows++;
    _hasLanded = false;
    _eye.forgetTheirs();
    _news = null;
    _nudge = null;
    if (show.lead == 0) ref.read(cueProvider)(Cue.bow);
  }

  void _shoot() {
    final shot = _hand.release(_table, _state, _now);
    if (shot.isPossible && _canPlay) _letFly(shot);
  }

  void _pull(double knob) {
    if (!_canPlay) return;
    _hand.pull(_table, _state, knob, _now);
    if (_nudge != null) setState(() => _nudge = null);
  }

  void _letGo() {
    if (!_canPlay) return _hand.letDown();
    if (_hand.letGo() == ArcheryRelease.tooSoon) {
      setState(() => _nudge = _Nudge.pullMore);
    }
  }

  /// For a screen reader, which can't pull: an arrow as good as the middle
  /// computer player's.
  void _shootForMe() {
    if (!_canPlay) return;
    _hand.letDown();
    _letFly(ArcheryBrain(math.Random(), BotLevel.medium).choose(_state));
  }

  void _letFly(ArcheryShot shot) {
    final state = _state;
    setState(
      () => _begin(
        ArcheryShow(
          event: ArcheryEngine.eventOf(state, shot),
          seat: state.turn!,
          before: state,
          name: _table.isShared ? _table.onTurn!.name : null,
          hasLead: false,
        ),
      ),
    );
    _table.onPlay(
      ArcheryMove(shot, next: ArcheryEngine.nextAir(state, math.Random())),
    );
  }

  void _onTick(Duration elapsed) {
    final before = _now;
    _now = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    final show = _show;
    final state = _state;
    final near = _eye.nearFor(
      archeryTurnOf(_table, state),
      _now,
      isOver: show == null,
    );
    final isBusy =
        show != null ||
        near < 1 ||
        _hand.isDrawing ||
        _hand.isAiming ||
        _now - _rolledAt < .2 ||
        _eye.isFollowing;
    if (!isBusy && _now - _drawnAt < _calm) return;
    _drawnAt = _now;
    if (!_isPlaced) _findMiddle();
    if (show != null) return _film(show, before, near);
    if (_canPlay) {
      if (_hand.advance(_table, state, _now)) {
        ref.read(cueProvider)(Cue.fullDraw);
      }
      if (_hand.goesNow) return _shoot();
      if (_hand.isSpent(_now)) {
        _hand.letDown();
        setState(() => _nudge = _Nudge.tired);
      }
    }
    final scene = _eye.look(_table, _hand, _now, near, isMine: _canPlay);
    _stage.pull.value = scene.bow!.pull;
    _stage.scene.value = scene;
  }

  void _film(ArcheryShow show, double before, double near) {
    final at = _now - _showFrom;
    final was = before - _showFrom;
    final cue = ref.read(cueProvider);
    if (show.lead > 0 && was < show.lead && at >= show.lead) cue(Cue.bow);
    if (show.hitsAt case final hits? when was < hits && at >= hits) {
      cue(show.event.arrow.x == null ? Cue.pocket : Cue.arrowIn);
    }
    if (!_hasLanded && at >= show.landsAt) {
      final points = show.event.arrow.points;
      setState(() => _hasLanded = true);
      if (points == 10) cue(Cue.great);
    }
    final scene = show.at(at, _stage.size, time: _now, near: near);
    _stage.pull.value = at < show.lead ? scene.bow!.pull : 0;
    _stage.scene.value = scene;
  }

  /// Tells the range where on the screen the ring is.
  void _findMiddle() {
    final box = _ring.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize || _stage.size.isEmpty) return;
    final at = box.localToGlobal(box.size.center(Offset.zero)).dy;
    _stage.middle.value = (at / _stage.size.height).clamp(.2, .7);
    _isPlaced = true;
  }

  double get _pixel => _eye.pixelOn(_stage.size, _state);

  void _dragged(PointerEvent event, {required bool isStart}) {
    if (!_canPlay) return;
    isStart
        ? _hand.take(event.pointer, event.position)
        : _hand.move(
            _table,
            _state,
            event.pointer,
            event.position,
            _pixel * _drag,
          );
  }

  void _rolled(Offset by) {
    if (!_canPlay) return;
    _rolledAt = _now;
    _hand.nudge(_table, _state, by * (_pixel * _roll));
  }

  @override
  void dispose() {
    _newsTimer?.cancel();
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final state = _state;
    final show = _show;
    final wind = show?.event.air.wind ?? state.air.wind;
    final distance = show?.event.arrow.distance ?? state.target.distance;
    return Column(
      children: [
        Expanded(
          child: Semantics(
            image: true,
            label: [
              words.arcTargetAt('$distance'),
              words.windOf(wind),
            ].join('. '),
            onTapHint: words.arcShoot,
            onTap: _canPlay ? _shootForMe : null,
            explicitChildNodes: true,
            child: Stack(
              children: [
                Align(
                  alignment: const Alignment(0, -.1),
                  child: SizedBox.square(key: _ring, dimension: 1),
                ),
                Positioned.fill(
                  child: AnimatedSwitcher(
                    duration: Motion.of(context).fade,
                    child: !_canPlay
                        ? const SizedBox.shrink()
                        : ArcheryControls(
                            pull: _stage.pull,
                            onDrag: _dragged,
                            onDragEnd: (event) => _hand.lift(event.pointer),
                            onRoll: _rolled,
                            onPull: _pull,
                            onLetGo: _letGo,
                            onLost: _hand.letDown,
                            isNew: !_hand.hasPulled,
                          ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: ArcheryTold(
                        table: _table,
                        state: state,
                        show: show,
                        number: _shows,
                        hasLanded: _hasLanded,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Space.x8),
        _line(words, show),
      ],
    );
  }

  Widget _line(AppLocalizations words, ArcheryShow? show) {
    if (show != null) {
      final arrow = show.event.arrow;
      return StatusPill(
        _hasLanded ? words.landed(arrow, name: show.name) : null,
        tone: ArcheryWords.toneOf(arrow),
      );
    }
    final view = _table.view;
    if (view.isPlaying && !view.hasStarted) {
      return StatusPill(words.waitingForBoards);
    }
    if (_nudge case final nudge? when _table.canPlay) {
      return StatusPill(switch (nudge) {
        _Nudge.pullMore => words.arcPullMore,
        _Nudge.tired => words.arcTired,
      }, tone: StatusTone.warning);
    }
    final (text, tone) =
        _news ??
        (_canPlay
            ? (words.taskFor(_state), StatusTone.mine)
            : (null, StatusTone.plain));
    return StatusPill(text, tone: tone);
  }
}
