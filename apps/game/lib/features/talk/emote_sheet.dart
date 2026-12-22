import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/talk/room_talk.dart';
import 'package:game_night/features/talk/talk_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// An emoji or a few words to everyone in the game, with one tap.
Future<void> showEmoteSheet(BuildContext context, String code) =>
    showGameSheet(context, builder: (_) => _EmoteSheet(code));

class _EmoteSheet extends ConsumerWidget {
  const _EmoteSheet(this.code);

  final String code;

  static const _emojiInRow = 6;
  static const _wordsInRow = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final c = GameColors.of(context);
    final emotes = ref.watch(emoteListProvider).value ?? QuickEmote.builtIn;
    final navigator = Navigator.of(context);
    void send(QuickEmote emote) {
      if (ref.read(talkProvider(code).notifier).sendEmote(emote)) {
        navigator.pop();
      } else {
        ref.read(toastsProvider.notifier).show(words.emoteTooSoon);
      }
    }

    return GameSheet(
      title: words.quickEmotes,
      onClose: navigator.pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          KeyGrid(
            inRow: _emojiInRow,
            children: [
              for (final emote in emotes)
                if (!emote.isPhrase)
                  TalkKey.emoji(
                    emote.value,
                    label: words.sendThis(emote.value),
                    isLarge: true,
                    onPressed: () => send(emote),
                  ),
            ],
          ),
          KeyGrid(
            inRow: _wordsInRow,
            children: [
              for (final emote in emotes)
                if (emote.isPhrase)
                  TalkKey.words(
                    words.emoteText(emote),
                    isLarge: true,
                    onPressed: () => send(emote),
                  ),
            ],
          ),
          Text(
            words.emotesNote,
            style: GameType.body(FontSizes.body).copyWith(color: c.muted),
          ),
        ],
      ),
    );
  }
}
