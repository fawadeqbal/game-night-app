import 'package:gn_domain/src/tournaments/bracket.dart';
import 'package:gn_domain/src/tournaments/tournament.dart';

/// What a finished game came to in its tournament, for one of its players.
/// Someone who watched sees it as the winner does.
enum MatchEnd {
  /// The server hasn't said yet.
  deciding,

  /// A tie in a knockout: they play it again.
  replay,

  /// A tie where that is a result.
  draw,

  /// Everyone plays everyone: points, and nobody is out.
  won,
  lost,

  // A knockout.
  through,
  champion,
  knockedOut,
  runnerUp;

  /// [isTied] says that the game itself has no winner.
  static MatchEnd of(
    TournamentDetail cup,
    TournamentMatch match, {
    required String? userId,
    required bool isTied,
  }) {
    final isKnockout = cup.tournament.format.isKnockout;
    if (match.status != MatchStatus.done) {
      return isTied && isKnockout ? replay : deciding;
    }
    if (match.winnerId == null) return draw;
    final isWinner = match.winnerId == userId || !match.has(userId ?? '');
    if (!isKnockout) return isWinner ? won : lost;
    final isFinal = match.round >= cup.rounds;
    if (isWinner) return isFinal ? champion : through;
    return isFinal ? runnerUp : knockedOut;
  }
}
