import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

Widget clubHeroUseCase(BuildContext context) => const OnFelt(
  children: [
    ClubHero(
      emblem: '🦁',
      name: 'Lahore Lions',
      tag: 'LHR',
      note: '3 members · 42 points in December 2026',
    ),
  ],
);

Widget clubRowUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: Column(
        spacing: Space.x6,
        children: [
          ClubRow(
            emblem: '👑',
            name: 'Karachi Kings',
            tag: 'KHI',
            note: '5 members · 15 wins in 20',
            place: 1,
            points: '51',
            onPressed: () {},
          ),
          ClubRow(
            emblem: '🦁',
            name: 'Lahore Lions',
            tag: 'LHR',
            note: '3 members · 10 wins in 22',
            place: 4,
            points: '42',
            isMine: true,
            onPressed: () {},
          ),
          ClubRow(
            emblem: '🚀',
            name: 'Rockets',
            tag: 'RKT',
            note: '2 members',
            onPressed: () {},
          ),
        ],
      ),
    ),
  ],
);

Widget emblemChoiceUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: EmblemChoice(
        options: const {
          0: ('🛡️', 'Shield'),
          1: ('👑', 'Crown'),
          2: ('⭐', 'Star'),
          3: ('🔥', 'Fire'),
        },
        value: 1,
        onChanged: (_) {},
      ),
    ),
  ],
);
