import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/features/replay/replay_board.dart';
import 'package:game_night/features/replay/replay_session.dart';
import 'package:game_night/features/replay/replay_speed.dart';
import 'package:game_night/features/replay/saved_game_gate.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Makes a video of a finished game: it plays back with nothing to press on
/// it, while the phone's own screen recorder films.
class ClipScreen extends StatelessWidget {
  const ClipScreen(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context) => SavedGameGate(
    id,
    title: AppLocalizations.of(context).clipShare,
    builder: _Clip.new,
  );
}

enum _Stage { setup, countdown, playing, done }

class _Clip extends ConsumerStatefulWidget {
  const _Clip(this.record, this.replay);

  final GameRecord record;
  final GameReplay replay;

  @override
  ConsumerState<_Clip> createState() => _ClipState();
}

class _ClipState extends ConsumerState<_Clip> {
  static const _from = 3;
  static const _beat = Duration(seconds: 1);

  /// The end stays on the screen, so that it is in the video.
  static const _ending = Duration(milliseconds: 3500);

  late final Showing _showing = (replay: widget.replay, isClip: true);
  _Stage _stage = _Stage.setup;
  int _count = _from;
  Timer? _timer;

  void _start() {
    setState(() {
      _stage = _Stage.countdown;
      _count = _from;
    });
    _tick();
  }

  void _tick() {
    ref.read(buzzProvider)(BuzzKind.light);
    _timer = Timer(_beat, () {
      if (_count > 1) {
        setState(() => _count--);
        return _tick();
      }
      setState(() => _stage = _Stage.playing);
      ref.read(replayProvider(_showing).notifier).toggle();
    });
  }

  void _onOver() =>
      _timer = Timer(_ending, () => setState(() => _stage = _Stage.done));

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_stage == _Stage.setup) return _ClipSetup(widget.record, _start);
    ref.listen(
      replayProvider(_showing).select((view) => view.isOver),
      (_, isOver) => isOver ? _onOver() : null,
    );
    return Stack(
      children: [
        ReplayBoard(
          showing: _showing,
          record: widget.record,
          foot: _ClipFoot(_showing, widget.record),
          isBare: _stage != _Stage.done,
        ),
        if (_stage == _Stage.countdown) CountdownCover(_count),
        if (_stage == _Stage.done) _done(context),
      ],
    );
  }

  Widget _done(BuildContext context) {
    final words = AppLocalizations.of(context);
    return ClipDone(
      title: words.clipDone,
      detail: _onIphone ? words.clipDoneIphone : words.clipDoneAndroid,
      actions: [
        ReplayButton(
          label: words.clipAgain,
          icon: GameIcons.replayAgain,
          showLabel: true,
          onPressed: () => setState(() => _stage = _Stage.setup),
        ),
        ReplayButton(
          label: words.titleGame,
          showLabel: true,
          onPressed: () =>
              AppNavigation.of(context)
                  .open(AppScreen.game.location(widget.record.id)),
        ),
      ],
    );
  }
}

bool get _onIphone => defaultTargetPlatform == TargetPlatform.iOS;

/// Whose game it is, and at the end who won.
class _ClipFoot extends ConsumerWidget {
  const _ClipFoot(this.showing, this.record);

  final Showing showing;
  final GameRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final view = ref.watch(replayProvider(showing));
    return view.isOver
        ? ReplayMark(
            title: words.headline(GameOutcome.ofRecord(record)).$2,
            detail: '${words.appTitle} · ${record.roomName}',
          )
        : ReplayMark(
            title: words.appTitle,
            detail: words.replayMark(record.roomName),
            progress: ReplayProgress(played: view.played, total: view.total),
          );
  }
}

/// How fast it plays, and how to film it.
class _ClipSetup extends ConsumerWidget {
  const _ClipSetup(this.record, this.onStart);

  final GameRecord record;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final steps = [
      (
        words.clipStepRecord,
        _onIphone ? words.clipRecordIphone : words.clipRecordAndroid,
      ),
      (words.clipStepStart, words.clipStartNote),
      (
        words.clipStepStop,
        _onIphone ? words.clipStopIphone : words.clipStopAndroid,
      ),
    ];
    return GamePage(
      title: words.clipShare,
      onBack: AppNavigation.of(context).back,
      maxWidth: Surfaces.sheetMaxWidth,
      child: GameCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Kicker(
              words.clipKick(words.gameName(record.game), record.roomName),
            ),
            CardTitle(words.clipShare),
            Lead(words.clipBody),
            SectionTitle(words.replaySpeed),
            ChoiceChips(
              options: words.replaySpeeds,
              value: ref.watch(replaySpeedProvider),
              onChanged: ref.read(replaySpeedProvider.notifier).choose,
            ),
            const SizedBox(height: Space.x16),
            NumberedSteps(steps),
            const SizedBox(height: Space.x16),
            GameButton(
              label: words.clipStart,
              kind: GameButtonKind.gold,
              icon: const GameIcon(GameIcons.replayPlay),
              fullWidth: true,
              onPressed: onStart,
            ),
          ],
        ),
      ),
    );
  }
}
