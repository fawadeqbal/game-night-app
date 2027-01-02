import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/play/archery/archery_aim.dart';
import 'package:game_night/features/play/archery/archery_call.dart';
import 'package:game_night/features/play/archery/archery_game.dart';
import 'package:game_night/features/play/archery/archery_hand.dart';
import 'package:game_night/features/play/archery/archery_show.dart';
import 'package:game_night/features/play/archery/archery_stage.dart';
import 'package:game_night/features/play/archery/archery_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// What happens on the range, and the finger that draws the bow.
///
/// A finger that pulls down draws the string. From then on it moves the aim,
/// and the arrow goes when it lifts. Your own arrow flies at once. When the
/// referee tells it back, it isn't shown a second time.
class ArcheryBoardArea extends ConsumerStatefulWidget {
  const ArcheryBoardArea(this.table, {super.key});

  final PlayTable table;

  @override
  ConsumerState<ArcheryBoardArea> createState() => _ArcheryBoardAreaState();
}

class _ArcheryBoardAreaState extends ConsumerState<ArcheryBoardArea>
    with SingleTickerProviderStateMixin {
  /// What an arrow came to stays under the range this far into the next turn.
  static const _linger = Duration(milliseconds: 1800);

  /// The points come up in the middle of this much, from the top.
  static const _popTall = 250.0;

  /// Nothing moves fast while nobody draws, so it is drawn less often.
  static const _calm = .033;

  late final Ticker _ticker = createTicker(_onTick);
  late final ArcheryStage _stage = ref.read(archeryStageProvider);
  final _ring = GlobalKey();
  double _now = 0;
  double _drawnAt = -1;

  /// The arrow in the air or just in the target, and since when.
  ArcheryShow? _show;
  double _showFrom = 0;
  int? _toldId;
  int _shows = 0;
  bool _hasLanded = false;
  (String, StatusTone)? _news;
  Timer? _newsTimer;

  // How another player lines up, as it comes in, and as it is drawn.
  ArcheryAim? _theirs;
  double? _theirPullFrom;

  PlayTable get _table => widget.table;
  ArcheryState get _state => ArcheryGame.stateOf(_table);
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
    final view = _table.view;
    if (view.isShowing) {
      if (view.last!.id != _toldId) _tell();
      return;
    }
    if (!_table.canPlay) _hand.letDown();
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
    _theirs = null;
    _theirPullFrom = null;
    _news = null;
    if (show.lead == 0) ref.read(cueProvider)(Cue.bow);
  }

  void _shoot() {
    final shot = _hand.release(_table, _state, _now);
    if (shot != null && shot.isPossible && _canPlay) _letFly(shot);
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
    final isBusy = show != null || _hand.isDrawing || _theirs != null;
    if (!isBusy && _now - _drawnAt < _calm) return;
    _drawnAt = _now;
    _findMiddle();
    if (show != null) return _film(show, before);
    final state = _state;
    final stand = ArcheryShow.standOf(state);
    if (_hand.isDrawing) {
      if (_hand.advance(_table, state, _now)) {
        ref.read(cueProvider)(Cue.fullDraw);
      }
      if (_hand.hasToGo(_now)) return _shoot();
    }
    _stage.scene.value = _aimed(stand, state);
  }

  /// The archer's own view, or that of whoever lines up now.
  ArcheryScene _aimed(ArcheryStand stand, ArcheryState state) {
    if (_canPlay) {
      final aim = _hand.on(_table, state);
      final held = _hand.heldAt(_now);
      return _sightOf(stand, state, aim, held);
    }
    final told = ArcheryAim.read(_table.aim.value, seat: state.turn);
    if (told == null || _table.isMyTurn) {
      _theirs = null;
      _theirPullFrom = null;
      return _sightOf(
        stand,
        state,
        ArcheryAim.restOf(state.air, state.target),
        0,
      );
    }
    _theirs = ArcheryAim.lerp(_theirs ?? told, told, .22);
    _theirPullFrom = told.pull == 0 ? null : _theirPullFrom ?? _now;
    final since = _theirPullFrom == null ? 0.0 : _now - _theirPullFrom!;
    return _sightOf(stand, state, _theirs!, (since * 1000).round());
  }

  ArcheryScene _sightOf(
    ArcheryStand stand,
    ArcheryState state,
    ArcheryAim aim,
    int held,
  ) {
    final (swayX, swayY) = aim.pull == 0
        ? (0, 0)
        : ArcherySway(state.air.seed).at(held);
    return stand.aiming(
      x: aim.x + swayX,
      y: aim.y + swayY,
      pull: aim.pull,
      time: _now,
      tired:
          ((held - ArcherySway.steady) /
                  (ArcherySway.longest - ArcherySway.steady))
              .clamp(0, 1),
    );
  }

  void _film(ArcheryShow show, double before) {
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
    _stage.scene.value = show.at(at, _stage.size, time: _now);
  }

  /// Tells the range where on the screen the ring is.
  void _findMiddle() {
    final box = _ring.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize || _stage.size.isEmpty) return;
    final at = box.localToGlobal(box.size.center(Offset.zero)).dy;
    _stage.middle.value = (at / _stage.size.height).clamp(.2, .7);
  }

  void _touch(PointerEvent event, {required bool isStart}) {
    if (!_canPlay) return;
    final state = _state;
    if (isStart) {
      _hand.take(_table, state, event.pointer, event.localPosition, _now);
    } else {
      final view = ArcheryShow.standOf(state).closeView;
      // A millionth of the distance for every pixel, and a little calmer than
      // the finger.
      final much = 2 * math.tan(view / 2) / _stage.size.height * 1000000 * .62;
      _hand.move(_table, state, event.pointer, event.localPosition, much);
    }
  }

  void _lift(PointerEvent event) {
    if (!_hand.holds(event.pointer)) return;
    event is PointerUpEvent && _canPlay ? _shoot() : _hand.letDown();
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
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (event) => _touch(event, isStart: true),
              onPointerMove: (event) => _touch(event, isStart: false),
              onPointerUp: _lift,
              onPointerCancel: _lift,
              child: ExcludeSemantics(
                child: Stack(
                  children: [
                    Align(
                      alignment: const Alignment(0, -.16),
                      child: SizedBox.square(key: _ring, dimension: 1),
                    ),
                    Align(
                      alignment: Alignment.topCenter,
                      child: WindPill(
                        across: wind.across / 10,
                        speed: wind.across == 0
                            ? words.arcNoWind
                            : words.arcSpeed(ArcheryWords.speedOf(wind)),
                        distance: words.arcMetres('$distance'),
                      ),
                    ),
                    // Over the face, so that the arrow can be seen in it.
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: _popTall,
                      child: BoardPop(
                        id: (_shows, _hasLanded),
                        pop: show != null && _hasLanded
                            ? words.popOf(show.event.arrow)
                            : null,
                      ),
                    ),
                    Positioned.fill(child: ArcheryCall(_table, state)),
                  ],
                ),
              ),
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
    final (text, tone) = _news ?? (null, StatusTone.plain);
    return StatusPill(text, tone: tone);
  }
}
