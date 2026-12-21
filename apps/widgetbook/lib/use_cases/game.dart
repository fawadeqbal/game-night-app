import 'dart:async';
import 'dart:math';

import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

void _tap() {}

/// The whole game frame with a die you can roll.
Widget gameFrameUseCase(BuildContext context) => const _DemoGame();

class _DemoGame extends StatefulWidget {
  const _DemoGame();

  @override
  State<_DemoGame> createState() => _DemoGameState();
}

class _DemoGameState extends State<_DemoGame> {
  final _random = Random();
  int _value = 1;
  bool _rolling = false;
  Timer? _timer;

  void _roll() {
    setState(() => _rolling = true);
    _timer = Timer(const Duration(milliseconds: 600), () {
      setState(() {
        _rolling = false;
        _value = _random.nextInt(6) + 1;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GameFrame(
    bar: const GameBar(
      title: 'Double Six',
      subtitle: 'Table 4 · 100 coins',
      leading: GameBarButton(
        label: 'Back',
        icon: Icon(Icons.arrow_back),
        onPressed: _tap,
      ),
      trailing: GameBarButton(
        label: 'Settings',
        icon: Icon(Icons.settings),
        onPressed: _tap,
      ),
    ),
    players: PlayerStrip(
      seats: [
        SeatInfo(
          name: 'You',
          color: GameAvatar.colors[0],
          line: '12 pts',
          progress: .4,
          state: SeatState.active,
          me: true,
        ),
        SeatInfo(
          name: 'Sara',
          color: GameAvatar.colors[2],
          line: '9 pts',
          progress: .3,
        ),
      ],
    ),
    board: BoardShell(
      myTurn: true,
      child: Center(
        child: Die(value: _value, rolling: _rolling),
      ),
    ),
    hud: GameHud(center: RollButton(onPressed: _rolling ? null : _roll)),
  );
}

/// Every face of the die.
Widget diceUseCase(BuildContext context) => OnFelt(
  children: [
    for (final faces in [
      [1, 2, 3],
      [4, 5, 6],
    ])
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x16,
        children: [for (final face in faces) Die(value: face)],
      ),
  ],
);

/// The tables you swipe through; the last one is locked.
Widget tablesUseCase(BuildContext context) => PageBackdrop(
  child: Center(
    child: SizedBox(
      // Taller with larger text, so the cards still fit.
      height: 280 + MediaQuery.textScalerOf(context).scale(60),
      child: SwipePager(
        count: 4,
        itemWidth: 280,
        itemBuilder: (context, i, {required current}) => TableCard(
          name: 'Table ${i + 1}',
          tagline: 'A calm start',
          light: GameColors.of(context).accent,
          dark: GameColors.of(context).tint,
          art: const SizedBox(height: 110, child: Center(child: Die(value: 5))),
          numbers: (
            TableNumber('Entry', Text('${100 * (i + 1)}')),
            TableNumber('Prize', Text('${200 * (i + 1)}')),
          ),
          current: current,
          grand: i == 2,
          locked: i == 3,
          ribbon: i == 1 ? 'Popular' : null,
        ),
      ),
    ),
  ),
);
