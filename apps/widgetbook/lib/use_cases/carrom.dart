import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

/// The break lined up, with the wheel and the power bar beside it.
Widget carromBoardUseCase(BuildContext context) => Center(
  child: SizedBox(
    width: 380,
    height: 340,
    child: Stack(
      alignment: Alignment.center,
      children: [
        const SizedBox.square(
          dimension: 340,
          child: CarromBoardView(
            side: 0,
            shooter: 0,
            team: 0,
            pieces: CarromBoard.rack,
            pose: (x: 452, y: 860, dx: 0, dy: -1, power: .6),
            isMyTurn: true,
            label: 'Carrom board',
          ),
        ),
        Positioned(
          left: 0,
          top: 44,
          bottom: 44,
          child: CarromFineWheel(label: 'Fine aim', onTurn: (_) {}),
        ),
        Positioned(
          right: 0,
          top: 44,
          bottom: 44,
          child: CarromPowerBar(
            power: .6,
            label: 'Power',
            shootLabel: 'Shoot',
            onPull: (_) {},
            onRelease: (_) {},
          ),
        ),
      ],
    ),
  ),
);

/// Slides the striker along its line.
Widget carromRailUseCase(BuildContext context) => OnFelt(
  children: [
    SizedBox(
      width: 220,
      child: CarromRail(share: .3, label: 'Striker', onSlide: (_) {}),
    ),
  ],
);

/// A part of a game that was won.
Widget roundCardUseCase(BuildContext context) => const OnFelt(
  children: [
    SizedBox.square(
      dimension: 320,
      child: RoundCard(
        round: 'Board 1',
        title: 'You win the board!',
        points: '+9',
        why: '6 pieces left on the board + 3 for the queen',
        next: 'Board 2 is next',
        isMine: true,
      ),
    ),
  ],
);

/// What a game wants seen all the time.
Widget gameChipUseCase(BuildContext context) => const OnFelt(
  children: [
    GameChip(text: 'Queen on board', picture: CarromDisc(CarromColor.queen)),
    GameChip(
      text: 'Cover the queen',
      picture: CarromDisc(CarromColor.queen),
      isUrgent: true,
    ),
  ],
);
