import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/features/room/room_line.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:gn_domain/gn_domain.dart';

/// What the game in a room paid this player: nothing until it ends, loading
/// while the server counts, and null data when it can't be told.
final rewardsProvider = NotifierProvider.autoDispose
    .family<RewardsSession, AsyncValue<GameRewards?>?, String>(
      RewardsSession.new,
    );

/// Remembers what the player had during the game, and compares when it ends.
final class RewardsSession extends Notifier<AsyncValue<GameRewards?>?> {
  RewardsSession(this.code);

  final String code;

  /// The game [_before] is from.
  int? _round;
  Progress? _before;
  WaitingCounts? _waitingBefore;

  bool _isCheered = false;

  /// True once for every game that brought a new level.
  bool takeLevelUp() {
    if (_isCheered || !(state?.value?.isLevelUp ?? false)) return false;
    return _isCheered = true;
  }

  Services get _services => ref.read(servicesProvider);

  @override
  AsyncValue<GameRewards?>? build() {
    ref
      ..listen(progressProvider, (_, copy) {
        if (_isPlaying) _before = copy.value?.value ?? _before;
      })
      ..listen(roomProvider(code).select((room) => room.snapshot?.room), (
        before,
        room,
      ) {
        if (room != null) _follow(before, room);
      });
    if (ref.read(roomProvider(code)).snapshot?.room case final room?) {
      if (room.status == RoomStatus.playing) _remember(room);
    }
    return null;
  }

  bool get _isPlaying =>
      ref.read(roomProvider(code)).snapshot?.room.status == RoomStatus.playing;

  void _follow(Room? before, Room room) {
    if (room.status == RoomStatus.playing && _round != room.round) {
      _remember(room);
      state = null;
    }
    final hasEnded =
        before?.status == RoomStatus.playing &&
        room.status == RoomStatus.finished;
    final isPlayer =
        ref
            .read(roomProvider(code))
            .snapshot
            ?.player(ref.read(accountProvider)?.id ?? '') !=
        null;
    if (hasEnded && isPlayer) unawaited(_compare(room.round));
  }

  void _remember(Room room) {
    _round = room.round;
    _isCheered = false;
    _before = ref.read(progressProvider).value?.value;
    _waitingBefore = ref.read(waitingCountsProvider).value;
    // The entry has just been paid.
    if (room.stake > 0) unawaited(_services.progress.mine().load());
  }

  Future<void> _compare(int round) async {
    final before = _before;
    // Friends nearby play for nothing.
    if (ref.read(roomLineProvider(code)).isNearby) return;
    if (before == null || _round != round) return;
    state = const AsyncLoading();
    final (progress, waiting) = await (
      _services.progress.mine().load(),
      _services.notifications.waiting().load(),
    ).wait;
    if (!ref.mounted || _round != round) return;
    state = AsyncData(switch (progress.valueOrNull) {
      final after? => GameRewards.between(
        before,
        after,
        waitingBefore: _waitingBefore,
        waitingAfter: waiting.valueOrNull,
      ),
      null => null,
    });
  }
}
