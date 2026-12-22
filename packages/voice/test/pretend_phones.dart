import 'dart:async';

import 'package:clock/clock.dart' as fake;
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_voice/gn_voice.dart';

/// The time of a fakeAsync zone.
final class ZoneClock implements Clock {
  const ZoneClock();

  @override
  DateTime now() => fake.clock.now();
}

/// A room full of phones whose messages arrive a moment later.
final class PretendRoom {
  final phones = <String, PretendPhone>{};
  final calls = <String, VoiceCall>{};

  /// Everything said, as `ali hello` or `ali offer sara`.
  final said = <String>[];

  /// Whose messages get lost.
  final cutOff = <String>{};

  VoiceCall join(
    String id, {
    List<VoiceServer> servers = const [],
    MicProblem? mic,
  }) {
    final phone = phones[id] = PretendPhone(this, id)..micProblem = mic;
    late final VoiceCall call;
    call = VoiceCall(
      me: id,
      name: id.toUpperCase(),
      phone: phone,
      servers: () async => servers,
      clock: const ZoneClock(),
      send: (message) {
        said.add([id, message['t'], ?message['to']].join(' '));
        if (cutOff.contains(id)) return;
        for (final other in {...calls.values, call}) {
          if (identical(other, call) || cutOff.contains(other.me)) continue;
          Timer(const Duration(milliseconds: 40), () => other.receive(message));
        }
      },
    );
    calls['$id ${calls.length}'] = call;
    unawaited(call.join());
    return call;
  }
}

final class PretendPhone implements VoicePhone {
  PretendPhone(this.room, this.id);

  final PretendRoom room;
  final String id;
  MicProblem? micProblem;
  PretendMic? mic;
  bool isInCall = false;
  final links = <PretendLink>[];

  /// No connection from here comes about.
  bool isWalled = false;

  @override
  Future<VoiceMic> openMic() async {
    if (micProblem case final problem?) throw problem;
    return mic = PretendMic();
  }

  @override
  VoiceLink connect(List<VoiceServer> servers) {
    final link = PretendLink(this)..servers = servers;
    links.add(link);
    return link;
  }

  @override
  Future<void> setInCall({required bool isOn}) async => isInCall = isOn;
}

final class PretendMic implements VoiceMic {
  bool isOn = false;
  bool isClosed = false;
  final taken = Completer<void>();

  @override
  void setOn({required bool isOn}) => this.isOn = isOn;

  @override
  Future<void> get lost => taken.future;

  @override
  Future<void> close() async => isClosed = true;
}

/// Connects once it has both an answer and a way there, unless its phone is
/// behind a wall.
final class PretendLink implements VoiceLink {
  PretendLink(this.phone);

  final PretendPhone phone;
  final _states = StreamController<LinkState>.broadcast();
  final _candidates = StreamController<Map<String, Object?>>.broadcast();
  List<VoiceServer> servers = const [];
  VoiceMic? sent;
  bool isHeard = true;
  bool isClosed = false;
  int offers = 0;
  int ways = 0;
  bool _isAgreed = false;
  ({double mine, double theirs}) loudness = (mine: 0, theirs: 0);

  @override
  LinkState state = LinkState.fresh;

  @override
  Stream<LinkState> get states => _states.stream;

  @override
  Stream<Map<String, Object?>> get candidates => _candidates.stream;

  void become(LinkState next) {
    if (isClosed || state == next) return;
    state = next;
    _states.add(next);
  }

  void _agree() {
    _isAgreed = true;
    become(LinkState.connecting);
    _candidates.add({'candidate': 'here'});
    _tryIt();
  }

  void _tryIt() {
    if (_isAgreed && ways > 0 && !phone.isWalled) become(LinkState.connected);
  }

  @override
  Future<Map<String, Object?>> offer({bool restart = false}) async {
    offers += 1;
    return {'type': 'offer', 'sdp': '${phone.id} $offers'};
  }

  @override
  Future<Map<String, Object?>> answer(Map<String, Object?> offer) async {
    if (offer['type'] != 'offer') throw ArgumentError.value(offer);
    _agree();
    return {'type': 'answer', 'sdp': phone.id};
  }

  @override
  Future<void> accept(Map<String, Object?> answer) async => _agree();

  @override
  Future<void> addCandidate(Map<String, Object?> candidate) async {
    if (!_isAgreed) throw StateError('No description yet');
    ways += 1;
    _tryIt();
  }

  @override
  void send(VoiceMic? mic) => sent = mic;

  @override
  void setHeard({required bool isOn}) => isHeard = isOn;

  @override
  void useServers(List<VoiceServer> servers) => this.servers = servers;

  @override
  Future<({double mine, double theirs})> levels() async => loudness;

  @override
  Future<void> close() async => isClosed = true;
}
