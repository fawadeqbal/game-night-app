import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/silenced.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:game_night/features/safety/safety_sheet.dart';
import 'package:game_night/features/talk/room_talk.dart';
import 'package:game_night/features/talk/sticker_tray.dart';
import 'package:game_night/features/talk/talk_strip.dart';
import 'package:game_night/features/talk/talk_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The room's chat, over a game or its lobby.
Future<void> showChatSheet(
  BuildContext context,
  WidgetRef ref,
  String code,
) async {
  final talk = ref.read(talkProvider(code).notifier)..setOpen(isOpen: true);
  await showGameSheet<void>(
    context,
    isLight: true,
    builder: (_) => _ChatSheet(code),
  );
  if (context.mounted) talk.setOpen(isOpen: false);
}

class _ChatSheet extends ConsumerStatefulWidget {
  const _ChatSheet(this.code);

  final String code;

  @override
  ConsumerState<_ChatSheet> createState() => _ChatSheetState();
}

class _ChatSheetState extends ConsumerState<_ChatSheet> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  bool _hasTray = false;

  TalkSession get _talk => ref.read(talkProvider(widget.code).notifier);

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    _text.clear();
    // The keyboard stays for the next one.
    _focus.requestFocus();
    final isSent = await _talk.say(RoomMessageKind.text, text);
    if (!isSent && mounted && _text.text.isEmpty) _text.text = text;
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final talk = ref.watch(talkProvider(widget.code));
    final userId = ref.watch(accountProvider.select((account) => account?.id));
    final name = ref.watch(
      roomProvider(widget.code).select((room) => room.snapshot?.room.name),
    );
    final silenced = ref.watch(silencedProvider);
    final messages = [
      for (final message in talk.messages)
        if (!silenced.contains(message.userId)) message,
      ...talk.sending,
    ];
    return ChatPanel(
      title: words.chat,
      subtitle: name ?? '',
      hint: words.chatEmpty,
      onClose: Navigator.of(context).pop,
      lines: [
        for (final (at, message) in messages.indexed)
          _line(
            message,
            words,
            isMine: message.userId == userId,
            isFirst: at == 0 || messages[at - 1].userId != message.userId,
          ),
      ],
      emoji: [
        for (final emoji in ChatRules.emoji)
          TalkKey.emoji(
            emoji,
            label: words.sendThis(emoji),
            onPressed: () => unawaited(_talk.say(RoomMessageKind.emote, emoji)),
          ),
      ],
      stickersKey: TalkKey.words(
        words.stickers,
        isOn: _hasTray,
        onPressed: () => setState(() => _hasTray = !_hasTray),
      ),
      tray: _hasTray
          ? StickerTray(
              onPicked: (sticker) =>
                  unawaited(_talk.say(RoomMessageKind.sticker, sticker.name)),
            )
          : null,
      form: Row(
        spacing: Space.x6,
        children: [
          Expanded(
            child: GameField(
              label: words.message,
              controller: _text,
              focusNode: _focus,
              hint: words.chatHint,
              isBare: true,
              maxLength: ChatRules.longest,
              capitalization: TextCapitalization.sentences,
              action: TextInputAction.send,
              onSubmitted: _send,
            ),
          ),
          GameButton(
            label: words.send,
            kind: GameButtonKind.gold,
            fullWidth: false,
            onPressed: _send,
          ),
        ],
      ),
    );
  }

  Widget _line(
    RoomMessage message,
    AppLocalizations words, {
    required bool isMine,
    required bool isFirst,
  }) {
    final RoomMessage(:kind, :body) = message;
    final sticker = kind == RoomMessageKind.sticker
        ? StickerView.of(body)
        : null;
    return ChatLine(
      key: ValueKey(message.id),
      isMine: isMine,
      onTap: isMine
          ? null
          : () => unawaited(
              showSafetySheet(
                context,
                userId: message.userId,
                name: message.name,
                roomCode: widget.code,
              ),
            ),
      tapLabel: words.safety,
      isSending: message.id < 0,
      name: isFirst ? (isMine ? words.you : message.name) : null,
      avatar: isFirst && !isMine
          ? RoomAvatar(
              widget.code,
              userId: message.userId,
              name: message.name,
              size: ChatLine.avatarSize,
            )
          : null,
      emoji: kind == RoomMessageKind.emote ? body : null,
      art: sticker,
      text: kind == RoomMessageKind.text ? body : null,
    );
  }
}
