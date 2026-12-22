import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/silenced.dart';
import 'package:game_night/app/talking.dart';
import 'package:game_night/features/room/room_line.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_voice/gn_voice.dart';

/// A room's voice as this player sees it, in it or not.
@immutable
final class RoomVoice {
  const RoomVoice({this.call, this.end, this.others = 0});

  /// Null while they aren't in it.
  final VoiceState? call;

  /// Why it ended the last time.
  final VoiceEnd? end;

  /// How many are talking without them.
  final int others;

  bool get isIn => call?.phase == VoicePhase.on;
}

/// Who may talk in a room: its players, and at a tournament's match everyone
/// who watches. Friends who watch a game don't hear it.
final hasVoiceProvider = Provider.autoDispose.family<bool, String>((ref, code) {
  return ref.watch(isPlayerProvider(code)) ||
      ref.watch(
        roomProvider(code)
            .select((room) => room.snapshot?.room.matchId != null),
      );
});

/// Lasts from the lobby to the results, for as long as the room's screen.
final voiceProvider = NotifierProvider.autoDispose
    .family<VoiceSession, RoomVoice, String>(VoiceSession.new);

final class VoiceSession extends Notifier<RoomVoice> {
  VoiceSession(this.code);

  final String code;

  /// Without a word for this long, someone isn't in voice any more.
  static const _gone = Duration(seconds: 15);

  final _heard = <String, Timer>{};
  VoiceCall? _call;
  StreamSubscription<VoiceState>? _changes;

  @override
  RoomVoice build() {
    final room = ref.watch(roomProvider(code).notifier);
    final updates = room.updates.listen(_onUpdate);
    final network = ref
        .watch(servicesProvider)
        .connectivity
        .watch()
        .listen((isOnline) => isOnline ? _call?.networkChanged() : null);
    final talking = ref.read(talkingProvider.notifier);
    ref
      ..listen(silencedProvider, (_, silenced) => _call?.silence(silenced))
      ..listen(
        isVisibleProvider,
        (_, isVisible) => isVisible ? _call?.resync() : null,
      )
      ..listen(roomProvider(code).select((room) => room.end), (_, end) {
        if (end != null) leave();
      })
      ..onDispose(() {
        unawaited(updates.cancel());
        unawaited(network.cancel());
        unawaited(_changes?.cancel());
        for (final timer in _heard.values) {
          timer.cancel();
        }
        _call?.leave();
        // A provider can't change while another goes.
        unawaited(
          Future.microtask(() {
            if (talking.ref.mounted) talking.show(const {});
          }),
        );
      });
    return const RoomVoice();
  }

  void _onUpdate(RoomUpdate update) {
    switch (update) {
      case RoomSignalled(signal: VoiceSignal(:final data)):
        _call?.receive(data);
        if (_call == null) _onHeard(data);
      default:
    }
  }

  /// Others say "still here" every few seconds, which is how someone who isn't
  /// in voice knows that it goes on.
  void _onHeard(Map<String, Object?> data) {
    final from = data['from'];
    if (from is! String) return;
    _heard.remove(from)?.cancel();
    if (data['t'] != 'bye') {
      _heard[from] = Timer(_gone, () {
        _heard.remove(from);
        _countOthers();
      });
    }
    _countOthers();
  }

  void _countOthers() {
    if (_call != null || state.others == _heard.length) return;
    state = RoomVoice(end: state.end, others: _heard.length);
  }

  void join() {
    final me = ref.read(accountProvider);
    if (me == null || _call != null) return;
    final services = ref.read(servicesProvider);
    final room = ref.read(roomProvider(code).notifier);
    final isNearby = ref.read(roomLineProvider(code)).isNearby;
    ref.read(buzzProvider)(BuzzKind.light);
    final call = _call = VoiceCall(
      me: me.id,
      name: me.name,
      phone: services.voicePhone,
      send: (message) => room.send(RoomSignal.voice(message)),
      // On one Wi-Fi phones find each other, and there may be no internet.
      servers: () async => isNearby
          ? const []
          : (await services.voiceServers.all()).valueOrNull ?? const [],
      clock: services.clock,
    )..silence(ref.read(silencedProvider));
    _changes = call.states.listen(_onCall);
    state = RoomVoice(call: call.state);
    unawaited(call.join());
  }

  void _onCall(VoiceState call) {
    final isOver = call.phase == VoicePhase.over;
    if (isOver) {
      unawaited(_changes?.cancel());
      _call = null;
    }
    final me = ref.read(accountProvider)?.id;
    ref.read(talkingProvider.notifier).show({
      if (!isOver) ...[
        if (call.isTalking) ?me,
        for (final person in call.people)
          if (person.isTalking) person.id,
      ],
    });
    state = isOver ? RoomVoice(end: call.end) : RoomVoice(call: call);
  }

  void leave() => _call?.leave();

  void toggleMic() {
    ref.read(buzzProvider)(BuzzKind.light);
    _call?.setMuted(isMuted: !(state.call?.isMuted ?? true));
  }

  void toggleSpeaker() => _call?.setDeaf(isDeaf: !(state.call?.isDeaf ?? true));
}
