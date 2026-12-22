import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/silenced.dart';
import 'package:game_night/features/safety/safety_sheet.dart';
import 'package:game_night/features/talk/talk_strip.dart';
import 'package:game_night/features/voice/voice_session.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_voice/gn_voice.dart';

/// Everyone in voice, and the speaker. A tap on a player leads to muting them
/// on this phone.
Future<void> showVoiceSheet(BuildContext context, String code) =>
    showGameSheet(context, builder: (_) => _VoiceSheet(context, code));

class _VoiceSheet extends ConsumerWidget {
  const _VoiceSheet(this.page, this.code);

  /// Where the next sheet opens from.
  final BuildContext page;
  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void close() => Navigator.of(context).pop();
    ref.listen(voiceProvider(code).select((voice) => voice.isIn), (_, isIn) {
      if (!isIn) close();
    });
    final call = ref.watch(voiceProvider(code)).call;
    if (call == null) return const SizedBox.shrink();
    final words = AppLocalizations.of(context);
    final session = ref.read(voiceProvider(code).notifier);
    final silenced = ref.watch(silencedProvider);
    final me = ref.watch(accountProvider);
    Widget mic({required bool isMuted}) => GameIcon(
      isMuted ? GameIcons.micoff : GameIcons.mic,
      size: 20,
      color: GameColors.of(context).muted,
    );
    return GameSheet(
      title: words.voiceTitle,
      onClose: close,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          if (me != null)
            PlayerRow(
              avatar: RoomAvatar(code, userId: me.id, name: me.name, size: 36),
              name: words.nameYou(me.name),
              detail: call.micProblem != null
                  ? words.voiceListening
                  : call.isMuted
                  ? words.voiceMicOff
                  : words.voiceMicOn,
              trailing: mic(isMuted: call.isMuted),
            ),
          for (final person in call.people)
            PlayerRow(
              key: ValueKey(person.id),
              avatar: RoomAvatar(
                code,
                userId: person.id,
                name: person.name,
                size: 36,
              ),
              name: person.name,
              detail: switch (person) {
                _ when silenced.contains(person.id) => words.voiceHushed,
                VoicePerson(reach: VoiceReach.connecting) =>
                  words.voiceConnecting,
                VoicePerson(reach: VoiceReach.reconnecting) =>
                  words.voiceReconnecting,
                VoicePerson(isMuted: true) => words.voiceMicOff,
                _ => words.voiceMicOn,
              },
              trailing: mic(isMuted: person.isMuted),
              onOpen: () {
                close();
                unawaited(
                  showSafetySheet(
                    page,
                    userId: person.id,
                    name: person.name,
                    roomCode: code,
                  ),
                );
              },
            ),
          const SizedBox(height: Space.x2),
          MenuSwitch(
            icon: call.isDeaf ? GameIcons.spkoff : GameIcons.spk,
            label: call.isDeaf ? words.voiceSpeakerOff : words.voiceSpeakerOn,
            isOn: !call.isDeaf,
            onPressed: session.toggleSpeaker,
          ),
          GameButton(
            label: words.voiceLeave,
            kind: GameButtonKind.danger,
            fullWidth: true,
            onPressed: session.leave,
          ),
        ],
      ),
    );
  }
}
