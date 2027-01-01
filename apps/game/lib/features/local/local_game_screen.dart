import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/features/local/leave_local_sheet.dart';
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
          onCutIn: !isShared && playGames[view.room.game] is CutInGame
              ? session.cutIn
              : null,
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
        onLeave: () => _leave(context, ref),
        onScores: () => unawaited(
          showScoresSheet(context, localPlayProvider, isShared: isShared),
        ),
      ),
    );
  }

  /// Before the first move there is nothing to keep, and so nothing to ask.
  void _leave(BuildContext context, WidgetRef ref) =>
      ref.read(localPlayProvider).last == null
      ? AppNavigation.of(context).back()
      : unawaited(showLeaveLocalSheet(context));
}
