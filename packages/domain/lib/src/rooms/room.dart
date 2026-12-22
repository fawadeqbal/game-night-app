import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_domain/src/game_kind.dart';
import 'package:gn_domain/src/rooms/game_rules.dart';

part 'room.freezed.dart';

/// Where a room is in its life.
enum RoomStatus { lobby, playing, finished }

/// How long a room stays after its game, on the server's clock. In step with
/// `private.tick_rooms()` in the database.
Duration _restOf(RoomKind kind, {required bool isMatch}) => Duration(
  minutes: isMatch
      ? 60
      : kind == RoomKind.casual
      ? 15
      : 5,
);

/// How the players came together.
enum RoomKind {
  /// Friends, an open room, or a tournament match.
  casual,
  quick,
  ranked,
}

/// A room as the server keeps it.
@freezed
abstract class Room with _$Room {
  const factory Room({
    required String id,
    required String code,
    required GameKind game,
    required String name,
    required String hostId,
    required GameRules rules,
    required RoomStatus status,
    required RoomKind kind,

    /// Which game this is in the room: 1 for the first, more after a rematch.
    required int round,
    required int maxPlayers,
    required DateTime updatedAt,

    /// Whose turn it is, while playing.
    int? turnSeat,

    /// When the turn runs out, on the server's clock.
    DateTime? turnDeadline,

    /// Set while the server waits for every player's board to load.
    DateTime? loadUntil,

    /// The tournament match this room is for.
    String? matchId,

    /// What everyone puts in, and what is in the pot now.
    @Default(0) int stake,
    @Default(0) int pot,
    @Default(false) bool isPublic,

    /// The game's own state. Only that game's engine reads it.
    @Default(<String, Object?>{}) Map<String, Object?> state,
  }) = _Room;

  const Room._();

  /// Players who said yes to a rematch, or are ready for a tournament match.
  Set<String> get ready => {
    for (final key in const ['rematch', 'ready'])
      ...((state[key] as List?) ?? const <Object?>[]).cast<String>(),
  };

  /// When a finished room closes by itself. Null before the end.
  DateTime? get closesAt =>
      status != RoomStatus.finished ? null : updatedAt.add(rest);

  /// How long a finished room stays open.
  Duration get rest => _restOf(kind, isMatch: matchId != null);

  bool get hasTeams => rules.hasTeams;
}

/// Someone sitting in a room.
@freezed
abstract class RoomPlayer with _$RoomPlayer {
  const factory RoomPlayer({
    required String userId,
    required String name,
    required int seat,
    @Default(0) int score,

    /// Left or was removed during the game.
    @Default(false) bool forfeited,

    /// Turns in a row played for them because time ran out.
    @Default(0) int missedTurns,
    DateTime? seenAt,

    /// The game's own notes about this player, such as their rolls.
    @Default(<String, Object?>{}) Map<String, Object?> state,
  }) = _RoomPlayer;

  const RoomPlayer._();

  /// From this many [missedTurns] on, the server plays for them.
  static const awayFrom = 3;

  bool get isAway => missedTurns >= awayFrom;
}

/// Something that happened in a room. [id] only goes up, so it is also how a
/// phone knows what it has missed.
@freezed
abstract class RoomEvent with _$RoomEvent {
  const factory RoomEvent({
    required int id,
    required String kind,
    required int round,
    required DateTime at,
    String? userId,
    int? seat,
    @Default(<String, Object?>{}) Map<String, Object?> data,
  }) = _RoomEvent;
}

/// Everything needed to draw a room.
@freezed
abstract class RoomSnapshot with _$RoomSnapshot {
  const factory RoomSnapshot({
    required Room room,

    /// In seat order.
    required List<RoomPlayer> players,

    /// The newest roll, move or shot, to put the board where it left it.
    RoomEvent? lastMove,

    /// Ids of the newest events, newest first. A phone that hasn't had one of
    /// them has missed something.
    @Default(<int>[]) List<int> newestEvents,
  }) = _RoomSnapshot;

  const RoomSnapshot._();

  RoomPlayer? player(String userId) =>
      players.where((p) => p.userId == userId).firstOrNull;

  RoomPlayer? get turnPlayer =>
      players.where((p) => p.seat == room.turnSeat).firstOrNull;
}

/// A room in a list of the player's own rooms.
@freezed
abstract class RoomSummary with _$RoomSummary {
  const factory RoomSummary({
    required String id,
    required String code,
    required String name,
    required GameKind game,
    required RoomStatus status,
    required RoomKind kind,
    required String hostId,
    required int players,
    required DateTime updatedAt,
    String? matchId,
  }) = _RoomSummary;

  const RoomSummary._();

  /// The same as [Room.closesAt].
  DateTime? get closesAt => status != RoomStatus.finished
      ? null
      : updatedAt.add(_restOf(kind, isMatch: matchId != null));
}

/// A public room anyone can join.
@freezed
abstract class OpenRoom with _$OpenRoom {
  const factory OpenRoom({
    required String id,
    required String code,
    required String name,
    required GameKind game,
    required GameRules rules,
    required String hostId,
    required String hostName,
    required int players,
    required int maxPlayers,
    required int stake,
    required DateTime createdAt,

    /// The player already sits in it.
    required bool joined,
  }) = _OpenRoom;
}

/// What someone with an invite sees before joining.
@freezed
abstract class RoomPreview with _$RoomPreview {
  const factory RoomPreview({
    required String code,
    required String name,
    required GameKind game,
    required GameRules rules,
    required RoomStatus status,
    required int players,
    required int maxPlayers,
    required bool joined,
    String? hostName,
  }) = _RoomPreview;
}
