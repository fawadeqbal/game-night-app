import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

import 'fake_kept.dart';

/// Unknown until a test says so, as with a server without weekly cups.
final class FakeWeeklyCups extends Fake implements WeeklyCupsRepository {
  final kept = FakeKept<List<WeeklyCup>>();
  final asked = <String>[];
  Failure? failure;

  Future<Result<void>> _answer(String what) async {
    asked.add(what);
    return failure == null ? const Ok(null) : Err(failure!);
  }

  @override
  Kept<List<WeeklyCup>> mine() => kept;

  @override
  Future<Result<void>> make(
    String tournamentId, {
    required String zone,
    bool wholeClub = false,
  }) => _answer('make $tournamentId $zone${wholeClub ? ' club' : ''}');

  @override
  Future<Result<void>> setOn(String id, {required bool isOn}) =>
      _answer('$id ${isOn ? 'on' : 'off'}');

  @override
  Future<Result<void>> setInvited(String id, {required bool isInvited}) =>
      _answer('$id invited $isInvited');

  @override
  Future<Result<void>> stop(String id) {
    if (failure == null) kept.value = const [];
    return _answer('stop $id');
  }
}
