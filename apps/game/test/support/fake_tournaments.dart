import 'dart:async';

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

  /// Only what a player asks for fails, not reading.
  bool asksOnly = false;
  final _changes = StreamController<void>.broadcast();

  /// The server says that something is different.
  void change(TournamentDetail? detail) {
    current = detail;
    _changes.add(null);
  }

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
  Future<Result<TournamentDetail?>> byCode(String code) async =>
      switch (failure) {
        final failure? when !asksOnly => Err(failure),
        _ => Ok(current),
      };

  /// What anyone may see of a tournament they aren't in.
  final cards = <String, TournamentDetail>{};

  @override
  Future<Result<TournamentDetail?>> card(String id) async => Ok(cards[id]);

  @override
  Future<Result<TournamentDetail?>> ofMatch(String matchId) => byCode('');

  /// The code of every match's room.
  String? room;

  @override
  Future<Result<String?>> openRoom(String matchId) async => switch (failure) {
    final failure? => Err(failure),
    null => Ok(room),
  };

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

  @override
  Stream<void> changes(String id) => _changes.stream;

  @override
  Future<Result<String>> matchRoom(String matchId) =>
      _answer('play $matchId', 'ROOM23');

  @override
  Future<Result<void>> update(
    String id, {
    required String name,
    required GameRules rules,
    required int maxPlayers,
  }) => _answer('update $name $maxPlayers', null);

  @override
  Future<Result<void>> schedule(String id, DateTime? at) =>
      _answer('schedule $at', null);

  @override
  Future<Result<void>> start(String id) => _answer('start', null);

  @override
  Future<Result<void>> remove(String id, String userId) =>
      _answer('remove $userId', null);

  @override
  Future<Result<void>> award(String matchId, {required String winnerId}) =>
      _answer('award $matchId $winnerId', null);
}
