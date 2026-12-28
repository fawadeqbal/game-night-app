import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/kept.dart';

/// What a player has reached in the training, as the server counts it.
final class Training {
  const Training({
    this.stars = const {},
    this.paid = const {},
    this.prizes = const [],
  });

  /// By challenge, 1 to 3. Those that aren't solved are left out.
  final Map<String, int> stars;

  /// The coins a finished stage paid, by stage. Each pays once.
  final Map<int, int> paid;

  /// What finishing each stage pays now, the first one first.
  final List<int> prizes;

  /// For finishing [stage], counted from 1. Null when it isn't known.
  int? prizeOf(int stage) => paid[stage] ?? prizes.elementAtOrNull(stage - 1);
}

abstract interface class TrainingRepository {
  Kept<Training> mine();

  /// Sends the [shots] that solved a challenge, each with `x`, `y`, `vx` and
  /// `vy`. The server plays them again, so sending them twice does nothing.
  /// Answers with the coins that this paid, which is 0 for all but the last
  /// one of a stage.
  Future<Result<int>> save(String challenge, List<Map<String, Object?>> shots);
}
