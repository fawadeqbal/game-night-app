import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

GameAvatar _avatar(String name, int seat) =>
    GameAvatar(name: name, color: GameAvatar.colors[seat]);

/// Bringing friends into a room.
Widget inviteUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          BigCode('MKEM2K', label: 'Room code', onTap: () {}),
          LinkBox(
            'https://play.fawadiqbal.dev/join/MKEM2K/',
            label: 'Copy link',
            actionLabel: 'Copy',
            onTap: () {},
          ),
          const Center(
            child: QrSquare(
              'https://play.fawadiqbal.dev/join/MKEM2K/',
              label: 'QR code',
            ),
          ),
          GameButton(
            label: 'WhatsApp',
            kind: GameButtonKind.whatsApp,
            fullWidth: true,
            icon: const GameIcon(GameIcons.whatsApp),
            onPressed: () {},
          ),
          GameButton(
            label: 'Invite friends',
            kind: GameButtonKind.accent,
            icon: const GameIcon(GameIcons.friends),
            onPressed: () {},
          ),
        ],
      ),
    ),
  ],
);

/// Players in a list.
Widget playerRowsUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          PlayerRow(
            avatar: _avatar('Ali', 0),
            name: 'Ali (you)',
            trailing: const GoldPill('Host'),
          ),
          PlayerRow(
            avatar: _avatar('Bot Zara', 1),
            name: 'Bot Zara',
            tag: 'Bot',
            trailing: RemoveButton(label: 'Remove Bot Zara', onPressed: () {}),
          ),
          PlayerRow(
            avatar: _avatar('Sara', 2),
            name: 'Sara',
            detail: 'Online now',
            isGood: true,
            trailing: RowButton(label: 'Invite', onPressed: () {}),
          ),
          PlayerRow(
            avatar: _avatar('Omar', 3),
            name: 'Omar',
            detail: '4 games together',
            trailing: const RowButton(label: 'Joined', onPressed: null),
          ),
          EmptyRow(
            'Waiting for friends to join…',
            trailing: InviteDot(label: 'Invite', onPressed: () {}),
          ),
        ],
      ),
    ),
  ],
);

/// Friends, and someone who asks to be one.
Widget friendRowsUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          PlayerRow(
            avatar: _avatar('Zara', 1),
            name: 'Zara',
            detail: 'Wants to be your friend',
            actions: [
              RowButton(label: 'Accept', isAccent: true, onPressed: () {}),
              RowButton(label: 'Decline', isQuiet: true, onPressed: () {}),
            ],
          ),
          PlayerRow(
            avatar: GameAvatar(
              name: 'Sara',
              color: GameAvatar.colors[2],
              isOnline: true,
            ),
            name: 'Sara',
            detail: 'Online now',
            isGood: true,
            trailing: MoreButton(label: 'More for Sara', onPressed: () {}),
          ),
        ],
      ),
    ),
  ],
);

/// Two teams of two, with one player picked up.
Widget teamTableUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: TeamTable(
        titles: const ('Your team', 'Team 2'),
        places: [
          TeamPlace.taken(
            avatar: _avatar('Ali', 0),
            name: 'Ali (you)',
            label: 'Move Ali',
            note: 'Host',
            onTap: () {},
          ),
          TeamPlace.taken(
            avatar: _avatar('Sara', 1),
            name: 'Sara',
            label: 'Move Sara',
            isChosen: true,
            onTap: () {},
            corner: RemoveButton(label: 'Remove Sara', onPressed: () {}),
          ),
          TeamPlace.free(
            'Move here',
            onTap: () {},
            corner: InviteDot(label: 'Invite', onPressed: () {}),
          ),
          TeamPlace.taken(
            avatar: _avatar('Omar', 3),
            name: 'Omar',
            label: 'Swap with Omar',
            onTap: () {},
          ),
        ],
      ),
    ),
  ],
);

/// The first thing to see, until the app is ready.
Widget startPageUseCase(BuildContext context) =>
    const StartPage(loading: 'Loading…', credit: 'Game Night by Fawad Iqbal');

/// Waiting, and leaving for good.
Widget waitingUseCase(BuildContext context) => OnFelt(
  children: [
    const LoadingDie('Opening room MKEM2K…'),
    GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          const WaitingStrip('Waiting for Ali to start'),
          const IconNote(
            icon: CoinIcon(size: 20),
            text: 'The winner takes the pot of 1,000.',
          ),
          GameButton(
            label: 'Tap again to leave',
            kind: GameButtonKind.dangerArmed,
            fullWidth: true,
            onPressed: () {},
          ),
          ConfirmButton(
            label: 'Leave room',
            confirmLabel: 'Tap again to leave',
            onConfirmed: () {},
          ),
        ],
      ),
    ),
  ],
);
