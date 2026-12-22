import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/game_kind.dart';
import 'package:gn_domain/src/rooms/game_rules.dart';
import 'package:gn_domain/src/rooms/room.dart';
import 'package:gn_domain/src/rooms/room_bots.dart';
import 'package:gn_domain/src/rooms/room_channel.dart';

/// What the server answers when a phone says its board is ready.
enum BoardReady {
  /// Everyone is ready: play.
  go,

  /// Another player's board is still loading.
  wait,

  /// Someone never got ready, so the game was called off and stakes returned.
  cancelled,

  /// The room isn't there or isn't playing any more.
  over,
}

/// Rooms: making, joining, running and leaving them. Playing a turn is
/// `GameMoves`; finding strangers is `MatchmakingRepository`.
abstract interface class RoomsRepository {
  /// Makes a friends' room and returns its code.
  Future<Result<String>> create(GameRules rules, {String name = ''});

  /// Joins by code and returns the code. Joining twice is fine.
  Future<Result<String>> join(String code);

  /// Null when no room has this code.
  Future<Result<RoomPreview?>> preview(String code);

  /// The whole room, or null when it's closed or the player isn't in it.
  Future<Result<RoomSnapshot?>> load(String code);

  /// What happened after event [after], oldest first.
  Future<Result<List<RoomEvent>>> events(String roomId, {required int after});

  /// The chat after message [after], oldest first, at most the newest 60.
  Future<Result<List<RoomMessage>>> messages(String roomId, {int after = 0});

  Future<Result<void>> say(String roomId, RoomMessageKind kind, String body);

  Future<Result<List<RoomSummary>>> mine({
    Set<RoomStatus> statuses = const {RoomStatus.lobby, RoomStatus.playing},
    int limit = 20,
  });

  Future<Result<List<OpenRoom>>> open({GameKind? game});

  /// The bots a host can add with [addBot].
  Future<Result<RoomBots>> bots();

  // The host's choices, in the lobby.
  Future<Result<void>> rename(String roomId, String name);
  Future<Result<void>> setRules(String roomId, GameRules rules);
  Future<Result<void>> setStake(String roomId, int stake);
  Future<Result<void>> setPublic(String roomId, {required bool public});
  Future<Result<void>> addBot(String roomId);
  Future<Result<void>> removeBot(String roomId, String botId);
  Future<Result<void>> kick(String roomId, String userId);

  /// Takes place 0 to 3 in a team game; partners are two apart. The host can
  /// move [userId] and swap with whoever sits there.
  Future<Result<void>> takeSeat(String roomId, int seat, {String? userId});
  Future<Result<void>> shuffleTeams(String roomId);

  /// Starts the game. In a tournament match, says this player is ready.
  Future<Result<void>> start(String roomId);

  /// This phone's board has loaded.
  Future<Result<BoardReady>> boardReady(String roomId);

  /// Asks for another game. True when it started, false when others still have
  /// to say yes.
  Future<Result<bool>> rematch(String roomId);

  /// Goes back to the lobby after a game.
  Future<Result<void>> reopen(String roomId);

  /// Leaves for good. During a game this gives it up.
  Future<Result<void>> leave(String roomId);

  /// Gives up the game but stays in the room.
  Future<Result<void>> forfeit(String roomId);

  /// Closes the room for everyone.
  Future<Result<void>> close(String roomId);

  /// Says whether this player is looking at the room, so the server doesn't
  /// send them a "your turn" alert for a board they can see.
  Future<Result<void>> here(String roomId, {required bool looking});

  /// Takes the turns back after the server played some for them.
  Future<Result<void>> imBack(String roomId);
}
