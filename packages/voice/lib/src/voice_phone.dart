import 'package:gn_domain/gn_domain.dart';

/// What voice needs from the phone: its microphone, and sound to and from
/// others.
abstract interface class VoicePhone {
  /// Throws a [MicProblem] when there is none to use.
  Future<VoiceMic> openMic();

  /// A way to one other phone. It is there at once and connects by itself
  /// after an offer and an answer. Without [servers] it only finds phones on
  /// the same network.
  VoiceLink connect(List<VoiceServer> servers);

  /// Voice begins or is over, so the phone plays it like a call or no longer.
  Future<void> setInCall({required bool isOn});
}

enum MicProblem implements Exception {
  /// The player, or the phone, said no.
  refused,
  missing,

  /// Something else has it, or it never started.
  failed,
}

/// The open microphone.
abstract interface class VoiceMic {
  /// Off sends silence, and keeps the microphone ready.
  void setOn({required bool isOn});

  /// The phone took it away, such as for a call.
  Future<void> get lost;
  Future<void> close();
}

enum LinkState { fresh, connecting, connected, disconnected, failed }

/// Sound to and from one other phone. The maps are WebRTC's own descriptions,
/// as the web app sends them too.
abstract interface class VoiceLink {
  LinkState get state;
  Stream<LinkState> get states;

  /// Ways to reach this phone, for the other one.
  Stream<Map<String, Object?>> get candidates;

  /// Asks the other phone to connect. To [restart] looks for a new way there.
  Future<Map<String, Object?>> offer({bool restart = false});

  /// Takes the other phone's offer and gives the answer to it.
  Future<Map<String, Object?>> answer(Map<String, Object?> offer);
  Future<void> accept(Map<String, Object?> answer);
  Future<void> addCandidate(Map<String, Object?> candidate);

  /// Sends this microphone, or nothing.
  void send(VoiceMic? mic);

  /// Whether the other phone's sound is played here.
  void setHeard({required bool isOn});

  /// From now on, and after the next restart.
  void useServers(List<VoiceServer> servers);

  /// How loud each side is now, from 0 to 1.
  Future<({double mine, double theirs})> levels();
  Future<void> close();
}
