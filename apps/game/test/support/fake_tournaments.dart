import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

import 'fake_kept.dart';

final class FakeTournaments extends Fake implements TournamentsRepository {
  TournamentPreview? found;
  final own = FakeKept<List<TournamentSummary>>();
  final public = FakeKept<List<TournamentSummary>>();

  /// The one there is, by its code.
  TournamentDetail? current;
  Failure? failure;

  /// What was asked, in order.
  final asked = <String>[];

  Future<Result<T>> _answer<T>(String what, T value) async {
    asked.add(what);
    return switch (failure) {
      final failure? => Err(failure),
      null => Ok(value),
    };
  }

  @override
  Kept<List<TournamentSummary>> mine({int limit = 60}) => own;

  @override
  Kept<List<TournamentSummary>> open({int limit = 40}) => public;

  @override
  Future<Result<TournamentPreview?>> preview(String code) async => Ok(found);

  @override
  Future<Result<TournamentDetail?>> byCode(String code) async => Ok(current);

  @override
  Future<Result<String>> create({
    required String name,
    required GameRules rules,
    required int maxPlayers,
    TournamentFormat format = TournamentFormat.knockout,
  }) => _answer('create $name ${format.id} $maxPlayers', 'CUP234');

  @override
  Future<Result<void>> join(String code) => _answer('join $code', null);

  @override
  Future<Result<void>> leave(String id) => _answer('leave $id', null);

  @override
  Future<Result<void>> setPublic(String id, {required bool public}) =>
      _answer('public $public', null);

  @override
  Future<Result<void>> setFee(String id, int fee) => _answer('fee $fee', null);
}
