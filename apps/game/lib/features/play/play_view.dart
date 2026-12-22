import 'package:flutter/foundation.dart';
import 'package:gn_domain/gn_domain.dart';

/// A game as its board shows it. It stays a step behind the room while a move
/// is on its way across the board, so nobody reads a result before they see
/// it happen.
@immutable
final class PlayView {
  const PlayView({
    required this.snapshot,
    this.last,
    this.isShowing = false,
    this.isThrowing = false,
    this.isLocked = false,
    this.rerolls = 0,
  });

  final RoomSnapshot snapshot;

  /// The newest move the board shows or has shown in this game.
  final RoomEvent? last;

  /// [last] is moving across the board now.
  final bool isShowing;

  /// The dice are in the air and what they land on isn't known yet.
  final bool isThrowing;

  /// Nobody on this phone may play: a move is being shown or asked for, or the
  /// room hasn't been read since the last one.
  final bool isLocked;

  /// Re-rolls this player used in this game.
  final int rerolls;

  Room get room => snapshot.room;

  bool get isPlaying => room.status == RoomStatus.playing;

  /// Everyone's board has loaded.
  bool get hasStarted => isPlaying && room.loadUntil == null;

  bool isTurnOf(String userId) =>
      isPlaying && snapshot.turnPlayer?.userId == userId;

  bool canPlay(String userId) => !isLocked && hasStarted && isTurnOf(userId);
}
