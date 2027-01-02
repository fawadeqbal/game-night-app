import 'package:gn_core/gn_core.dart';

/// Playing a turn online. The server rolls, checks and decides; each call
/// answers with the move's event data, which that game's engine reads.
///
/// `seen` is the id of the newest move this phone has shown. The server refuses
/// when there's a newer one, so nobody plays on a board they haven't seen.
abstract interface class GameMoves {
  Future<Result<Map<String, Object?>>> rollDoubleSix(
    String roomId, {
    int? seen,
  });

  /// Spends a gem to roll again.
  Future<Result<Map<String, Object?>>> rerollDoubleSix(
    String roomId, {
    int? seen,
  });

  Future<Result<Map<String, Object?>>> rollSnakes(String roomId, {int? seen});

  Future<Result<Map<String, Object?>>> rollLudo(String roomId, {int? seen});

  /// Plays the die that was rolled with [piece].
  Future<Result<Map<String, Object?>>> moveLudo(
    String roomId,
    int piece, {
    int? seen,
  });

  Future<Result<Map<String, Object?>>> moveKat(
    String roomId,
    Map<String, Object?> move,
  );
  Future<Result<void>> offerKatDraw(String roomId);
  Future<Result<void>> answerKatDraw(String roomId, {required bool accept});
  Future<Result<void>> resignKat(String roomId);

  /// Puts the player's mark in [cell], 0 to 8 from the top left.
  Future<Result<Map<String, Object?>>> markTicTacToe(
    String roomId,
    int cell, {
    int? seen,
  });

  /// Plays a card or says something in a game where everyone holds cards, as
  /// that game's engine writes [move].
  Future<Result<Map<String, Object?>>> playCards(
    String roomId,
    Map<String, Object?> move, {
    int? seen,
  });

  /// Lets an arrow go. The server works out where it lands.
  Future<Result<Map<String, Object?>>> shootArrow(
    String roomId,
    Map<String, Object?> shot, {
    int? seen,
  });

  Future<Result<Map<String, Object?>>> shootCarrom(
    String roomId,
    Map<String, Object?> shot,
  );

  /// Asks the server to play for whoever ran out of time, or for a bot whose
  /// wait is over. The server checks the clock and does it once, however many
  /// phones ask.
  Future<Result<void>> playForLate(String roomId);

  /// The host skips a player who is away in a room with no timer.
  Future<Result<void>> skipTurn(String roomId);
}
