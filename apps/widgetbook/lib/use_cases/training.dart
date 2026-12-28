import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

/// A stage of the training under way, and one that isn't open yet.
Widget stageCardUseCase(BuildContext context) => OnFelt(
  children: [
    StageCard(
      title: 'Beginner',
      about: 'Straight shots, power and simple cuts',
      figure: '11/30',
      figureLabel: '11 of 30 stars',
      progress: 11 / 30,
      prize: CoinText('Solve all 10 for ${CoinText.amount(100)}'),
      tiles: [
        for (final (at, stars) in [3, 2, 3, 1, 2, 0, 0, 0, 0, 0].indexed)
          LessonTile(
            number: at + 1,
            stars: stars,
            label: 'Challenge ${at + 1}',
            isNext: at == 5,
            onPressed: () {},
          ),
      ],
    ),
    const StageCard(
      title: 'Intermediate',
      about: 'Thin cuts and cushion shots',
      isLocked: true,
      prize: Text('Coming soon'),
    ),
  ],
);

/// What a challenge says over and on its board.
Widget lessonPartsUseCase(BuildContext context) => const OnFelt(
  children: [
    SizedBox(
      height: 56,
      child: HintStrip(
        'The black piece is in the way. Slide the striker to the side until '
        'your line is clear.',
      ),
    ),
    SizedBox.square(
      dimension: 300,
      child: RoundCard(
        round: 'Challenge 2',
        title: 'Solved!',
        picture: StarRow(stars: 2, size: 48, isOnFelt: true),
        why: 'Do it in 1 shot for 3 stars',
        isMine: true,
      ),
    ),
  ],
);
