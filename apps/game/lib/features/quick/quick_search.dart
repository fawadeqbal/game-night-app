import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/quick/quick_table.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// A search for someone to play.
@immutable
final class Search {
  const Search(
    this.table, {
    required this.since,
    this.code,
    this.isFound = false,
    this.isEnding = false,
  });

  final QuickTable table;

  /// On the server's clock.
  final DateTime since;

  /// The room the player waits in. Null until the server gives one.
  final String? code;

  /// Someone sat down, so the match is on.
  final bool isFound;

  /// The seat is being given back.
  final bool isEnding;

  Search copyWith({String? code, bool? isFound, bool? isEnding}) => Search(
    table,
    since: since,
    code: code ?? this.code,
    isFound: isFound ?? this.isFound,
    isEnding: isEnding ?? this.isEnding,
  );
}

/// The search of this player, or null. It goes on for as long as a screen
/// shows it. After that the seat is given back, so nobody is ever matched
/// with an empty chair.
final quickSearchProvider = NotifierProvider.autoDispose<QuickSearch, Search?>(
  QuickSearch.new,
);

final class QuickSearch extends Notifier<Search?> {
  static const _beat = Duration(seconds: 20);
  static const _retry = Duration(seconds: 3);

  late Services _services;

  /// The room, as it changes.
  ProviderSubscription<RoomView>? _seat;
  Timer? _next;

  // What is needed after the last screen is gone, when the state isn't there.
  String? _code;
  bool _isOver = true;

  /// Counts the times a room was asked for. An answer to an older one is for
  /// a search that has ended.
  int _asked = 0;

  @override
  Search? build() {
    _services = ref.watch(servicesProvider);
    ref
      ..listen(isOnlineProvider, (_, isOnline) {
        if (isOnline && state != null && _code == null) unawaited(_ask());
      })
      ..onDispose(() {
        if (_code case final code? when !_isOver) {
          unawaited(_giveBack(_services, code));
        }
        _stop();
      });
    return null;
  }

  /// Looks for a player at [table]. A second tap does nothing.
  void start(QuickTable table) {
    if (state != null) return;
    _isOver = false;
    state = Search(table, since: _services.clock.now());
    unawaited(_ask());
  }

  /// Goes on with the search that has [room] already.
  void adopt(Room room) {
    if (state != null) return;
    _isOver = false;
    state = Search(QuickTable.of(room), since: _services.clock.now());
    _sit(room.code);
  }

  /// Ends the search. When someone sat down in the meantime the match is on
  /// after all, and nobody loses their coins by leaving it.
  Future<void> cancel() async {
    final search = state;
    if (search == null || search.isEnding || search.isFound) return;
    final code = _code;
    if (code == null) return _end();
    state = search.copyWith(isEnding: true);
    final isBack = await _giveBack(_services, code);
    if (!ref.mounted || state?.isFound != false) return;
    isBack
        ? _end()
        : unawaited(ref.read(roomProvider(code).notifier).refresh());
    if (!isBack) state = state?.copyWith(isEnding: false);
  }

  /// Leaves the room while nobody else is in it. False when the match is on.
  static Future<bool> _giveBack(Services services, String code) async {
    final room = (await services.rooms.load(code)).valueOrNull?.room;
    if (room == null) return true;
    if (room.status != RoomStatus.lobby) return false;
    await services.rooms.leave(room.id);
    return true;
  }

  void _end() {
    _stop();
    _isOver = true;
    state = null;
  }

  void _stop() {
    _asked++;
    _next?.cancel();
    _seat?.close();
    _seat = null;
    _code = null;
  }

  Future<void> _ask() async {
    final search = state;
    if (search == null) return;
    _stop();
    final asked = _asked;
    final services = _services;
    final QuickTable(:game, :stake, :kind, :level) = search.table;
    final result = await services.matchmaking.find(
      game,
      ranked: kind == RoomKind.ranked,
      stake: stake,
      level: level,
    );
    if (!ref.mounted || asked != _asked) {
      // Ended while the seat was being taken.
      if (result case Ok(value: final code)) {
        await _giveBack(services, code);
      }
      return;
    }
    switch (result) {
      case Ok(value: final code):
        _sit(code);
      case Err(failure: NetworkFailure()):
        _next = Timer(_retry, _ask);
      case Err(:final failure):
        _end();
        ref.read(toastsProvider.notifier).showFailure(failure);
    }
  }

  void _sit(String code) {
    _code = code;
    state = state!.copyWith(code: code);
    _seat = ref.listen(
      roomProvider(code),
      (_, room) => _onRoom(room),
      fireImmediately: true,
    );
    _next = Timer.periodic(_beat, (_) => unawaited(_stillHere()));
  }

  void _onRoom(RoomView room) {
    final search = state;
    if (search == null || search.isFound) return;
    if (room.end != null) {
      // The server cleared the table, so look again at the same one.
      if (!search.isEnding) unawaited(Future.microtask(_ask));
      return;
    }
    final status = room.snapshot?.room.status;
    if (status == null || status == RoomStatus.lobby) return;
    _isOver = true;
    _next?.cancel();
    state = search.copyWith(isFound: true, isEnding: false);
  }

  /// Keeps the table findable however long it takes. When the server says no,
  /// it cleared the table or the match began: the room knows which.
  Future<void> _stillHere() async {
    final code = _code;
    final id = _seat?.read().snapshot?.room.id;
    if (code == null || id == null) return;
    final result = await _services.matchmaking.keepWaiting(id);
    if (!ref.mounted || _code != code || result.valueOrNull != false) return;
    await ref.read(roomProvider(code).notifier).refresh();
  }
}
