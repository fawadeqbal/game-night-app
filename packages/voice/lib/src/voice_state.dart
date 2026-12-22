import 'package:collection/collection.dart';
import 'package:gn_voice/src/voice_phone.dart';
import 'package:meta/meta.dart';

enum VoicePhase { joining, on, over }

/// Why voice ended.
enum VoiceEnd {
  left,

  /// As many are in it as can be.
  full,

  /// The same player joined on another phone.
  elsewhere,
}

enum VoiceReach { connecting, reconnecting, connected }

/// Someone else in voice.
@immutable
final class VoicePerson {
  const VoicePerson({
    required this.id,
    required this.name,
    required this.isMuted,
    required this.reach,
    this.isTalking = false,
  });

  final String id;
  final String name;
  final bool isMuted;
  final VoiceReach reach;
  final bool isTalking;

  @override
  bool operator ==(Object other) =>
      other is VoicePerson &&
      other.id == id &&
      other.name == name &&
      other.isMuted == isMuted &&
      other.reach == reach &&
      other.isTalking == isTalking;

  @override
  int get hashCode => Object.hash(id, name, isMuted, reach, isTalking);
}

/// Voice as a screen shows it.
@immutable
final class VoiceState {
  const VoiceState({
    this.phase = VoicePhase.joining,
    this.isMuted = false,
    this.isDeaf = false,
    this.isTalking = false,
    this.micProblem,
    this.people = const [],
    this.end,
  });

  final VoicePhase phase;
  final bool isMuted;

  /// The others aren't played.
  final bool isDeaf;
  final bool isTalking;

  /// Set while the player can listen but not talk.
  final MicProblem? micProblem;
  final List<VoicePerson> people;

  /// Set when [phase] is over.
  final VoiceEnd? end;

  static const _same = ListEquality<VoicePerson>();

  @override
  bool operator ==(Object other) =>
      other is VoiceState &&
      other.phase == phase &&
      other.isMuted == isMuted &&
      other.isDeaf == isDeaf &&
      other.isTalking == isTalking &&
      other.micProblem == micProblem &&
      other.end == end &&
      _same.equals(other.people, people);

  @override
  int get hashCode => Object.hash(
    phase,
    isMuted,
    isDeaf,
    isTalking,
    micProblem,
    end,
    _same.hash(people),
  );
}
