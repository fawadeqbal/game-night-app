import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/progress/progress.dart';

/// The player's own level, streak, challenges and wallet.
abstract interface class ProgressRepository {
  Future<Result<Progress>> load();

  Future<Result<DailyReward>> claimDaily();

  /// The daily top-up for a player with fewer than 100 coins.
  Future<Result<Progress>> claimTopUp();

  /// Swaps one of today's challenges for another.
  Future<Result<Progress>> swapChallenge(String challengeId);

  /// Wallet changes, newest first, 50 at a time. Pass the last id for more.
  Future<Result<List<WalletEntry>>> wallet({int? before});
}
