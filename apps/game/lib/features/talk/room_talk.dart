import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/silenced.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/room/room_line.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// Something someone sent, shown for a moment in the room's strip.
@immutable
final class Pop {
  const Pop({
    required this.id,
    required this.name,
    required this.body,
    this.kind = SaidKind.emoji,
    this.userId,
    this.isMine = false,
    this.isLeaving = false,
  });

  final int id;

  /// Null for someone watching.
  final String? userId;
  final String name;
  final SaidKind kind;

  /// The text, the emoji, or the id of the emote or sticker.
  final String body;
  final bool isMine;

  /// On its way out.
  final bool isLeaving;

  Pop get leaving => Pop(
    id: id,
    userId: userId,
    name: name,
    kind: kind,
    body: body,
    isMine: isMine,
    isLeaving: true,
  );
}

enum SaidKind { emoji, emote, sticker, text }

/// What is said in a room, as its screens show it.
@immutable
final class RoomTalk {
  const RoomTalk({
    this.messages = const [],
    this.sending = const [],
    this.pops = const [],
    this.unread = 0,
  });

  /// Oldest first.
  final List<RoomMessage> messages;

  /// This player's own, on their way to the server.
  final List<RoomMessage> sending;
  final List<Pop> pops;
  final int unread;

  RoomTalk copyWith({
    List<RoomMessage>? messages,
    List<RoomMessage>? sending,
    List<Pop>? pops,
    int? unread,
  }) => RoomTalk(
    messages: messages ?? this.messages,
    sending: sending ?? this.sending,
    pops: pops ?? this.pops,
    unread: unread ?? this.unread,
  );
}

/// What players can send with one tap.
final emoteListProvider = StreamProvider<List<QuickEmote>>((ref) {
  ref.watch(accountProvider.select((account) => account?.id));
  return ref
      .watch(servicesProvider)
      .config
      .emotes()
      .watch()
      .map((copy) => copy?.value ?? QuickEmote.builtIn);
});

/// The chat and the emotes of the room with a code, for as long as the room
/// is open.
final talkProvider = NotifierProvider.autoDispose
    .family<TalkSession, RoomTalk, String>(TalkSession.new);

final class TalkSession extends Notifier<RoomTalk> {
  TalkSession(this.code);

  final String code;

  static const _most = 120;
  static const _mostPops = 3;
  static const _popTime = Duration(milliseconds: 2600);
  static const _textTime = Duration(milliseconds: 4200);
  static const _leaveTime = Duration(milliseconds: 260);

  /// A changed app can't fill the screen: one emote of a player at a time.
  static const _quiet = Duration(milliseconds: 1500);

  final _timers = <Timer>{};
  final _lastEmote = <String, DateTime>{};
  bool _isOpen = false;
  int _lastId = 0;

  Account? get _me => ref.read(accountProvider);
  Clock get _clock => ref.read(servicesProvider).clock;
  RoomSession get _room => ref.read(roomProvider(code).notifier);

  @override
  RoomTalk build() {
    final updates = ref
        .watch(roomProvider(code).notifier)
        .updates
        .listen(_onUpdate);
    ref
      ..listen(emoteListProvider, (_, _) {})
      ..listen(silencedProvider, (_, _) {})
      ..onDispose(() {
        unawaited(updates.cancel());
        for (final timer in _timers) {
          timer.cancel();
        }
      });
    return const RoomTalk();
  }

  void _onUpdate(RoomUpdate update) {
    switch (update) {
      case RoomSaid(:final message, :final old):
        _onSaid(message, isOld: old);
      case RoomSignalled(:final EmoteSignal signal):
        _onEmote(signal);
      case RoomSignalled(signal: CheerSignal(:final emoji, :final name))
          when ChatRules.cheers.contains(emoji) && _showsEmotes:
        _pop(SaidKind.emoji, emoji, name: name);
      default:
    }
  }

  bool get _showsEmotes => ref.read(emotesProvider);

  bool _isSilenced(String userId) =>
      ref.read(silencedProvider).contains(userId);

  void _onSaid(RoomMessage message, {required bool isOld}) {
    if (state.messages.any((known) => known.id == message.id)) return;
    final isMine = message.userId == _me?.id;
    // Kept, so it is there when they are unmuted, but never brought up.
    final isQuiet = isOld || _isSilenced(message.userId);
    final messages = [...state.messages, message];
    state = state.copyWith(
      messages: messages.length > _most
          ? messages.sublist(messages.length - _most)
          : messages,
      sending: isMine ? _without(message) : null,
      unread: isMine || isQuiet || _isOpen ? null : state.unread + 1,
    );
    if (isMine || isQuiet) return;
    final RoomMessage(:kind, :body, :userId, :name) = message;
    switch (kind) {
      case RoomMessageKind.text when _isOpen:
        return;
      case RoomMessageKind.text:
        _pop(SaidKind.text, body, userId: userId, name: name);
      case _ when !_showsEmotes:
        return;
      case RoomMessageKind.emote:
        _pop(SaidKind.emoji, body, userId: userId, name: name);
      case RoomMessageKind.sticker:
        _pop(SaidKind.sticker, body, userId: userId, name: name);
    }
  }

  /// The first of those being sent that says the same.
  List<RoomMessage> _without(RoomMessage message) {
    final sending = [...state.sending];
    final at = sending.indexWhere(
      (own) => own.kind == message.kind && own.body == message.body,
    );
    if (at >= 0) sending.removeAt(at);
    return sending;
  }

  /// Only from someone in the room, and only what everyone knows.
  void _onEmote(EmoteSignal signal) {
    final EmoteSignal(:emoteId, :userId) = signal;
    final player = ref.read(roomProvider(code)).snapshot?.player(userId);
    if (player == null || userId == _me?.id || !_showsEmotes) return;
    if (emoteOf(emoteId) == null || _isSilenced(userId)) return;
    final now = _clock.now();
    final last = _lastEmote[userId];
    if (last != null && now.difference(last) < _quiet) return;
    _lastEmote[userId] = now;
    _pop(SaidKind.emote, emoteId, userId: userId, name: player.name);
  }

  List<QuickEmote> get _emotes =>
      ref.read(emoteListProvider).value ?? QuickEmote.builtIn;

  QuickEmote? emoteOf(String id) => [
    ..._emotes,
    ...QuickEmote.builtIn,
  ].where((emote) => emote.id == id).firstOrNull;

  /// Shows it here and on the others' phones. False when the last one was
  /// just now.
  bool sendEmote(QuickEmote emote) {
    final me = _me;
    if (me == null) return false;
    final now = _clock.now();
    final last = _lastEmote[me.id];
    if (last != null && now.difference(last) < ChatRules.emotePause) {
      return false;
    }
    _lastEmote[me.id] = now;
    ref.read(cueProvider)(Cue.send);
    _pop(SaidKind.emote, emote.id, userId: me.id, name: me.name);
    _room.send(
      RoomSignal.emote(emoteId: emote.id, userId: me.id, name: me.name),
    );
    return true;
  }

  /// Applause from someone watching, there and on the others' phones. Quicker
  /// than anyone can follow is left out.
  void cheer(String emoji) {
    final me = _me;
    if (me == null) return;
    final now = _clock.now();
    final last = _lastEmote[me.id];
    if (last != null && now.difference(last) < ChatRules.cheerPause) return;
    _lastEmote[me.id] = now;
    ref.read(cueProvider)(Cue.send);
    _pop(SaidKind.emoji, emoji, userId: me.id, name: me.name);
    _room.send(RoomSignal.cheer(emoji: emoji, name: me.name));
  }

  /// The message is there at once, and goes again with a word about why when
  /// the server didn't take it.
  Future<bool> say(RoomMessageKind kind, String body) async {
    final me = _me;
    final roomId = ref.read(roomProvider(code)).snapshot?.room.id;
    if (me == null || roomId == null) return false;
    final own = RoomMessage(
      id: --_lastId,
      userId: me.id,
      name: me.name,
      kind: kind,
      body: body,
      at: _clock.now(),
    );
    state = state.copyWith(sending: [...state.sending, own]);
    if (kind != RoomMessageKind.text) {
      _pop(
        kind == RoomMessageKind.emote ? SaidKind.emoji : SaidKind.sticker,
        body,
        userId: me.id,
        name: me.name,
      );
    }
    ref.read(cueProvider)(Cue.send);
    final result = await ref
        .read(roomLineProvider(code))
        .rooms
        .say(roomId, kind, body);
    if (!ref.mounted) return result.isOk;
    if (result case Err(:final failure)) {
      state = state.copyWith(
        sending: [
          for (final other in state.sending)
            if (other.id != own.id) other,
        ],
      );
      ref.read(toastsProvider.notifier).showFailure(failure);
    }
    return result.isOk;
  }

  /// The chat is on the screen, or no longer.
  void setOpen({required bool isOpen}) {
    _isOpen = isOpen;
    if (isOpen && state.unread > 0) state = state.copyWith(unread: 0);
  }

  void _pop(
    SaidKind kind,
    String body, {
    required String name,
    String? userId,
  }) {
    final pop = Pop(
      id: ++_lastPop,
      userId: userId,
      name: name,
      kind: kind,
      body: body,
      isMine: userId != null && userId == _me?.id,
    );
    final pops = [...state.pops, pop];
    state = state.copyWith(
      pops: pops.length > _mostPops ? pops.sublist(1) : pops,
    );
    _after(kind == SaidKind.text ? _textTime : _popTime, () {
      state = state.copyWith(
        pops: [
          for (final other in state.pops)
            other.id == pop.id ? other.leaving : other,
        ],
      );
      _after(_leaveTime, () {
        state = state.copyWith(
          pops: [
            for (final other in state.pops)
              if (other.id != pop.id) other,
          ],
        );
      });
    });
  }

  int _lastPop = 0;

  void _after(Duration time, VoidCallback then) {
    late final Timer timer;
    timer = Timer(time, () {
      _timers.remove(timer);
      then();
    });
    _timers.add(timer);
  }
}
