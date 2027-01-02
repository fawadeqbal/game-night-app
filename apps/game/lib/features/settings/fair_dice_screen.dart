import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/connection.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/l10n/failure_words.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

typedef _Asked = ({GameKind? game, int days});

final _fairnessProvider = FutureProvider.autoDispose
    .family<Result<DiceFairness>, _Asked>((ref, asked) async {
      final result = await ref
          .watch(servicesProvider)
          .history
          .diceFairness(game: asked.game, days: asked.days);
      if (ref.mounted) ref.askAgainOnline(result);
      return result;
    });

/// How online rolls are made, and how often each face came up.
class FairDiceScreen extends ConsumerStatefulWidget {
  const FairDiceScreen({super.key});

  @override
  ConsumerState<FairDiceScreen> createState() => _FairDiceScreenState();
}

class _FairDiceScreenState extends ConsumerState<FairDiceScreen> {
  static const _all = 'all';

  _Asked _asked = (game: null, days: 30);

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return GamePage(
      title: words.menuFair,
      onBack: AppNavigation.of(context).back,
      maxWidth: GamePage.mid,
      onRefresh: () => ref.refresh(_fairnessProvider(_asked).future),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          GameCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionTitle(words.fairHowTitle),
                Text(words.fairHowBody),
                const SizedBox(height: Space.x8),
                SmallNote(words.fairHowNote),
                const SizedBox(height: Space.x8),
              ],
            ),
          ),
          GameTabs(
            tabs: {
              _all: words.allGames,
              // The others have no dice.
              for (final game in GameKind.values)
                if (game != GameKind.ticTacToe &&
                    game != GameKind.archery &&
                    !game.hasHands)
                  game.id: words.gameName(game),
            },
            value: _asked.game?.id ?? _all,
            onChanged: (id) => setState(
              () => _asked = (game: GameKind.fromId(id), days: _asked.days),
            ),
          ),
          FeltPills(
            options: {7: words.days7, 30: words.days30, 365: words.year1},
            value: _asked.days,
            onChanged: (days) =>
                setState(() => _asked = (game: _asked.game, days: days)),
          ),
          GameCard(child: _counts(words)),
        ],
      ),
    );
  }

  Widget _counts(AppLocalizations words) {
    final provider = _fairnessProvider(_asked);
    return switch (ref.watch(provider).value) {
      null => LoadingArea(height: 220, label: words.loading),
      Err(:final failure) => StatePanel(
        icon: const GameIcon(GameIcons.menuDice),
        message: words.problem(failure),
        isError: true,
        actionLabel: words.tryAgain,
        onAction: () => ref.invalidate(provider),
      ),
      Ok(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Verdict(value.everyone.verdict),
          const SizedBox(height: Space.x14),
          _Faces(switch (_asked.days) {
            7 => words.fairEveryone7,
            30 => words.fairEveryone30,
            _ => words.fairEveryoneYear,
          }, value.everyone),
          const SizedBox(height: Space.x16),
          _Faces(words.fairMine, value.mine),
          const SizedBox(height: Space.x16),
          SmallNote(words.fairLine),
        ],
      ),
    };
  }
}

class _Verdict extends StatelessWidget {
  const _Verdict(this.verdict);

  final FairnessVerdict verdict;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final (icon, text) = switch (verdict) {
      FairnessVerdict.tooFew => (GameIcons.scoreClock, words.fairTooFew),
      FairnessVerdict.fair => (GameIcons.resultCheck, words.fairLooksFair),
      FairnessVerdict.uneven => (GameIcons.search, words.fairUneven),
    };
    return NoteStrip(icon: icon, text: text);
  }
}

class _Faces extends StatelessWidget {
  const _Faces(this.title, this.counts);

  final String title;
  final List<int> counts;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final dice = counts.dice;
    final number = NumberFormat.decimalPattern('en');
    final percent = NumberFormat.decimalPercentPattern(
      locale: 'en',
      decimalDigits: 1,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.x8,
          children: [
            Expanded(child: SectionTitle(title)),
            if (dice > 0)
              SmallNote(words.diceCounted(dice, number.format(dice))),
          ],
        ),
        if (dice == 0)
          SmallNote(words.fairNone)
        else
          FaceBars(
            shares: counts.shares,
            labels: [for (final share in counts.shares) percent.format(share)],
          ),
      ],
    );
  }
}
