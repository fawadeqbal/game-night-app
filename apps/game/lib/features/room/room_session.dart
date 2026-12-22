import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/instant.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/room/room_line.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// How a room stopped being there for this player.
enum RoomEnd {
  /// No room has this code, or it closed before they came.
  notFound,

  /// They have to join it first.
  notJoined,
  closed,

  /// Nobody started another game, so it closed by itself.
  closedAfterGame,
  removed,

  /// They left or closed it themselves.
  left,
}

/// A room as the screen knows it: still opening, open, or gone.
@immutable
final class RoomView {
  const RoomView({this.snapshot, this.failure, this.end});

  final RoomSnapshot? snapshot;

  /// Why it can't be read now. It keeps trying.
  final Failure? failure;
  final RoomEnd? end;
}

/// The bots there are. Empty until it is known.
final botsProvider = FutureProvider<RoomBots>((ref) async {
  ref.watch(accountProvider.select((account) => account?.id));
  final result = await ref.watch(servicesProvider).rooms.bots();
  return result.valueOrNull ?? const RoomBots();
});

/// The room with a code, live for as long as its screen is open.
final roomProvider = NotifierProvider.autoDispose
    .family<RoomSession, RoomView, String>(RoomSession.new);

/// Whether this player sits in the room, and doesn't only watch it.
final isPlayerProvider = Provider.autoDispose.family<bool, String>((ref, code) {
  final id = ref.watch(accountProvider.select((account) => account?.id));
  return ref.watch(
    roomProvider(code)
        .select((room) => room.snapshot?.player(id ?? '') != null),
  );
});

final class RoomSession extends Notifier<RoomView> {
  RoomSession(this.code);

  final String code;

  final _updates = StreamController<RoomUpdate>.broadcast(sync: true);
  RoomChannel? _channel;
  bool _wasRemoved = false;

  /// Everything as it happens, in order, for toasts and the board.
  Stream<RoomUpdate> get updates => _updates.stream;

  Services get _services => ref.read(servicesProvider);
  RoomLine get _line => ref.read(roomLineProvider(code));

  @override
  RoomView build() {
    final services = ref.watch(servicesProvider);
    final line = ref.watch(roomLineProvider(code));
    final id = ref.watch(accountProvider.select((account) => account?.id));
    if (id == null) return const RoomView();
    final channel = _channel = line.channels.open(
      code,
      userId: id,
      name: ref.read(accountProvider)?.name ?? '',
    );
    final updates = channel.updates.listen(_onUpdate);
    ref
      ..listen(
        isVisibleProvider,
        (_, isVisible) => channel.setVisible(visible: isVisible),
      )
      ..onDispose(() {
        unawaited(updates.cancel());
        services.online.tell(const Doing(DoingWhat.menu));
      });
    return const RoomView();
  }

  void _onUpdate(RoomUpdate update) {
    switch (update) {
      case RoomChanged(:final snapshot):
        _onChanged(snapshot);
      case RoomUnreachable(:final failure):
        state = RoomView(snapshot: state.snapshot, failure: failure);
      case RoomGone():
        unawaited(_onGone());
      case RoomHappened(:final event) when event.kind == 'kick':
        _wasRemoved |= event.userId == _userId;
      default:
    }
    _updates.add(update);
  }

  String? get _userId => ref.read(accountProvider)?.id;

  void _onChanged(RoomSnapshot snapshot) {
    final room = snapshot.room;
    final Room(:status, :game, :isPublic) = room;
    final isPlaying = snapshot.player(_userId ?? '') != null;
    // A lobby is only for those in it. Before a tournament's match everyone in
    // the tournament may wait to watch.
    if (!isPlaying && status == RoomStatus.lobby && room.matchId == null) {
      return unawaited(_onGone());
    }
    state = RoomView(snapshot: snapshot);
    if (_line.isNearby) return;
    _services.online.tell(
      Doing(
        switch (status) {
          _ when !isPlaying => DoingWhat.watch,
          RoomStatus.lobby when room.kind != RoomKind.casual =>
            DoingWhat.search,
          RoomStatus.lobby => DoingWhat.lobby,
          RoomStatus.playing => DoingWhat.play,
          RoomStatus.finished => DoingWhat.room,
        },
        game: game,
        isPublic: isPublic && status == RoomStatus.lobby,
      ),
    );
  }

  Future<void> _onGone() async {
    if (state.end != null) return;
    final last = state.snapshot?.room.status;
    if (last != null) {
      return _end(
        _wasRemoved
            ? RoomEnd.removed
            : last == RoomStatus.finished
            ? RoomEnd.closedAfterGame
            : RoomEnd.closed,
      );
    }
    final preview = await _line.rooms.preview(code);
    if (!ref.mounted) return;
    _end(switch (preview) {
      Ok(value: RoomPreview(joined: false)) => RoomEnd.notJoined,
      _ => RoomEnd.notFound,
    });
  }

  void _end(RoomEnd end) =>
      state = RoomView(snapshot: state.snapshot, end: end);

  Future<void> refresh() => _channel?.refresh() ?? Future.value();

  void send(RoomSignal signal) => _channel?.send(signal);

  /// Asks the server for something about this room, then reads the room
  /// again, so what comes after sees the change.
  Future<Result<T>> ask<T>(
    Future<Result<T>> Function(RoomsRepository rooms, String roomId) action,
  ) async {
    final id = state.snapshot?.room.id;
    if (id == null) return const Err(NetworkFailure());
    final result = await action(_line.rooms, id);
    if (result.isOk && ref.mounted) await refresh();
    return result;
  }

  /// [ask] for a choice that shows before the server has it.
  Future<bool> choose<T>(
    RoomChoice<T> what,
    T value,
    Future<Result<Object?>> Function(RoomsRepository rooms, String roomId) save,
  ) => ref
      .read(instantProvider.notifier)
      .change((code, what), value, () => ask(save));

  /// Leaves, or as the host [close]s it for everyone.
  Future<Result<void>> leave({bool close = false}) async {
    final id = state.snapshot?.room.id;
    if (id == null) return const Ok(null);
    final result = close
        ? await _line.rooms.close(id)
        : await _line.rooms.leave(id);
    if (result.isOk && ref.mounted) {
      if (close) send(const RoomSignal.closed());
      _end(RoomEnd.left);
    }
    return result;
  }
}

/// What a host changes in the lobby, for [RoomSession.choose].
final class RoomChoice<T> {
  const RoomChoice._(this._name);

  static const isPublic = RoomChoice<bool>._('public');
  static const rules = RoomChoice<GameRules>._('rules');
  static const stake = RoomChoice<int>._('stake');

  /// Players who are being taken out.
  static const removed = RoomChoice<Set<String>>._('removed');

  /// Everyone's place in a team game.
  static const seats = RoomChoice<Map<String, int>>._('seats');

  final String _name;

  @override
  String toString() => _name;
}

/// The lobby with the host's newest choices in it, saved or not. Null while
/// the room isn't in its lobby.
final lobbyProvider = Provider.autoDispose.family<Lobby?, String>((ref, code) {
  final snapshot = ref.watch(roomProvider(code)).snapshot;
  final userId = ref.watch(accountProvider.select((account) => account?.id));
  if (snapshot == null || userId == null) return null;
  if (snapshot.room.status != RoomStatus.lobby) return null;
  T newest<T>(RoomChoice<T> what, T saved) =>
      ref.watch(instantProvider.of((code, what), saved));
  final room = snapshot.room;
  final removed = newest(RoomChoice.removed, const <String>{});
  final seats = newest(RoomChoice.seats, const <String, int>{});
  return Lobby(
    snapshot.copyWith(
      room: room.copyWith(
        isPublic: newest(RoomChoice.isPublic, room.isPublic),
        rules: newest(RoomChoice.rules, room.rules),
        stake: newest(RoomChoice.stake, room.stake),
      ),
      players: [
        for (final player in snapshot.players)
          if (!removed.contains(player.userId))
            player.copyWith(seat: seats[player.userId] ?? player.seat),
      ]..sort((a, b) => a.seat - b.seat),
    ),
    userId: userId,
    bots: ref.watch(botsProvider).value ?? const RoomBots(),
  );
});
