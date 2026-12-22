import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

Widget tournamentCardUseCase(BuildContext context) => OnFelt(
  children: [
    const FeltHeading('Live now', count: 1),
    TournamentCard(
      picture: const GameArt(GameLook.kat),
      mood: CupMood.live,
      tags: [
        const CupTag('Live', look: CupTagLook.live),
        const CupTag('Organiser', look: CupTagLook.organiser),
        CupTag.coins(CoinText(CoinText.amount(800), coinSize: 13)),
      ],
      name: 'Friday cup',
      facts: const [(null, 'Kat'), (GameIcons.cupUsers, '5/8')],
      full: 5 / 8,
      note: 'Semi-final',
      onPressed: () {},
    ),
  ],
);

Widget matchBannerUseCase(BuildContext context) => OnFelt(
  children: [
    MatchBanner(
      kicker: 'Your match is ready',
      title: 'Friday cup',
      stage: 'Semi-final',
      action: 'Play',
      onPressed: () {},
    ),
  ],
);

Widget guideStepsUseCase(BuildContext context) => const OnFelt(
  children: [
    GameCard(
      child: GuideSteps([
        ('Create', 'Pick the game and the format.'),
        ('Invite', 'Share the link.'),
      ]),
    ),
  ],
);
