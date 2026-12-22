import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

/// New ones.
Widget newNoticeRowUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: Column(
        spacing: Space.x8,
        children: [
          NoticeRow(
            kind: NoticeKind.friends,
            title: 'Zara sent you a friend request',
            body: 'Tap to accept or decline.',
            when: '4 min ago',
            unreadLabel: 'Unread',
            onPressed: () {},
          ),
          NoticeRow(
            kind: NoticeKind.rewards,
            title: 'Level 8 reward is waiting',
            body: '1,500 coins',
            when: '3 h ago',
            unreadLabel: 'Unread',
            onPressed: () {},
          ),
        ],
      ),
    ),
  ],
);

/// Those that were read.
Widget noticeRowUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: Column(
        spacing: Space.x8,
        children: [
          NoticeRow(
            kind: NoticeKind.games,
            title: 'Your match is ready',
            body: 'Friday Cup against Hina',
            when: '4:00 PM',
            onPressed: () {},
          ),
          NoticeRow(
            kind: NoticeKind.news,
            title: 'New boards in the shop',
            when: 'Dec 13',
            onPressed: () {},
          ),
        ],
      ),
    ),
  ],
);

/// From a friend, and from a game that goes on.
Widget noticeCardUseCase(BuildContext context) => OnFelt(
  children: [
    NoticeCard(
      leading: GameAvatar(name: 'Sara', color: GameAvatar.colors[0], size: 40),
      caption: 'Sara invited you to play',
      title: 'Late night',
      action: 'Join',
      onAction: () {},
      dismissLabel: 'Dismiss',
      onDismiss: () {},
    ),
    NoticeCard(
      leading: const NoticeBadge(GameIcons.play),
      caption: 'Your game is still on',
      title: 'Family game',
      action: 'Go back',
      onAction: () {},
      dismissLabel: 'Dismiss',
      onDismiss: () {},
    ),
  ],
);
