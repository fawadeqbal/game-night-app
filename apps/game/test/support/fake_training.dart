import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

import 'fake_kept.dart';

/// A server that counts every solution, and pays for the last of a stage.
final class FakeTraining implements TrainingRepository {
  final kept = FakeKept<Training>()
    ..answer = const Ok(Training(prizes: [100, 200, 300]));

  /// The challenges that were sent, with how many shots.
  final saved = <(String, int)>[];

  /// What the next one pays.
  int won = 0;
  Failure? failure;

  @override
  Kept<Training> mine() => kept;

  @override
  Future<Result<int>> save(
    String challenge,
    List<Map<String, Object?>> shots,
  ) async {
    if (failure case final failure?) return Err(failure);
    saved.add((challenge, shots.length));
    return Ok(won);
  }
}
