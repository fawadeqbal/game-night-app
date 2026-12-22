import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

Widget _avatar(String name, int seat, double size) =>
    GameAvatar(name: name, size: size, color: GameAvatar.colors[seat]);

/// What all the games come to.
Widget statCardsUseCase(BuildContext context) => const OnFelt(
  children: [
    StatCards([
      (value: '24', label: 'Played', isBest: false),
      (value: '15', label: 'Wins', isBest: true),
      (value: '63%', label: 'Win rate', isBest: false),
      (value: '3', label: 'Win streak now', isBest: false),
    ]),
  ],
);

/// The last games at a glance.
Widget formStripUseCase(BuildContext context) => const OnFelt(
  children: [
    FormStrip(
      label: 'Last 5',
      marks: [
        (GameMark.win, 'W'),
        (GameMark.win, 'W'),
        (GameMark.loss, 'L'),
        (GameMark.draw, 'D'),
        (GameMark.win, 'W'),
      ],
      spokenLabel: 'Last 5: Win, Win, Loss, Draw, Win',
    ),
  ],
);

/// A win at a coin table.
Widget gameRowUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: GameRow(
        mark: GameMark.win,
        result: 'Win',
        art: GameLook.doubleSix,
        game: 'Double six · 8:30 PM',
        tag: const GameTag(
          label: '5,000',
          icon: CoinIcon(size: 14),
          tone: GameTagTone.coins,
        ),
        avatars: [_avatar('Sara', 1, 30)],
        opponents: 'Sara',
        score: '11',
        otherScore: '5',
        unit: 'points',
        spokenLabel: 'Win, Double six, against Sara, 11 to 5, 8:30 PM',
        onPressed: () {},
      ),
    ),
  ],
);

/// Whose game to look at.
Widget playerTabsUseCase(BuildContext context) => OnFelt(
  children: [
    PlayerTabs<String>(
      value: 'ali',
      onChanged: (_) {},
      players: [
        (id: 'ali', avatar: _avatar('Ali', 0, 34), name: 'Ali', score: '100'),
        (id: 'sara', avatar: _avatar('Sara', 1, 34), name: 'Sara', score: '64'),
      ],
    ),
  ],
);

/// What one player's game came to.
Widget statGridUseCase(BuildContext context) => const OnFelt(
  children: [
    GameCard(
      child: StatGrid([
        (value: '13', label: 'Rolls', isBest: false),
        (value: '57', label: 'Best climb', isBest: true),
        (value: '4', label: 'Worst fall', isBest: false),
      ]),
    ),
  ],
);

/// A plain roll, a ladder and a snake.
Widget cardLineUseCase(BuildContext context) => const OnFelt(
  children: [
    GameCard(
      child: Column(
        spacing: Space.x8,
        children: [
          CardLine(face: 4, steps: ['12', '16']),
          CardLine(
            face: 4,
            steps: ['16', '20', '77'],
            note: 'Climbed 57',
            tone: CardTone.good,
          ),
          CardLine(
            lead: '3',
            steps: ['6+6', '6+6', '6+6'],
            value: '0',
            note: 'Cancelled',
            tone: CardTone.bad,
          ),
        ],
      ),
    ),
  ],
);

/// Everyone's rolls side by side.
Widget scoreTableUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          ScoreTable(
            corner: 'Roll',
            players: [
              (_avatar('Ali', 0, 30), 'Ali'),
              (_avatar('Sara', 1, 30), 'Sara'),
            ],
            rows: const [
              ('1', [('17', CardTone.good), ('9', CardTone.plain)]),
              ('2', [('8', CardTone.plain), ('0', CardTone.bad)]),
            ],
            totals: const [
              ('Total', ['25', '9']),
            ],
          ),
          const ToneLegend({
            CardTone.good: 'Six chain',
            CardTone.bad: 'Cancelled',
          }),
        ],
      ),
    ),
  ],
);
