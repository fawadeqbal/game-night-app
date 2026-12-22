import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

import 'fake_kept.dart';

final class FakeClubs extends Fake implements ClubsRepository {
  FakeClubs() {
    mine.answer = const Ok(null);
    top.answer = const Ok([]);
  }

  /// The club behind an invite.
  ClubPreview? found;

  /// The player's own, and others by id.
  final mine = FakeKept<Club?>();
  final others = <String, FakeKept<Club?>>{};
  final top = FakeKept<List<ClubStanding>>();
  List<ClubBadge> toFind = const [];

  /// What was asked, in order, and why the next ask fails.
  final asked = <String>[];
  Failure? failure;

  /// What the player's own club is after the next ask.
  Club? Function(Club? now)? after;

  Result<T> _done<T>(String what, T value) {
    asked.add(what);
    if (failure case final failure?) return Err(failure);
    if (after case final after?) mine.answer = Ok(after(mine.value));
    return Ok(value);
  }

  @override
  Kept<Club?> club({String? id}) => id == null
      ? mine
      : others.putIfAbsent(id, () => FakeKept()..answer = const Ok(null));

  @override
  Kept<List<ClubStanding>> standings({String? month}) => top;

  @override
  Future<Result<ClubPreview?>> preview(String code) async => Ok(found);

  @override
  Future<Result<List<ClubBadge>>> search(String text) async =>
      _done('search $text', toFind);

  @override
  Future<Result<String>> create({
    required String name,
    required String tag,
    required ClubEmblem emblem,
  }) async => _done('create $name $tag ${emblem.name}', 'CLUB23');

  @override
  Future<Result<void>> join(String code) async => _done('join $code', null);

  @override
  Future<Result<void>> leave() async => _done('leave', null);

  @override
  Future<Result<void>> remove(String userId) async =>
      _done('remove $userId', null);

  @override
  Future<Result<void>> makeOwner(String userId) async =>
      _done('owner $userId', null);

  @override
  Future<Result<String>> challenge(
    String clubId,
    GameRules rules, {
    String? name,
  }) async => _done('challenge $clubId ${rules.game.name}', 'CUP234');
}
