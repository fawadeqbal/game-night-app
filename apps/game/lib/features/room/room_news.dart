import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/intl.dart';

/// Puts what others do in a room into words, for a toast. Nobody hears about
/// what they did themselves: they saw it happen.
final class RoomReporter {
  /// Who was in the lobby the last time it was read.
  Set<String>? _inLobby;

  /// Null when there is nothing to say.
  String? about(
    RoomUpdate update, {
    required AppLocalizations words,
    required String userId,
  }) => switch (update) {
    RoomChanged(:final snapshot) => _joined(snapshot, words, userId),
    RoomHappened(:final event) => _event(event, words, userId),
    _ => null,
  };

  /// The event of someone joining doesn't have their name; the room does.
  String? _joined(RoomSnapshot room, AppLocalizations words, String userId) {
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

  String? _event(RoomEvent event, AppLocalizations words, String userId) {
    final isMe = event.userId == userId;
    final name = event.data['name'] as String? ?? words.someone;
    return switch (event.kind) {
      'host' => isMe ? words.youAreHost : words.newHost(name),
      _ when isMe => null,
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
