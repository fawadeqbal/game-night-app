import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

GameAvatar _sara(double size) =>
    GameAvatar(name: 'Sara', color: GameAvatar.colors[1], size: size);

/// What people send, for a moment, in the row over the board.
Widget talkPopsUseCase(BuildContext context) => OnFelt(
  children: [
    for (final pop in [
      TalkPop(
        name: 'Sara',
        text: 'Good luck everyone',
        avatar: _sara(TalkPop.avatarSize),
      ),
      const TalkPop(
        name: 'You',
        text: 'Good game',
        isMine: true,
        avatar: GameAvatar(
          name: 'Ali',
          color: GameColors.gold,
          size: TalkPop.avatarSize,
        ),
      ),
      TalkPop(
        name: 'Sara',
        art: const StickerArt('🍀', 'Lucky!', isSmall: true),
        avatar: _sara(TalkPop.avatarSize),
      ),
    ])
      RoomStrip.page(
        start: [
          RoomStripButton(
            icon: GameIcons.chat,
            label: 'Chat, 3 new messages',
            count: 3,
            onPressed: () {},
          ),
        ],
        middle: pop,
      ),
  ],
);

/// Every colour a sticker comes in.
Widget stickersUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: KeyGrid(
        inRow: 3,
        children: [
          for (final (tone, text) in [
            (StickerTone.gold, 'Lucky!'),
            (StickerTone.red, 'Ouch'),
            (StickerTone.teal, 'GG'),
            (StickerTone.pink, 'Clutch!'),
            (StickerTone.blue, 'Oops'),
            (StickerTone.royal, 'Flawless'),
          ])
            TalkKey.art(
              StickerArt('🍀', text, tone: tone, isSmall: true),
              label: 'Send $text',
              onPressed: () {},
            ),
        ],
      ),
    ),
    const GameCard(
      child: PackSection(
        title: 'Royal pack',
        lockedNote: 'Unlock it in the locker',
        child: StickerArt('👑', 'Crown', tone: StickerTone.royal),
      ),
    ),
  ],
);

/// The chat of a room.
class ChatUseCase extends StatefulWidget {
  const ChatUseCase({super.key});

  @override
  State<ChatUseCase> createState() => _ChatUseCaseState();
}

class _ChatUseCaseState extends State<ChatUseCase> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => OnFelt(
    children: [
      ChatPanel(
        title: 'Chat',
        subtitle: 'Friday night',
        hint: 'No messages yet.',
        onClose: () {},
        lines: [
          ChatLine(
            name: 'Sara',
            text: 'Ready when you are',
            avatar: _sara(ChatLine.avatarSize),
          ),
          const ChatLine(text: 'Winner buys the chai'),
          const ChatLine(name: 'You', text: 'Deal!', isMine: true),
          const ChatLine(text: 'And samosas', isMine: true),
        ],
        emoji: [
          for (final emoji in ['😂', '🔥', '👏', '😮', '🎉'])
            TalkKey.emoji(emoji, label: 'Send $emoji', onPressed: () {}),
        ],
        stickersKey: TalkKey.words('Stickers', isOn: true, onPressed: () {}),
        form: Row(
          spacing: Space.x6,
          children: [
            Expanded(
              child: GameField(
                label: 'Message',
                controller: _text,
                hint: 'Say something…',
                isBare: true,
              ),
            ),
            GameButton(
              label: 'Send',
              kind: GameButtonKind.gold,
              fullWidth: false,
              onPressed: () {},
            ),
          ],
        ),
      ),
      GameCard(
        child: KeyGrid(
          inRow: 2,
          children: [
            for (final text in ['Nice roll!', 'Good game'])
              TalkKey.words(text, isLarge: true, onPressed: () {}),
          ],
        ),
      ),
    ],
  );
}
