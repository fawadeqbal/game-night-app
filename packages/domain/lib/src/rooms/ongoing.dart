import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/rooms/room.dart';
import 'package:gn_domain/src/tournaments/tournament.dart';

part 'ongoing.freezed.dart';

/// Something going on that the player can step into from home.
@freezed
sealed class Ongoing with _$Ongoing {
  /// A room they are in: a game to go on with, a lobby, or an open search.
  const factory Ongoing.room({
    required String id,
    required String code,
    required String name,
    required RoomStatus status,
    required RoomKind kind,
  }) = OngoingRoom;

  /// Their own tournament match, waiting for them or being played.
  const factory Ongoing.match({
    required String tournamentCode,
    required MatchStage stage,
    required bool isStarted,
  }) = OngoingMatch;

  /// A match of others in their tournament, to watch.
  const factory Ongoing.watch({
    required String matchId,
    required MatchStage stage,
    required String first,
    required String second,
  }) = OngoingWatch;
}

/// Which match of which tournament.
@freezed
abstract class MatchStage with _$MatchStage {
  const factory MatchStage({
    required String tournament,
    required TournamentFormat format,
    required int round,
    required int rounds,
  }) = _MatchStage;

  const MatchStage._();

  /// Rounds left after this one in a knockout: 0 is the final. Null when every
  /// round is a matchday.
  int? get roundsLeft => format.isKnockout ? rounds - round : null;
}

// ignore: one_member_abstracts, a repository like the others.
abstract interface class OngoingRepository {
  /// What matters most first: the player's own match or room, then up to two
  /// matches to watch.
  Future<Result<List<Ongoing>>> now();
}
