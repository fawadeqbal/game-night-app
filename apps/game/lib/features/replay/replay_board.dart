import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/play/play_frame.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/replay/replay_session.dart';
import 'package:game_night/features/replay/replay_speed.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// A saved game on the board it was played on.
class ReplayBoard extends ConsumerWidget {
  const ReplayBoard({
    required this.showing,
    required this.record,
    required this.foot,
    this.isBare = false,
    super.key,
  });

  final Showing showing;
  final GameRecord record;

  /// What the bottom bar shows.
  final Widget foot;

  /// Nothing to press, while it is being filmed.
  final bool isBare;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final play = ref.watch(replayProvider(showing).select((view) => view.play));
    ref.listen(
      replayProvider(showing).select((view) => view.notes),
      (_, notes) => _tell(ref, words, notes),
    );
    return MotionPace(
      pace: ref.watch(replaySpeedProvider).pace,
      child: KeepAwake(
        child: PlayFrame(
          table: PlayTable(
            view: play,
            // A clip is for others: everyone in it goes by their name.
            userId: showing.isClip ? '' : ref.watch(accountProvider)?.id ?? '',
            isReplay: true,
            clock: PlayTable.noClock,
            onPlay: ([_]) {},
          ),
          title: record.roomName,
          place: words.titleReplay,
          hasTalk: false,
          strip: const RoomStrip(
            start: [
              SizedBox(width: Space.x8),
              SoundSwitch(showLabel: true),
              SizedBox(width: Space.x4),
              VibrationSwitch(),
            ],
          ),
          isBare: isBare,
          onLeave: AppNavigation.of(context).back,
          foot: foot,
        ),
      ),
    );
  }

  static void _tell(
    WidgetRef ref,
    AppLocalizations words,
    List<ReplayNote> notes,
  ) {
    if (notes.isEmpty) return;
    ref
        .read(toastsProvider.notifier)
        .show(
          [
            for (final (:kind, :name) in notes)
              switch (kind) {
                ReplayNoteKind.left => words.playerLeftGame(name),
                ReplayNoteKind.wasAway => words.playerAwayTooLong(name),
                ReplayNoteKind.skipped => words.turnSkipped(name),
              },
          ].join('\n'),
        );
  }
}
