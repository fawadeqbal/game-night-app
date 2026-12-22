import 'package:game_night/features/voice/voice_session.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_voice/gn_voice.dart';

extension VoiceWords on AppLocalizations {
  /// What a player should hear about when voice changed, if anything.
  String? voiceNews(RoomVoice? before, RoomVoice now) {
    final call = now.call;
    final last = before?.call;
    if (call == null) {
      if (last == null) return null;
      return switch (now.end) {
        VoiceEnd.full => voiceFull('${VoiceCall.mostPeople}'),
        VoiceEnd.elsewhere => voiceElsewhere,
        VoiceEnd.left when last.phase == VoicePhase.on => voiceLeft,
        _ => null,
      };
    }
    if (call.phase != VoicePhase.on) return null;
    final isNew = last?.phase != VoicePhase.on;
    final problem = call.micProblem;
    if (!isNew && problem == last?.micProblem) return null;
    return switch (problem) {
      MicProblem.refused => voiceRefused,
      MicProblem.missing => voiceNoMic,
      MicProblem.failed => isNew ? voiceMicFailed : voiceMicLost,
      null => isNew ? voiceIn : null,
    };
  }
}
