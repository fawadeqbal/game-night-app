import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/game_kind.dart';
import 'package:gn_domain/src/kept.dart';

part 'weekly_cup.freezed.dart';

/// A tournament that comes back every week by itself.
@freezed
abstract class WeeklyCup with _$WeeklyCup {
  const factory WeeklyCup({
    required String id,
    required String name,
    required GameKind game,
    required String hostId,
    required String hostName,

    /// Its next start, and so the day and the time of every week.
    required DateTime nextAt,

    /// False while it is paused.
    required bool isOn,

    /// Whether this player is invited every week.
    required bool isInvited,

    /// The latest first.
    required List<PastChampion> champions,

    /// The club that is invited every week.
    String? clubName,

    /// The one that takes players or is being played.
    String? tournamentId,
    String? code,
  }) = _WeeklyCup;
}

@freezed
abstract class PastChampion with _$PastChampion {
  const factory PastChampion({
    required String tournamentId,
    required String name,
    required DateTime at,

    /// Null when they are gone.
    String? userId,
  }) = _PastChampion;
}

abstract interface class WeeklyCupsRepository {
  /// Those this player runs or is invited to, the next one first.
  Kept<List<WeeklyCup>> mine();

  /// Makes a tournament with a start time come back every week, at that time
  /// on the clock in [zone]. With [wholeClub], everyone in the organiser's
  /// club is invited each time.
  Future<Result<void>> make(
    String tournamentId, {
    required String zone,
    bool wholeClub = false,
  });

  /// Pauses it, or turns it on again.
  Future<Result<void>> setOn(String id, {required bool isOn});

  /// Whether this player gets the invites.
  Future<Result<void>> setInvited(String id, {required bool isInvited});

  /// Ends it. What was played stays.
  Future<Result<void>> stop(String id);
}
