import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/features/local/local_session.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/local/local_words.dart';
import 'package:game_night/features/results/after_actions.dart';
import 'package:game_night/features/results/everyone_played.dart';
import 'package:game_night/features/results/game_hero.dart';
import 'package:game_night/features/results/results_session.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// The end of a game on this phone: the same as in a room, but it pays
/// nothing and nobody has to agree to play again.
class LocalResults extends ConsumerStatefulWidget {
  const LocalResults(this.result, {super.key});

  final GameResult result;

  @override
  ConsumerState<LocalResults> createState() => _LocalResultsState();
}

class _LocalResultsState extends ConsumerState<LocalResults> {
  GameResult get _result => widget.result;
  bool get _isPractice => _result.local == LocalMode.computer;

  /// On one phone someone here always won, unless nobody did.
  bool get _isCheer =>
      _isPractice ? _result.outcome.iWon : !_result.outcome.isTie;

  @override
  void initState() {
    super.initState();
    ref.read(buzzProvider)(_isCheer ? BuzzKind.heavy : BuzzKind.medium);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final page = ResultScaffold(
      title: _result.local!.title(words),
      onBack: navigation.back,
      hero: GameHero(_result),
      dock: ActionDock(
        note: _isPractice ? words.practiceIsFree : words.onePhoneIsFree,
        child: DockButton(
          label: words.rematch,
          onPressed: ref.read(localPlayProvider.notifier).playAgain,
        ),
      ),
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: Space.x10,
          runSpacing: Space.x10,
          children: [
            FeltPill(
              label: words.changeRules,
              icon: const GameIcon(GameIcons.swipeRules),
              onPressed: navigation.back,
            ),
            FeltPill(
              label: words.playFriends,
              icon: const GameIcon(GameIcons.resultLobby),
              onPressed: () => navigation.open(AppScreen.play.path),
            ),
            FeltPill(
              label: words.home,
              icon: const GameIcon(GameIcons.resultHome),
              onPressed: navigation.home,
            ),
            ShareResultPill(_result),
          ],
        ),
        EveryonePlayed(
          _result,
          userId: _isPractice ? _result.snapshot.players.first.userId : null,
          isBot: LocalTable.isBot,
        ),
      ],
    );
    return _isCheer ? Confetti(child: page) : page;
  }
}
