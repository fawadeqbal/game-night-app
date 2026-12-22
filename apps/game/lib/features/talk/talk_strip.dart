import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:game_night/features/talk/chat_sheet.dart';
import 'package:game_night/features/talk/emote_sheet.dart';
import 'package:game_night/features/talk/room_talk.dart';
import 'package:game_night/features/talk/talk_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// Opens the chat, with how many messages are new.
class ChatButton extends ConsumerWidget {
  const ChatButton(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final unread = ref.watch(talkProvider(code).select((talk) => talk.unread));
    return RoomStripButton(
      icon: GameIcons.chat,
      label: unread == 0 ? words.chat : words.chatNew(unread),
      count: unread,
      onPressed: () => unawaited(showChatSheet(context, ref, code)),
    );
  }
}

/// Only while there is someone to see it.
class EmoteButton extends ConsumerWidget {
  const EmoteButton(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasOthers = ref.watch(
      roomProvider(code)
          .select((room) => (room.snapshot?.players.length ?? 0) > 1),
    );
    if (!hasOthers) return const SizedBox.shrink();
    return RoomStripButton(
      icon: GameIcons.EMO_ICON,
      label: AppLocalizations.of(context).sendEmote,
      onPressed: () => unawaited(showEmoteSheet(context, code)),
    );
  }
}

/// What people send, in the middle of the strip for a moment. The newest
/// stays whole when there isn't room for all.
class TalkPops extends ConsumerWidget {
  const TalkPops(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pops = ref.watch(talkProvider(code).select((talk) => talk.pops));
    return LayoutBuilder(
      builder: (context, box) {
        final fitting = (box.maxWidth / _least).floor().clamp(1, 3);
        final shown = pops.length > fitting
            ? pops.sublist(pops.length - fitting)
            : pops;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: Space.x4,
          children: [
            for (final pop in shown)
              Flexible(
                key: ValueKey(pop.id),
                child: TalkPopMotion(
                  isLeaving: pop.isLeaving,
                  child: _pop(ref, pop, AppLocalizations.of(context)),
                ),
              ),
          ],
        );
      },
    );
  }

  /// What one needs to be read.
  static const double _least = 104;

  Widget _pop(WidgetRef ref, Pop pop, AppLocalizations words) {
    final emote = pop.kind == SaidKind.emote
        ? ref.read(talkProvider(code).notifier).emoteOf(pop.body)
        : null;
    return TalkPop(
      name: pop.isMine ? words.you : pop.name.split(' ').first,
      isMine: pop.isMine,
      avatar: switch (pop.userId) {
        final id? => RoomAvatar(
          code,
          userId: id,
          name: pop.name,
          size: TalkPop.avatarSize,
        ),
        null => null,
      },
      emoji: switch (pop.kind) {
        SaidKind.emoji => pop.body,
        SaidKind.emote when !(emote?.isPhrase ?? false) => emote?.value,
        _ => null,
      },
      text: switch (pop.kind) {
        SaidKind.text => pop.body,
        SaidKind.emote when emote != null && emote.isPhrase => words.emoteText(
          emote,
        ),
        _ => null,
      },
      art: pop.kind == SaidKind.sticker
          ? StickerView.of(pop.body, isSmall: true)
          : null,
    );
  }
}

/// Someone in the room, in the colour of their seat. Someone who isn't
/// playing has their own colour.
class RoomAvatar extends ConsumerWidget {
  const RoomAvatar(
    this.code, {
    required this.userId,
    required this.name,
    required this.size,
    super.key,
  });

  final String code;
  final String userId;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PlayerAvatar(
    userId: userId,
    name: name,
    seat: ref.watch(
      roomProvider(code).select((room) => room.snapshot?.player(userId)?.seat),
    ),
    size: size,
  );
}
