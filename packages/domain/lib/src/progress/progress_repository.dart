import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/kept.dart';
import 'package:gn_domain/src/progress/lucky_play.dart';
import 'package:gn_domain/src/progress/progress.dart';

/// The player's own level, streak, challenges and wallet.
abstract interface class ProgressRepository {
  Kept<Progress> mine();

  Future<Result<DailyReward>> claimDaily();

  /// The daily top-up for a player with fewer than 100 coins.
  Future<Result<Progress>> claimTopUp();

  /// Swaps one of today's challenges for another.
  Future<Result<Progress>> swapChallenge(String challengeId);

  /// Rolls the Lucky dice for a new play, or gives back the one that is open.
  Future<Result<LuckyPlay>> startLucky();

  /// Rolls the dice again that aren't in [kept], which holds their places.
  Future<Result<LuckyPlay>> rollLucky(String playId, Set<int> kept);

  /// Ends the play and pays what the dice come to.
  Future<Result<LuckyPlay>> cashLucky(String playId);

  /// The wallet changes kept on this phone, newest first.
  Stream<List<WalletEntry>> watchWallet();

  /// Wallet changes, newest first, 50 at a time. Pass the last id for more.
  Future<Result<List<WalletEntry>>> wallet({int? before});
}
