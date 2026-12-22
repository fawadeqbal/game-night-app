import 'dart:async';

import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_voice/gn_voice.dart';

/// A phone whose connections work at once.
final class FakeVoicePhone implements VoicePhone, VoiceServersRepository {
  /// Why there is no microphone.
  MicProblem? problem;

  /// Waits for the player to allow it.
  Completer<void>? asking;
  bool isInCall = false;
  final links = <FakeVoiceLink>[];
  FakeMic? mic;

  @override
  Future<Result<List<VoiceServer>>> all() async => const Ok([]);

  @override
  Future<VoiceMic> openMic() async {
    await asking?.future;
    if (problem case final problem?) throw problem;
    return mic = FakeMic();
  }

  @override
  VoiceLink connect(List<VoiceServer> servers) {
    final link = FakeVoiceLink();
    links.add(link);
    return link;
  }

  @override
  Future<void> setInCall({required bool isOn}) async => isInCall = isOn;
}

final class FakeMic implements VoiceMic {
  bool isOn = false;
  bool isClosed = false;

  @override
  void setOn({required bool isOn}) => this.isOn = isOn;

  @override
  Future<void> get lost => Completer<void>().future;

  @override
  Future<void> close() async => isClosed = true;
}

final class FakeVoiceLink implements VoiceLink {
  bool isHeard = true;
  bool isClosed = false;
  ({double mine, double theirs}) loudness = (mine: 0, theirs: 0);

  @override
  LinkState state = LinkState.connected;

  @override
  Stream<LinkState> get states => const Stream.empty();

  @override
  Stream<Map<String, Object?>> get candidates => const Stream.empty();

  @override
  Future<Map<String, Object?>> offer({bool restart = false}) async => const {};

  @override
  Future<Map<String, Object?>> answer(Map<String, Object?> offer) async =>
      const {};

  @override
  Future<void> accept(Map<String, Object?> answer) async {}

  @override
  Future<void> addCandidate(Map<String, Object?> candidate) async {}

  @override
  void send(VoiceMic? mic) {}

  @override
  void setHeard({required bool isOn}) => isHeard = isOn;

  @override
  void useServers(List<VoiceServer> servers) {}

  @override
  Future<({double mine, double theirs})> levels() async => loudness;

  @override
  Future<void> close() async => isClosed = true;
}
