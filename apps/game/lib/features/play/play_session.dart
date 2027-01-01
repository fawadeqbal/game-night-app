import 'dart:async';
import 'dart:collection';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/play/play_follow.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/play_view.dart';
import 'package:game_night/features/room/room_line.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// The game in a room, online. Null until the room has been read.
final playProvider = NotifierProvider.autoDispose
    .family<PlaySession, PlayView?, String>(PlaySession.new);

/// Shows every move once and in order, whoever made it and however it got
/// here, and lets this player move only when the server would.
///
/// The server is the referee. A move shows when it is known, and the room as
/// it is after it only once the move has crossed the board. Until the room has
/// been read again with that move in it, nobody plays: only then is it sure
/// whose turn it is.
final class PlaySession extends Notifier<PlayView?> {
  PlaySession(this.code);

  final String code;

  /// How long another phone's dice may spin without a result.
  static const _longestSpin = Duration(seconds: 5);

  /// The player on turn asks the server to play for them at once. The others
  /// wait a little, in case that phone is gone.
  static const _ownGrace = Duration(milliseconds: 150);
  static const _botGrace = Duration(milliseconds: 80);
  static const _othersGrace = Duration(milliseconds: 1800);
  static const _askAgain = Duration(milliseconds: 2500);

  /// Refusals that only mean this phone was a moment behind.
  static const _behind = {
    'it_is_not_your_turn',
    'wait_for_the_last_roll_to_land',
  };

  /// So that not every phone asks at the same moment.
  final _spread = Duration(milliseconds: Random().nextInt(1200));

  final _seen = <int>{};
  final _coming = Queue<RoomEvent>();
  late RoomSession _room;
  RoomSnapshot? _latest;
  RoomSnapshot? _shown;
  RoomEvent? _last;

  /// The newest move this phone has shown or been told about.
  int? _newest;
  int _rerolls = 0;
  bool _isShowing = false;
  bool _isThrowing = false;
  bool _isAsking = false;
  bool _isBack = false;

  /// The turn, by its deadline, the server was last asked to play.
  DateTime? _askedFor;
  Timer? _showing;
  Timer? _spinning;
  Timer? _late;

  final _aim = ValueNotifier<Map<String, Object?>?>(null);

  /// How another player lines up.
  ValueListenable<Map<String, Object?>?> get aim => _aim;

  /// Tells the other phones how this player does.
  void sendAim(Map<String, Object?> aim) => _room.send(RoomSignal.aim(aim));

  Clock get _clock => ref.read(servicesProvider).clock;
  RoomLine get _line => ref.read(roomLineProvider(code));
  String? get _userId => ref.read(accountProvider)?.id;
  PlayGame? get _game => playGames[_latest?.room.game];

  @override
  PlayView? build() {
    final updates = (_room = ref.watch(
      roomProvider(code).notifier,
    )).updates.listen(_onUpdate);
    ref.onDispose(() {
      unawaited(updates.cancel());
      _aim.dispose();
      for (final timer in [_showing, _spinning, _late]) {
        timer?.cancel();
      }
    });
    final snapshot = ref.read(roomProvider(code)).snapshot;
    if (snapshot == null) return null;
    _latest = snapshot;
    // After the first frame, because it may tell the server something.
    unawaited(Future.microtask(() => ref.mounted ? _settle() : null));
    _begin(snapshot);
    return _view;
  }

  PlayView get _view => PlayView(
    snapshot: _shown!,
    last: _last,
    isShowing: _isShowing,
    isThrowing: _isThrowing,
    isLocked: _isShowing || _isAsking || _isBehind,
    rerolls: _rerolls,
  );

  void _tell() => state = _view;

  /// The room hasn't been read since the newest move.
  bool get _isBehind {
    final Room(:round, :status) = _latest!.room;
    return round == _shown!.room.round &&
        status == RoomStatus.playing &&
        (_latest!.lastMove?.id ?? 0) < (_newest ?? 0);
  }

  void _onUpdate(RoomUpdate update) {
    switch (update) {
      case RoomChanged(:final snapshot):
        final isFirst = _latest == null;
        _latest = snapshot;
        if (isFirst) _begin(snapshot);
        if (!_isShowing) _settle();
      case RoomHappened(:final event) when event.kind == _game?.moveKind:
        _take(event);
      case RoomHappened(:final event)
          when event.kind == 'reroll' && event.userId == _userId:
        _rerolls++;
      case RoomSignalled(signal: RollingSignal(:final seat, :final userId)):
        _onRolling(seat, userId);
      case RoomSignalled(signal: AimSignal(:final aim)) when !_isShowing:
        _aim.value = aim;
      default:
    }
  }

  /// A game that this phone wasn't in a moment ago.
  void _begin(RoomSnapshot snapshot) {
    _shown = snapshot;
    _coming.clear();
    _rerolls = 0;
    _newest = null;
    _last = snapshot.lastMove?.round == snapshot.room.round
        ? snapshot.lastMove
        : null;
    if (_last case final last?) {
      _seen.add(last.id);
      _newest = last.id;
      if (snapshot.room.rules case DoubleSixRules(rerolls: > 0)) {
        unawaited(_countRerolls(snapshot.room));
      }
    }
  }

  /// Opened in the middle of a game: how many are used up is only in what
  /// happened before.
  Future<void> _countRerolls(Room room) async {
    final result = await _line.rooms.events(room.id, after: 0);
    if (!ref.mounted || _shown?.room.round != room.round) return;
    final used = [
      for (final event in result.valueOrNull ?? const <RoomEvent>[])
        if (event.kind == 'reroll' &&
            event.round == room.round &&
            event.userId == _userId)
          event,
    ].length;
    if (used <= _rerolls) return;
    _rerolls = used;
    _tell();
  }

  void _take(RoomEvent move) {
    if (!_seen.add(move.id)) return;
    final shown = _shown;
    if (shown == null || move.round != shown.room.round) return;
    if (shown.room.status != RoomStatus.playing) return;
    _newest = max(_newest ?? 0, move.id);
    _coming.add(move);
    if (!_isShowing) _showNext();
  }

  void _showNext() {
    _spinning?.cancel();
    _late?.cancel();
    final move = _last = _coming.removeFirst();
    _isShowing = true;
    // The computer's, and one whose spin never got here.
    if (_game!.isThrow(_shown!) && !_isThrowing) {
      ref.read(cueProvider)(Cue.otherRoll);
    }
    _isThrowing = false;
    _aim.value = null;
    _tell();
    _showing = Timer(_game!.timeFor(move), () {
      if (_coming.isNotEmpty) {
        _shown = tableAfter(_game!, _shown!, move);
        return _showNext();
      }
      _isShowing = false;
      _settle();
    });
  }

  /// Shows the room as it is now, unless that is from before the last move.
  void _settle() {
    final latest = _latest!;
    if (_isBehind) {
      _tell();
      unawaited(_room.refresh());
      return;
    }
    final before = _shown!;
    if (latest.room.round != before.room.round) _begin(latest);
    _shown = latest;
    if (_isThrowing && !_isAsking && !identical(before, latest)) {
      final isSameTurn = before.room.turnSeat == latest.room.turnSeat;
      if (!isSameTurn) _isThrowing = false;
    }
    _tell();
    _buzzForTurn(before.room, latest);
    _watchClock();
    _sayBack(latest);
  }

  void _buzzForTurn(Room before, RoomSnapshot now) {
    final wasWaiting =
        before.turnSeat != now.room.turnSeat ||
        (before.loadUntil != null && now.room.loadUntil == null);
    if (wasWaiting && _view.isTurnOf(_userId ?? '') && _view.hasStarted) {
      ref.read(cueProvider)(Cue.turn);
    }
  }

  /// Another phone's player tapped Roll. Only a spin to watch, and only from
  /// the player whose turn it is.
  void _onRolling(int seat, String userId) {
    final onTurn = _shown?.turnPlayer;
    if (_isShowing || onTurn == null || userId == _userId) return;
    if (onTurn.seat != seat || onTurn.userId != userId) return;
    if (!_isThrowing) ref.read(cueProvider)(Cue.otherRoll);
    _isThrowing = true;
    _tell();
    _spinning?.cancel();
    _spinning = Timer(_longestSpin, () {
      _isThrowing = false;
      _tell();
    });
  }

  /// Plays a move, if it is this player's turn. A tap at any other time does
  /// nothing at all.
  Future<void> play([Object? move]) => _ask(
    (roomId) => _game!.send(_line.moves, roomId, seen: _newest, move: move),
  );

  /// The same while someone else is on turn, in a game that allows it.
  Future<void> cutIn(Object move) async {
    final me = _shown?.player(_userId ?? '');
    final game = _game;
    if (me == null || game is! CutInGame) return;
    if (!_view.hasStarted || _view.isLocked) return;
    if (!game.mayCutIn(_shown!, me.seat)) return;
    await _ask(
      (roomId) => game.send(_line.moves, roomId, seen: _newest, move: move),
      by: me,
    );
  }

  /// Gives up, or asks for a draw or answers that. Nobody has to be on turn.
  Future<void> settle(Settling what) async {
    final shown = _shown;
    final game = _game;
    if (shown == null || game is! SettledGame) return;
    final result = await game.settle(_line.moves, shown.room.id, what);
    if (!ref.mounted) return;
    if (result.failureOrNull case final failure?) {
      ref.read(toastsProvider.notifier).showFailure(failure);
    }
    await _room.refresh();
  }

  /// Double six: throws the last roll away for a price and rolls again.
  /// Answers with the roll that is gone.
  Future<int?> reroll() async {
    final data = await _ask(
      (roomId) => _line.moves.rerollDoubleSix(roomId, seen: _newest),
    );
    return (data?['rerolled'] as num?)?.toInt();
  }

  Future<Map<String, Object?>?> _ask(
    Future<Result<Map<String, Object?>>> Function(String roomId) send, {
    RoomPlayer? by,
  }) async {
    final userId = _userId;
    final shown = _shown;
    if (userId == null || shown == null) return null;
    if (by == null && !_view.canPlay(userId)) return null;
    final player = by ?? shown.turnPlayer!;
    _late?.cancel();
    _isAsking = true;
    _isThrowing = _game!.isThrow(shown);
    _tell();
    ref.read(cueProvider)(_isThrowing ? Cue.roll : Cue.send);
    if (_isThrowing) {
      _room.send(RoomSignal.rolling(seat: player.seat, userId: userId));
    }
    final result = await send(shown.room.id);
    if (!ref.mounted) return null;
    _isAsking = false;
    switch (result) {
      case Ok(:final value):
        if ((value['id'] as num?)?.toInt() case final id?) {
          _take(
            RoomEvent(
              id: id,
              kind: _game!.moveKind,
              round: shown.room.round,
              at: _clock.now(),
              userId: userId,
              seat: player.seat,
              data: {'name': player.name, ...value},
            ),
          );
        }
      case Err(:final failure):
        final isBehind =
            failure is RuleFailure && _behind.contains(failure.code);
        if (!isBehind) ref.read(toastsProvider.notifier).showFailure(failure);
    }
    if (!_isShowing) {
      _isThrowing = false;
      _tell();
      _watchClock();
    }
    unawaited(_room.refresh());
    return result.valueOrNull;
  }

  /// When the time is up, or a bot has thought long enough, someone has to ask
  /// the server to play. It checks the clock itself and plays once.
  void _watchClock() {
    _late?.cancel();
    final PlayView(:room, :snapshot) = _view;
    final deadline = room.turnDeadline;
    final player = snapshot.turnPlayer;
    if (!_view.hasStarted || deadline == null || player == null) return;
    final isBot = ref.read(botsProvider).value?.isBot(player.userId) ?? false;
    final grace = player.userId == _userId
        ? _ownGrace
        : isBot
        ? _botGrace + _spread ~/ 4
        : _othersGrace + _spread;
    final wait = deadline.add(grace).difference(_clock.now());
    // Asked for this turn already: not again with every reading of the room.
    final least = deadline == _askedFor ? _askAgain : Duration.zero;
    _late = Timer(wait < least ? least : wait, _playForLate);
  }

  Future<void> _playForLate() async {
    if (_isShowing || _isAsking || !_view.hasStarted) return;
    final room = _shown!.room;
    _askedFor = room.turnDeadline;
    final isMine = _view.isTurnOf(_userId ?? '');
    if (isMine) {
      _isAsking = true;
      _isThrowing = _game?.isThrow(_shown!) ?? false;
      _tell();
    }
    await _line.moves.playForLate(room.id);
    if (!ref.mounted) return;
    // The move comes with the room, as another player's would.
    await _room.refresh();
    if (!ref.mounted) return;
    if (isMine) _isAsking = false;
    if (_isShowing) return _tell();
    _isThrowing = false;
    _tell();
    _watchClock();
  }

  /// The computer has been playing for them, and they are looking again.
  void _sayBack(RoomSnapshot snapshot) {
    final isAway = snapshot.player(_userId ?? '')?.isAway ?? false;
    final wasBack = _isBack;
    _isBack = isAway && ref.read(isVisibleProvider);
    if (_isBack && !wasBack) unawaited(_line.rooms.imBack(snapshot.room.id));
  }
}
