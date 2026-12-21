import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/kept.dart';
import 'package:gn_domain/src/progress/progress.dart';

/// The player's own level, streak, challenges and wallet.
abstract interface class ProgressRepository {
  Kept<Progress> mine();

  Future<Result<DailyReward>> claimDaily();

  /// The daily top-up for a player with fewer than 100 coins.
  Future<Result<Progress>> claimTopUp();

  /// Swaps one of today's challenges for another.
  Future<Result<Progress>> swapChallenge(String challengeId);

  /// The wallet changes kept on this phone, newest first.
  Stream<List<WalletEntry>> watchWallet();

  /// Wallet changes, newest first, 50 at a time. Pass the last id for more.
  Future<Result<List<WalletEntry>>> wallet({int? before});
}
