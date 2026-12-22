import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/replay/replay_session.dart';
import 'package:game_night/features/shell/closed_screens.dart';
import 'package:game_night/l10n/failure_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Opens the saved game [id] for a screen that plays it back, or says why it
/// can't.
class SavedGameGate extends ConsumerWidget {
  const SavedGameGate(
    this.id, {
    required this.title,
    required this.builder,
    super.key,
  });

  final String id;

  /// What the screen is called while there is no game to show.
  final String title;
  final Widget Function(GameRecord record, GameReplay replay) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final back = AppNavigation.of(context).back;
    Widget page(Widget child) => GamePage(
      title: title,
      onBack: back,
      centered: true,
      maxWidth: GamePage.mid,
      child: child,
    );
    return switch (ref.watch(savedGameProvider(id)).value) {
      null => page(LoadingDice(words.replayLoading)),
      Ok(value: (:final record, replay: final replay?)) => builder(
        record,
        replay,
      ),
      Ok(:final value) => ClosedScreen(
        bar: title,
        title: words.replayNone,
        body: value?.record.game == GameKind.carrom
            ? words.replayNoneCarrom
            : words.replayNoneBody,
        buttons: [
          GameButton(
            label: words.home,
            onPressed: AppNavigation.of(context).home,
          ),
        ],
      ),
      Err(:final failure) => page(
        GameCard(
          child: StatePanel(
            icon: const GameIcon(GameIcons.replayPlay),
            message: words.problem(failure),
            isError: true,
            actionLabel: words.tryAgain,
            onAction: () => ref.invalidate(savedGameProvider(id)),
          ),
        ),
      ),
    };
  }
}
