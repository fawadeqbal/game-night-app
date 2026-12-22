import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/room/room_line.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:gn_domain/gn_domain.dart';

/// A game that is about to begin.
@immutable
final class GameStart {
  const GameStart(this.snapshot, {required this.isRematch});

  final RoomSnapshot snapshot;
  final bool isRematch;

  Room get room => snapshot.room;

  /// The two were brought together, so they see each other first.
  bool get isMeeting => !isRematch && room.kind != RoomKind.casual;

  /// Everyone's entry goes into the pot. A tournament has its own prizes.
  bool get hasPot => room.pot > 0 && room.matchId == null;
}

/// The steps between the lobby and the board of a room, or null when none are
/// on. The board says it is ready after them, so no time of a turn is lost.
final gameStartProvider = NotifierProvider.autoDispose
    .family<GameStartNotifier, GameStart?, String>(GameStartNotifier.new);

final class GameStartNotifier extends Notifier<GameStart?> {
  GameStartNotifier(this.code);

  final String code;

  static const _again = Duration(milliseconds: 2500);

  Timer? _ready;

  @override
  GameStart? build() {
    ref
      ..listen(roomProvider(code), (before, now) {
        final start = _startOf(before?.snapshot?.room, now.snapshot);
        if (start != null) state = start;
        if (now.snapshot?.room.status != RoomStatus.playing) state = null;
        _sayReady();
      })
      ..onDispose(() => _ready?.cancel());
    return _startOf(null, ref.read(roomProvider(code)).snapshot);
  }

  void done() {
    state = null;
    _sayReady();
  }

  /// Tells the server the board is there, now and then until it goes on. It
  /// starts the clock once every player's board is.
  void _sayReady() {
    final snapshot = ref.read(roomProvider(code)).snapshot;
    final room = snapshot?.room;
    final isAwaited =
        room?.loadUntil != null &&
        room?.status == RoomStatus.playing &&
        snapshot?.player(ref.read(accountProvider)?.id ?? '') != null;
    if (state != null || !isAwaited) {
      _ready?.cancel();
      _ready = null;
      return;
    }
    if (_ready != null) return;
    Future<void> say() async {
      final result = await ref
          .read(roomLineProvider(code))
          .rooms
          .boardReady(room!.id);
      if (!ref.mounted || result.valueOrNull == BoardReady.wait) return;
      unawaited(ref.read(roomProvider(code).notifier).refresh());
    }

    unawaited(say());
    _ready = Timer.periodic(_again, (_) => unawaited(say()));
  }

  /// The game that begins with [now]. One that was going on already when this
  /// phone opened it has none, unless the server still waits for the boards.
  static GameStart? _startOf(Room? before, RoomSnapshot? now) {
    if (now == null || now.room.status != RoomStatus.playing) return null;
    final isNew = before == null
        ? now.room.loadUntil != null
        : before.status != RoomStatus.playing;
    return isNew
        ? GameStart(now, isRematch: before?.status == RoomStatus.finished)
        : null;
  }
}
