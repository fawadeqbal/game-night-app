import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';

const _speeds = {1: 'Slow', 2: 'Medium', 3: 'Fast'};

Widget _bar(Widget child) => SizedBox(width: 358, height: 72, child: child);

/// The bottom of a replay: playing, stopped and over.
Widget replayBarUseCase(BuildContext context) => OnFelt(
  children: [
    for (final isPaused in [false, true])
      _bar(
        ReplayBar(
          played: 9,
          total: 26,
          isPaused: isPaused,
          words: (
            progress: 'Moves played',
            restart: 'From the start',
            play: 'Play',
            pause: 'Pause',
          ),
          speeds: _speeds,
          speed: 2,
          onSpeed: (_) {},
          onToggle: () {},
          onRestart: () {},
        ),
      ),
    _bar(
      ReplayEnd(
        title: 'Replay over',
        detail: 'Sara wins!',
        actions: [
          ReplayButton(
            label: 'Watch again',
            icon: GameIcons.replayAgain,
            showLabel: true,
            onPressed: () {},
          ),
          ReplayButton(
            label: 'Share a clip',
            icon: GameIcons.whatsApp,
            showLabel: true,
            onPressed: () {},
          ),
        ],
      ),
    ),
  ],
);

/// What a video of a game says about itself, while it plays and at the end.
Widget replayMarkUseCase(BuildContext context) => OnFelt(
  children: [
    _bar(
      const ReplayMark(
        title: 'Game Night',
        detail: 'Replay · Friday night',
        progress: ReplayProgress(played: 9, total: 26),
      ),
    ),
    _bar(
      const ReplayMark(
        title: 'Sara wins!',
        detail: 'Game Night · Friday night',
      ),
    ),
  ],
);

/// Counts down before a video, and says when it is done.
Widget clipCoversUseCase(BuildContext context) => SizedBox(
  height: 340,
  child: Stack(
    children: [
      const CountdownCover(3),
      ClipDone(
        title: 'Stop the screen recording now',
        detail: 'Then share the video from your Gallery.',
        actions: [
          ReplayButton(
            label: 'Record again',
            icon: GameIcons.replayAgain,
            showLabel: true,
            onPressed: () {},
          ),
          ReplayButton(label: 'Scorecard', showLabel: true, onPressed: () {}),
        ],
      ),
    ],
  ),
);

/// What to do, in order.
Widget numberedStepsUseCase(BuildContext context) => const GameCard(
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Kicker('Double Six Dice · Friday night'),
      CardTitle('Share a clip'),
      NumberedSteps([
        ('Start your screen recording.', 'Swipe down from the top twice.'),
        ('Tap Start below.', 'After 3, 2, 1 the game plays by itself.'),
      ]),
    ],
  ),
);
