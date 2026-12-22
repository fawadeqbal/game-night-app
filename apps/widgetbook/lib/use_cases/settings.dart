import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

/// A setting with its choices, and the strip and buttons around it.
///
/// The small link isn't here: the contrast check reads its thin underline, drawn
/// between two pixels, as the text's colour. Its ink is the same as the title's.
Widget choicesUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          const SectionTitle('Appearance'),
          ChoiceField(
            label: 'Light or dark',
            value: 'light',
            options: const {
              'system': 'Same as phone',
              'light': 'Light',
              'dark': 'Dark',
            },
            note: 'Applies to the whole app.',
            onChanged: (_) {},
          ),
          const NoteStrip(
            icon: GameIcons.resultCheck,
            text: 'These rolls look fair.',
          ),
          GameButton(
            label: 'Sign out',
            kind: GameButtonKind.dangerSmall,
            onPressed: () {},
          ),
        ],
      ),
    ),
  ],
);

/// Tabs and pills on the felt, over the bars they filter.
Widget tabsUseCase(BuildContext context) => OnFelt(
  children: [
    GameTabs(
      tabs: const {1: 'All games', 2: 'Double six', 3: 'Carrom'},
      value: 1,
      onChanged: (_) {},
    ),
    FeltPills(
      options: const {7: '7 days', 30: '30 days', 365: '1 year'},
      value: 30,
      onChanged: (_) {},
    ),
    const GameCard(
      child: FaceBars(
        shares: [.167, .162, .178, .157, .169, .167],
        labels: ['16.7%', '16.2%', '17.8%', '15.7%', '16.9%', '16.7%'],
      ),
    ),
  ],
);
