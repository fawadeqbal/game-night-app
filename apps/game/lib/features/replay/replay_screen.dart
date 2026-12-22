import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/replay/replay_board.dart';
import 'package:game_night/features/replay/replay_session.dart';
import 'package:game_night/features/replay/replay_speed.dart';
import 'package:game_night/features/replay/saved_game_gate.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Watches a finished game again, move by move, on its own board.
class ReplayScreen extends StatelessWidget {
  const ReplayScreen(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context) => SavedGameGate(
    id,
    title: AppLocalizations.of(context).titleReplay,
    builder: (record, replay) {
      final showing = (replay: replay, isClip: false);
      return ReplayBoard(
        showing: showing,
        record: record,
        foot: _ReplayFoot(showing, record),
      );
    },
  );
}

class _ReplayFoot extends ConsumerWidget {
  const _ReplayFoot(this.showing, this.record);

  final Showing showing;
  final GameRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final view = ref.watch(replayProvider(showing));
    final session = ref.read(replayProvider(showing).notifier);
    if (view.isOver) {
      return ReplayEnd(
        title: words.replayOver,
        detail: words.headline(GameOutcome.ofRecord(record)).$2,
        actions: [
          ReplayButton(
            label: words.replayWatchAgain,
            icon: GameIcons.replayAgain,
            showLabel: true,
            onPressed: session.restart,
          ),
          ReplayButton(
            label: words.clipShare,
            icon: GameIcons.whatsApp,
            showLabel: true,
            onPressed: () =>
                AppNavigation.of(context)
                    .open(AppScreen.clip.location(record.id)),
          ),
        ],
      );
    }
    return ReplayBar(
      played: view.played,
      total: view.total,
      isPaused: view.isPaused,
      words: (
        progress: words.replayMoves,
        restart: words.replayRestart,
        play: words.replayPlay,
        pause: words.replayPause,
      ),
      speeds: words.replaySpeeds,
      speed: ref.watch(replaySpeedProvider),
      onSpeed: ref.read(replaySpeedProvider.notifier).choose,
      onToggle: session.toggle,
      onRestart: session.restart,
    );
  }
}
