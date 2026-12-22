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

/// The players on one phone.
Widget numberedUseCase(BuildContext context) => OnFelt(
  children: [
    StepCard(
      number: 2,
      title: 'Players',
      children: [
        for (final (at, name) in const ['Ali', 'Sara'].indexed)
          NumberedRow(
            number: at + 1,
            child: _NameField(name, label: 'Player ${at + 1}'),
          ),
      ],
    ),
  ],
);

class _NameField extends StatefulWidget {
  const _NameField(this.name, {required this.label});

  final String name;
  final String label;

  @override
  State<_NameField> createState() => _NameFieldState();
}

class _NameFieldState extends State<_NameField> {
  late final _controller = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      GameField(isBare: true, label: widget.label, controller: _controller);
}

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

/// How a game is played, step by step.
Widget ruleStepsUseCase(BuildContext context) => const OnFelt(
  children: [
    GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x16,
        children: [
          RuleStep(
            picture: RuleDice([
              [6, 6],
            ]),
            title: 'A double six rolls again',
            text: 'It all adds up as one roll.',
          ),
          RuleStep(
            picture: RuleDice([
              [6, 6],
              [6, 6],
              [6, 6],
            ], isCancelled: true),
            title: 'Three in a row is too many',
            text: 'They cancel that roll. It scores 0 and is still used up.',
          ),
          RuleStep(
            picture: GameIcon(GameIcons.trophy),
            title: 'Then chase it',
            text: 'The highest score wins.',
          ),
        ],
      ),
    ),
  ],
);
