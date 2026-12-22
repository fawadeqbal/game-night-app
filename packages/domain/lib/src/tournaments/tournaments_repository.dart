import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/kept.dart';
import 'package:gn_domain/src/rooms/game_rules.dart';
import 'package:gn_domain/src/tournaments/tournament.dart';

abstract interface class TournamentsRepository {
  /// The player's tournaments, the latest changed first.
  Kept<List<TournamentSummary>> mine({int limit = 60});

  /// Public ones taking players.
  Kept<List<TournamentSummary>> open({int limit = 40});

  /// Null when there is none, or the player isn't in it.
  Future<Result<TournamentDetail?>> byCode(String code);

  /// One that has started, for anyone to look at.
  Future<Result<TournamentDetail?>> card(String id);

  /// The tournament a match is in, for one who may see it.
  Future<Result<TournamentDetail?>> ofMatch(String matchId);
  Future<Result<TournamentPreview?>> preview(String code);

  /// Makes a tournament and returns its code.
  Future<Result<String>> create({
    required String name,
    required GameRules rules,
    required int maxPlayers,
    TournamentFormat format = TournamentFormat.knockout,
  });
  Future<Result<void>> join(String code);
  Future<Result<void>> leave(String id);

  /// The code of the match's room, made when it isn't there yet.
  Future<Result<String>> matchRoom(String matchId);

  /// The code of the match's room, for anyone in the tournament. Null while
  /// there is none.
  Future<Result<String?>> openRoom(String matchId);

  // The organiser's choices.
  Future<Result<void>> update(
    String id, {
    required String name,
    required GameRules rules,
    required int maxPlayers,
  });
  Future<Result<void>> setPublic(String id, {required bool public});
  Future<Result<void>> setFee(String id, int fee);

  /// Null for no set time.
  Future<Result<void>> schedule(String id, DateTime? at);
  Future<Result<void>> start(String id);
  Future<Result<void>> remove(String id, String userId);

  /// Gives a match to a player whose opponent never came.
  Future<Result<void>> award(String matchId, {required String winnerId});

  /// Says when the tournament may have changed: once on connecting, and after
  /// each change.
  Stream<void> changes(String id);
}
