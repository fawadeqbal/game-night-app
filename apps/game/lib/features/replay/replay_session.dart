import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/connection.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/play_view.dart';
import 'package:game_night/features/replay/replay_speed.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// A saved game, and how it went move by move. [replay] is null when that
/// can't be played back.
typedef SavedGame = ({GameRecord record, GameReplay? replay});

/// The saved game to play back. Null when there is none, or it isn't for this
/// player to see.
final savedGameProvider = FutureProvider.autoDispose
    .family<Result<SavedGame?>, String>((ref, id) async {
      final result = await ref.watch(servicesProvider).history.game(id);
      if (ref.mounted) ref.askAgainOnline(result);
      return result.map(
        (record) => record == null
            ? null
            : (
                record: record,
                replay: switch (playGames[record.game]?.engine) {
                  null => null,
                  final engine => GameReplay.of(record, engine),
                },
              ),
      );
    });

/// Where a replay is.
@immutable
final class ReplayView {
  const ReplayView({
    required this.play,
    required this.played,
    required this.total,
    this.isPaused = false,
    this.isOver = false,
    this.notes = const [],
  });

  /// The game as its board shows it now.
  final PlayView play;

  /// Moves shown, the one on the board now too.
  final int played;
  final int total;
  final bool isPaused;
  final bool isOver;

  /// What happened just before this move.
  final List<ReplayNote> notes;
}

/// One showing of a game. A clip waits for its countdown, and never moves the
/// replay it was opened from.
typedef Showing = ({GameReplay replay, bool isClip});

/// Plays a saved game back, from when someone looks until the end.
final replayProvider = NotifierProvider.autoDispose
    .family<ReplaySession, ReplayView, Showing>(ReplaySession.new);

final class ReplaySession extends Notifier<ReplayView> {
  ReplaySession(this.showing);

  final Showing showing;

  /// The empty board, before the first move.
  static const _opening = Duration(milliseconds: 1100);

  Timer? _coming;
  int _played = 0;
  late bool _isPaused = showing.isClip;
  bool _isShowing = false;

  GameReplay get replay => showing.replay;
  ReplaySpeed get _speed => ref.read(replaySpeedProvider);
  bool get _isOver => _played == replay.steps.length && !_isShowing;

  @override
  ReplayView build() {
    ref.onDispose(() => _coming?.cancel());
    if (!_isPaused) _coming = Timer(_opening, _next);
    return _view;
  }

  ReplayView get _view {
    final step = _played == 0 ? null : replay.steps[_played - 1];
    return ReplayView(
      play: PlayView(
        snapshot: _isShowing
            ? step!.before
            : _isOver
            ? replay.end
            : step?.after ?? replay.start,
        last: step?.event,
        isShowing: _isShowing,
        isLocked: true,
      ),
      played: _played,
      total: replay.steps.length,
      isPaused: _isPaused,
      isOver: _isOver,
      notes: _isShowing ? step!.notes : const [],
    );
  }

  void _next() {
    _isShowing = true;
    final step = replay.steps[_played++];
    final game = playGames[step.before.room.game]!;
    final time = game.timeFor(step.event, isReplay: true) * _speed.pace;
    _coming = Timer(time, () {
      _isShowing = false;
      if (!_isOver && !_isPaused) _coming = Timer(_speed.gap, _next);
      state = _view;
    });
    state = _view;
  }

  /// Stops after the move that is on the board, or goes on.
  void toggle() {
    if (_isOver) return;
    _isPaused = !_isPaused;
    if (!_isShowing) {
      _coming?.cancel();
      if (!_isPaused) _coming = Timer(_speed.gap, _next);
    }
    state = _view;
  }

  /// From the first move once more.
  void restart() {
    _coming?.cancel();
    _played = 0;
    _isShowing = false;
    _isPaused = false;
    _coming = Timer(_opening, _next);
    state = _view;
  }
}
