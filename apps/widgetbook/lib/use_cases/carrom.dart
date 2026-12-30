import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

/// What a finger can touch of a control reaches this far past its place.
const double _reach =
    carromBeside - carromControlGap - (carromControl + carromTouch) / 2;

/// The break lined up, with the power bar and the wheel beside it.
Widget carromBoardUseCase(BuildContext context) => Center(
  child: SizedBox(
    width: 380,
    height: 340,
    child: Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        const SizedBox.square(
          dimension: 380 - 2 * carromBeside,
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
          right: _reach,
          top: 32,
          bottom: 32,
          child: CarromFineWheel(label: 'Fine aim', onTurn: (_) {}),
        ),
        Positioned(
          left: _reach,
          top: 32,
          bottom: 32,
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

/// A shot off the cushion: the line goes on from where the striker bounces.
Widget carromBankUseCase(BuildContext context) => const Center(
  child: SizedBox.square(
    dimension: 340,
    child: CarromBoardView(
      side: 0,
      shooter: 0,
      team: 0,
      pieces: [
        (id: 0, x: 500, y: 500),
        (id: 1, x: 620, y: 330),
        (id: 2, x: 300, y: 420),
        (id: 3, x: 440, y: 250),
        (id: 4, x: 700, y: 560),
      ],
      pose: (x: 380, y: 860, dx: .88, dy: -.475, power: .6),
      isMyTurn: true,
      label: 'Carrom board',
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
