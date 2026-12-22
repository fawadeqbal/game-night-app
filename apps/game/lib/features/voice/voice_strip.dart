import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/room/room_line.dart';
import 'package:game_night/features/talk/talk_strip.dart';
import 'package:game_night/features/voice/voice_session.dart';
import 'package:game_night/features/voice/voice_sheet.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_voice/gn_voice.dart';

/// Voice in the room's strip: a button to join, and then who is in it, the
/// microphone and the way out.
class VoiceStrip extends ConsumerWidget {
  const VoiceStrip(this.code, {this.showLabel = true, super.key});

  final String code;

  /// Off where the strip has much else on it.
  final bool showLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(hasVoiceProvider(code))) return const SizedBox.shrink();
    final words = AppLocalizations.of(context);
    // Who is talking shows on the faces themselves.
    final voice = ref.watch(voiceProvider(code));
    final session = ref.read(voiceProvider(code).notifier);
    final call = voice.call;
    if (call == null) {
      return RoomStripButton(
        icon: GameIcons.mic,
        label: words.voice,
        spokenLabel: voice.others == 0
            ? words.voiceJoin
            : words.voiceJoinOthers(voice.others),
        showLabel: showLabel,
        count: voice.others,
        onPressed: () {
          final seat = ref.read(roomLineProvider(code)).nearby;
          if (seat?.canTalk ?? true) return session.join();
          ref.read(toastsProvider.notifier).show(words.voiceNeedsWifi);
        },
      );
    }
    if (call.phase == VoicePhase.joining) {
      return RoomStripButton(
        icon: GameIcons.mic,
        label: words.voiceJoining,
        spokenLabel: words.voiceCancel,
        showLabel: showLabel,
        isWaiting: true,
        onPressed: session.leave,
      );
    }
    return _InVoice(code, call);
  }
}

class _InVoice extends ConsumerWidget {
  const _InVoice(this.code, this.call);

  final String code;
  final VoiceState call;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final session = ref.read(voiceProvider(code).notifier);
    final me = ref.watch(accountProvider);
    Widget avatar(String userId, String name) => RoomAvatar(
      code,
      userId: userId,
      name: name,
      size: VoiceFaces.avatarSize,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        VoiceFaces(
          [
            if (me != null)
              VoiceFace(avatar: avatar(me.id, me.name), isMuted: call.isMuted),
            for (final person in call.people)
              VoiceFace(
                avatar: avatar(person.id, person.name),
                isMuted: person.isMuted,
                isWaiting: person.reach != VoiceReach.connected,
              ),
          ],
          label: words.voiceWho(
            [
              words.you,
              for (final person in call.people) person.name,
            ].join(', '),
          ),
          onPressed: () => unawaited(showVoiceSheet(context, code)),
        ),
        RoomStripButton(
          icon: call.isMuted ? GameIcons.micoff : GameIcons.mic,
          label: call.micProblem != null
              ? words.voiceTurnMicOn
              : call.isMuted
              ? words.voiceUnmute
              : words.voiceMute,
          tone: call.isMuted ? StripTone.off : StripTone.live,
          onPressed: session.toggleMic,
        ),
        RoomStripButton(
          icon: GameIcons.hang,
          label: words.voiceLeave,
          tone: StripTone.hang,
          onPressed: session.leave,
        ),
      ],
    );
  }
}
