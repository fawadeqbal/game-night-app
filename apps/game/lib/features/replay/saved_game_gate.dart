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

/// Opens the saved game [id], or says why it can't.
class SavedGameGate extends ConsumerWidget {
  const SavedGameGate(
    this.id, {
    required this.title,
    required this.loading,
    required this.none,
    required this.builder,
    super.key,
  });

  final String id;

  /// What the screen is called while there is no game to show.
  final String title;
  final String loading;

  /// For a game that isn't there, or isn't for this player to see.
  final (String title, String body) none;
  final Widget Function(SavedGame game) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    Widget page(Widget child) => GamePage(
      title: title,
      onBack: AppNavigation.of(context).back,
      centered: true,
      maxWidth: GamePage.mid,
      child: child,
    );
    return switch (ref.watch(savedGameProvider(id)).value) {
      null => page(LoadingDice(loading)),
      Ok(value: null) => _NoGame(bar: title, none: none),
      Ok(value: final game?) => builder(game),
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

/// A [SavedGameGate] for a screen that plays the game back.
class ReplayGate extends StatelessWidget {
  const ReplayGate(
    this.id, {
    required this.title,
    required this.builder,
    super.key,
  });

  final String id;
  final String title;
  final Widget Function(GameRecord record, GameReplay replay) builder;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final none = (words.replayNone, words.replayNoneBody);
    return SavedGameGate(
      id,
      title: title,
      loading: words.replayLoading,
      none: none,
      builder: (game) => switch (game) {
        (:final record, replay: final replay?) => builder(record, replay),
        (:final record, replay: null) => _NoGame(
          bar: title,
          none: record.game == GameKind.carrom
              ? (none.$1, words.replayNoneCarrom)
              : none,
        ),
      },
    );
  }
}

class _NoGame extends StatelessWidget {
  const _NoGame({required this.bar, required this.none});

  final String bar;
  final (String title, String body) none;

  @override
  Widget build(BuildContext context) => ClosedScreen(
    bar: bar,
    title: none.$1,
    body: none.$2,
    buttons: [
      GameButton(
        label: AppLocalizations.of(context).home,
        onPressed: AppNavigation.of(context).home,
      ),
    ],
  );
}
