import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/features/local/local_results.dart';
import 'package:game_night/features/local/local_session.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/local/local_words.dart';
import 'package:game_night/features/play/play_frame.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/scores_sheet.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// A game on this phone, from its first move to its result.
class LocalGameScreen extends ConsumerWidget {
  const LocalGameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(localPlayProvider);
    final result = ref.watch(localResultProvider);
    final mode = ref.watch(localTableProvider)!.mode;
    if (result != null) return LocalResults(result, key: ValueKey(view.room));
    final words = AppLocalizations.of(context);
    final isShared = mode == LocalMode.onePhone;
    final holder = isShared
        ? view.snapshot.turnPlayer
        : view.snapshot.players.first;
    final session = ref.read(localPlayProvider.notifier);
    return KeepAwake(
      child: PlayFrame(
        table: PlayTable(
          view: view,
          userId: holder?.userId ?? '',
          isShared: isShared,
          clock: PlayTable.noClock,
          onPlay: session.play,
          onSettle: playGames[view.room.game] is SettledGame
              ? session.settle
              : null,
        ),
        title: mode.title(words),
        place: isShared ? words.onePhone : words.practiceVsComputer,
        hasTalk: false,
        strip: const RoomStrip(
          start: [SoundSwitch(showLabel: true), VibrationSwitch()],
        ),
        onLeave: () => unawaited(_leave(context)),
        onScores: () => unawaited(
          showScoresSheet(context, localPlayProvider, isShared: isShared),
        ),
      ),
    );
  }

  Future<void> _leave(BuildContext context) => showGameSheet(
    context,
    builder: (sheet) {
      final words = AppLocalizations.of(sheet);
      final navigator = Navigator.of(sheet);
      return GameSheet(
        title: words.leaveGameTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x10,
          children: [
            Lead(words.leaveLocalNote),
            GameButton(
              label: words.keepPlaying,
              kind: GameButtonKind.gold,
              onPressed: navigator.pop,
            ),
            GameButton(
              label: words.leaveGame,
              kind: GameButtonKind.danger,
              onPressed: () {
                navigator.pop();
                AppNavigation.of(context).back();
              },
            ),
          ],
        ),
      );
    },
  );
}
