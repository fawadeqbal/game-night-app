import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

GameAvatar _avatar(int seat, {double size = PlayerPill.avatarSize}) =>
    GameAvatar(name: 'Sara', color: GameAvatar.colors[seat], size: size);

/// Whose turn it is, how long they have and what they need.
Widget turnUseCase(BuildContext context) => OnFelt(
  children: [
    const Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x8,
      children: [
        YourTurnPill('Your turn'),
        TurnClockPill(
          TurnClock(seconds: 11, share: .73),
          label: '11 seconds left',
        ),
      ],
    ),
    Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x8,
      children: [
        Flexible(child: PlayerPill('Sara is rolling', avatar: _avatar(1))),
        const TurnClockPill(
          TurnClock(seconds: 4, share: .27),
          label: '4 seconds left',
        ),
      ],
    ),
    const GoalPill('Target 36 · Need *12* from 2 rolls'),
    const GoalPill('Target 36 · Need *37* from 3 rolls', tone: GoalTone.hard),
    const GoalPill('Super over · Need *9* from 1 roll', tone: GoalTone.extra),
    const RollDots([
      RollDot.done,
      RollDot.cancelled,
      RollDot.now,
      RollDot.left,
      RollDot.left,
    ]),
  ],
);

/// The button that rolls, with time running round it and a re-roll.
Widget rollControlUseCase(BuildContext context) => OnFelt(
  children: [
    for (final (clock, isTicket) in const [
      (TurnClock(seconds: 11, share: .73), false),
      (TurnClock(seconds: 4, share: .27), true),
    ])
      Padding(
        padding: const EdgeInsets.all(Space.x14),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            TurnClockEdge(
              clock: clock,
              child: RollButton(onPressed: () {}),
            ),
            PositionedDirectional(
              end: -Space.x22,
              top: -Space.x18,
              child: RerollButton(
                label: 'Re-roll for 5 gems',
                confirmLabel: 'Tap again to re-roll',
                price: isTicket ? 2 : 5,
                isTicket: isTicket,
                onConfirmed: () {},
              ),
            ),
          ],
        ),
      ),
  ],
);

/// What a roll came to, in chips and in words.
Widget rollStoryUseCase(BuildContext context) => const OnFelt(
  children: [
    ThrowChain(throws: [('4 + 3', false)], name: 'Sara', result: '= 7'),
    BoardMessage('Sara scored 7', note: 'Need 12 from 2 rolls'),
    ThrowChain(throws: [('6 + 6', true)], result: 'so far 12'),
    BoardMessage(
      'Double six! Roll again.',
      note: 'Everything rolled now adds to this roll.',
      tone: MessageTone.good,
    ),
    ThrowChain(
      throws: [('6 + 6', true), ('6 + 6', true), ('6 + 6', true)],
      result: '= 0',
      isLost: true,
    ),
    BoardMessage(
      'Three double sixes! This roll scores 0.',
      note: 'It still counts as one of the 3 rolls.',
      tone: MessageTone.bad,
    ),
  ],
);

/// The row between the players and the board.
Widget roomStripUseCase(BuildContext context) => OnFelt(
  children: [
    for (final isOff in [false, true])
      SizedBox(
        height: 48,
        child: RoomStrip(
          start: [
            RoomStripButton(
              icon: GameIcons.mic,
              label: 'Voice',
              showLabel: true,
              onPressed: () {},
            ),
          ],
          end: [
            RoomStripButton(
              icon: GameIcons.NOTE,
              label: isOff ? 'Game sound off' : 'Game sound on',
              isOff: isOff,
              onPressed: () {},
            ),
          ],
        ),
      ),
  ],
);

/// How everyone stands.
Widget scoresUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: Column(
        spacing: Space.x10,
        children: [
          ScoreCard(
            avatar: _avatar(0, size: 36),
            name: 'Ali (you)',
            score: 42,
            detail: 'done · 3 of 3',
            share: 1,
            parts: const [
              ('9', ScoreTone.plain),
              ('33', ScoreTone.gold),
              ('6+6 6+6 6+6', ScoreTone.lost),
              ('7', ScoreTone.extra),
            ],
            isWinner: true,
          ),
          ScoreCard(
            avatar: _avatar(1, size: 36),
            name: 'Sara',
            score: 21,
            detail: 'Target 42 · Need 22 from 2 rolls',
            share: .5,
            isOnTurn: true,
          ),
        ],
      ),
    ),
    GameCard(
      child: SettingRow(
        icon: GameIcons.VIB,
        label: 'Vibration',
        child: ChoiceChips(
          options: const {true: 'On', false: 'Off'},
          value: true,
          onChanged: (_) {},
        ),
      ),
    ),
  ],
);
