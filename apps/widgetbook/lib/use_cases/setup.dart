import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

/// The steps of a new room.
Widget setupUseCase(BuildContext context) => OnFelt(
  children: [
    StepCard(
      number: 1,
      title: 'Selected game',
      children: [
        ChosenRow(
          picture: const GameArt(GameLook.doubleSix),
          title: 'Double six dice',
          detail: 'Set a target, then chase it.',
          actionLabel: 'Change',
          onAction: () {},
        ),
        LabeledField(
          label: 'Who can join?',
          isLarge: true,
          child: SplitChoice(
            options: const {
              true: (GameIcons.resultGlobe, 'Public'),
              false: (GameIcons.lock, 'Invite only'),
            },
            value: true,
            onChanged: (_) {},
          ),
        ),
        ChosenRow.setting(
          picture: const GameIcon(GameIcons.swipeRules),
          title: 'Rules',
          detail: '2 dice · 5 rolls each · 15s timer',
          actionLabel: 'Customize',
          onAction: () {},
        ),
      ],
    ),
  ],
);

/// How a rule is asked.
Widget ruleChoicesUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.x18,
        children: [
          LabeledField(
            label: 'Dice',
            isLarge: true,
            child: SegmentedChoice(
              options: const {1: '1 die', 2: '2 dice'},
              value: 2,
              onChanged: (_) {},
            ),
          ),
          ModeTile(
            picture: const GameIcon(GameIcons.friends),
            title: 'Friendly',
            detail: 'No coins at stake',
            isChosen: true,
            onPressed: () {},
          ),
          ModeTile(
            picture: const CoinIcon(size: 22),
            title: 'Coin table',
            detail: 'Winner takes the pot',
            isChosen: false,
            onPressed: () {},
          ),
          NumberStepper(
            label: 'Rolls',
            value: 5,
            min: 1,
            max: 50,
            onChanged: (_) {},
          ),
        ],
      ),
    ),
  ],
);

/// Every game on its table.
Widget gameScenesUseCase(BuildContext context) => OnFelt(
  children: [
    GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      childAspectRatio: 1.6,
      physics: const NeverScrollableScrollPhysics(),
      children: [for (final look in GameLook.values) GameScene(look)],
    ),
    Row(
      children: [
        for (final tier in [0, 5, 12])
          Expanded(
            child: CoinTableArt(
              light: GameLook.kat.light,
              dark: GameLook.kat.dark,
              tier: tier,
            ),
          ),
      ],
    ),
    PickedRow(
      name: 'Skyline Terrace',
      detail: CoinText('Entry ${CoinText.amount(5000)}'),
      label: 'Skyline Terrace, entry 5,000',
      light: GameLook.kat.light,
      dark: GameLook.kat.dark,
      art: CoinTableArt(
        light: GameLook.kat.light,
        dark: GameLook.kat.dark,
        tier: 5,
        isSmall: true,
      ),
      onPressed: () {},
    ),
    const GoalStrip(text: 'Win 12,520 more coins', progress: .5),
  ],
);

/// The bottom of a screen, open and locked.
Widget actionDockUseCase(BuildContext context) => OnFelt(
  children: [
    ActionDock(
      note: 'You can change the rules in the lobby later.',
      child: DockButton(
        label: 'Create room',
        detail: const Text('Friendly · Play now'),
        onPressed: () {},
      ),
    ),
    ActionDock(
      child: DockButton(
        label: 'Locked',
        isLocked: true,
        detail: const Text('You need 25,000 coins'),
        onPressed: () {},
      ),
    ),
  ],
);
