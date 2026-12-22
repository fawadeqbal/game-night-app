import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/intl.dart';

/// Puts what others do in a room into words, for a toast. Nobody hears about
/// what they did themselves: they saw it happen.
final class RoomReporter {
  /// Who was in the lobby the last time it was read.
  Set<String>? _inLobby;

  /// Who the computer was playing for then.
  Set<String> _areAway = const {};

  /// Who was watching then. Null until it is known.
  Set<String>? _watching;
  bool _isOver = false;

  /// By seat.
  Map<int, String> _names = const {};

  /// Null when there is nothing to say.
  String? about(
    RoomUpdate update, {
    required AppLocalizations words,
    required String userId,
  }) => switch (update) {
    RoomChanged(:final snapshot) =>
      _joined(snapshot, words, userId) ?? _away(snapshot, words, userId),
    RoomHappened(:final event) => _event(event, words, userId),
    RoomWatchersChanged(:final watchers) => _watches(watchers, words, userId),
    _ => null,
  };

  /// The event of someone joining doesn't have their name; the room does.
  String? _joined(RoomSnapshot room, AppLocalizations words, String userId) {
    _names = {for (final player in room.players) player.seat: player.name};
    _isOver = room.room.status == RoomStatus.finished;
    final before = _inLobby;
    _inLobby = room.room.status == RoomStatus.lobby
        ? {for (final player in room.players) player.userId}
        : null;
    if (before == null || _inLobby == null) return null;
    final joined = room.players
        .where((p) => p.userId != userId && !before.contains(p.userId))
        .firstOrNull;
    return joined == null ? null : words.playerJoined(joined.name);
  }

  /// Players hear about each one who comes to watch.
  String? _watches(
    List<RoomWatcher> watchers,
    AppLocalizations words,
    String userId,
  ) {
    final before = _watching;
    _watching = {for (final watcher in watchers) watcher.userId};
    if (before == null || _isOver || _watching!.contains(userId)) return null;
    final came = watchers.where((w) => !before.contains(w.userId)).firstOrNull;
    return came == null ? null : words.watcherCame(came.name);
  }

  /// Someone let so many turns go by that the computer plays for them, or this
  /// player came back from that.
  String? _away(RoomSnapshot room, AppLocalizations words, String userId) {
    final before = _areAway;
    final isPlaying = room.room.status == RoomStatus.playing;
    _areAway = {
      for (final player in room.players)
        if (isPlaying && player.isAway) player.userId,
    };
    if (!isPlaying) return null;
    if (before.contains(userId) && !_areAway.contains(userId)) {
      return words.welcomeBack;
    }
    final gone = room.players
        .where(
          (p) =>
              p.userId != userId &&
              _areAway.contains(p.userId) &&
              !before.contains(p.userId),
        )
        .firstOrNull;
    return gone == null ? null : words.playerAway(gone.name);
  }

  String? _event(RoomEvent event, AppLocalizations words, String userId) {
    final isMe = event.userId == userId;
    final name = event.data['name'] as String? ?? words.someone;
    return switch (event.kind) {
      'host' => isMe ? words.youAreHost : words.newHost(name),
      'skip' => words.turnSkipped(_names[event.seat] ?? words.someone),
      'superover' => words.superOverNews('${event.data['score']}'),
      _ when isMe => null,
      'reroll' => words.playerRerolled(name),
      'forfeit' => switch (event.data['why']) {
        'away' => words.playerAwayTooLong(name),
        'removed' => words.playerRemovedByHost(name),
        _ => words.playerLeftGame(name),
      },
      'leave' => words.playerLeft(name),
      'kick' => words.playerRemoved(name),
      'stake' => switch (event.data['stake']) {
        final num stake when stake > 0 => words.hostSetStake(
          NumberFormat.decimalPattern().format(stake),
        ),
        _ => words.hostSetFree,
      },
      _ => null,
    };
  }
}
