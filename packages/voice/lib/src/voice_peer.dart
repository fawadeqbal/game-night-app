import 'dart:async';

import 'package:gn_voice/src/voice_phone.dart';
import 'package:gn_voice/src/voice_state.dart';

typedef Candidate = Map<String, Object?>;

/// The connection to one other person in voice.
final class VoicePeer {
  VoicePeer({
    required this.link,
    required this.session,
    required this.since,
    required this.name,
    required this.number,
    required DateTime now,
  }) : heardAt = now,
       changedAt = now;

  final VoiceLink link;

  /// Theirs. They get another each time they join.
  final String session;

  /// When they joined, in milliseconds.
  final int since;
  String name;
  bool isMuted = false;

  /// Which connection between the two this is. The one who makes the offers
  /// counts, so messages for an older connection can be told apart.
  int number;

  /// When they last sent anything.
  DateTime heardAt;

  /// When [link] last changed.
  DateTime changedAt;
  DateTime? fixedAt;
  int tries = 0;
  bool isOffering = false;

  /// The other side's description is in, so candidates can go in too.
  bool isDescribed = false;

  /// Its offer waits for an answer.
  bool isWaiting = false;

  static const _mostKept = 60;
  final _kept = <(int, Candidate)>[];

  final _listeners = <StreamSubscription<Object?>>[];
  DateTime? lastLoud;

  void listen<T>(Stream<T> stream, void Function(T) onData) =>
      _listeners.add(stream.listen(onData));

  VoiceReach get reach => switch (link.state) {
    LinkState.connected => VoiceReach.connected,
    LinkState.disconnected || LinkState.failed => VoiceReach.reconnecting,
    _ => tries > 0 ? VoiceReach.reconnecting : VoiceReach.connecting,
  };

  /// One that can't go in yet: its connection has no description so far, or
  /// comes only with their next offer.
  void keep(int number, Candidate candidate) {
    if (_kept.length < _mostKept) _kept.add((number, candidate));
  }

  /// Puts in those kept for the connection as it is now.
  Future<void> addKept() async {
    final now = [
      for (final (number, candidate) in _kept)
        if (number == this.number) candidate,
    ];
    _kept.removeWhere((kept) => kept.$1 <= number);
    for (final candidate in now) {
      await add(candidate);
    }
  }

  /// One that doesn't fit is no loss: there are others.
  Future<void> add(Candidate candidate) async {
    try {
      await link.addCandidate(candidate);
    } on Object {
      return;
    }
  }

  /// What stays when the connection is built again.
  void takeOver(VoicePeer old) {
    isMuted = old.isMuted;
    heardAt = old.heardAt;
    tries = old.tries;
    _kept.addAll(old._kept);
  }

  void close() {
    for (final listener in _listeners) {
      unawaited(listener.cancel());
    }
    unawaited(link.close());
  }
}
