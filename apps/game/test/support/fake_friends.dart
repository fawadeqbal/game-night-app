import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

import 'fake_kept.dart';

final class FakeFriends extends Fake implements FriendsRepository {
  final people = FakeKept<List<Person>>();
  final played = FakeKept<List<Person>>();
  final live = FakeKept<List<LiveGame>>()..answer = const Ok([]);
  final invited = FakeKept<List<GameInvite>>();

  /// What a search finds, and whose the friend codes are.
  List<Person> toFind = const [];
  final codes = <String, Person>{};

  /// Everything that was asked, in order.
  final asked = <String>[];
  Failure? failure;

  @override
  Kept<List<Person>> all() => people;

  /// Unknown until a test says so, as with a server without blocking.
  final kept = FakeKept<List<Person>>();

  @override
  Kept<List<Person>> blocked() => kept;

  @override
  Future<Result<void>> block(String userId, {required bool isOn}) async {
    asked.add('${isOn ? 'block' : 'unblock'} $userId');
    if (failure case final failure?) return Err(failure);
    kept.value = [
      for (final person in kept.value ?? const <Person>[])
        if (person.userId != userId) person,
      if (isOn) Person(userId: userId, name: 'Sara', relation: Relation.none),
    ];
    return const Ok(null);
  }

  @override
  Kept<List<Person>> suggestions() => played;

  @override
  Kept<List<LiveGame>> gamesToWatch() => live;

  @override
  Kept<List<GameInvite>> invites() => invited;

  @override
  Future<Result<void>> invite(String userId, {required String code}) async {
    asked.add('$userId to $code');
    return failure == null ? const Ok(null) : Err(failure!);
  }

  @override
  Future<Result<List<Person>>> search(String name) async {
    asked.add('search $name');
    return failure == null ? Ok(toFind) : Err(failure!);
  }

  @override
  Future<Result<Person?>> byCode(String code) async => Ok(codes[code]);

  // Like the real one, these show in [people] at once.

  @override
  Future<void> request(String userId, {required String name}) async {
    asked.add('ask $userId');
    final all = people.value ?? const [];
    final known = all.any((person) => person.userId == userId);
    people.value = [
      for (final person in all)
        person.userId == userId
            ? person.copyWith(relation: Relation.friend)
            : person,
      if (!known) Person(userId: userId, name: name, relation: Relation.sent),
    ];
  }

  @override
  Future<void> respond(String friendshipId, {required bool accept}) async {
    asked.add('${accept ? 'accept' : 'decline'} $friendshipId');
    _keep((person) => person.friendshipId != friendshipId);
  }

  @override
  Future<void> remove(String userId) async {
    asked.add('remove $userId');
    _keep((person) => person.userId != userId);
  }

  @override
  Future<void> declineInvite(String inviteId) async {
    asked.add('decline invite $inviteId');
    invited.value = [
      ...?invited.value?.where((invite) => invite.id != inviteId),
    ];
  }

  @override
  Future<void> dismissInvite(String inviteId) async {
    asked.add('dismiss $inviteId');
    invited.value = [
      for (final invite in invited.value ?? const <GameInvite>[])
        invite.id == inviteId ? invite.copyWith(dismissed: true) : invite,
    ];
  }

  void _keep(bool Function(Person person) isKept) =>
      people.value = [...?people.value?.where(isKept)];
}
