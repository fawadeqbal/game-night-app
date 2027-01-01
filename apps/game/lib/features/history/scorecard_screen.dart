import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/history/saved_game_row.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/replay/saved_game_gate.dart';
import 'package:game_night/features/results/game_hero.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/features/results/share_result.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:game_night/l10n/tournament_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// A finished game in full: how it ended, the way back into it, and what
/// everyone did.
class ScorecardScreen extends StatelessWidget {
  const ScorecardScreen(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return SavedGameGate(
      id,
      title: words.titleGame,
      loading: words.cardLoading,
      none: (words.cardNone, words.cardNoneBody),
      builder: (game) {
        final (:record, :replay) = game;
        final play = playGames[record.game];
        final rounds = play?.rounds(record, words);
        return GamePage(
          title: words.titleGame,
          onBack: AppNavigation.of(context).back,
          maxWidth: GamePage.mid,
          actions: [
            FeltButton(
              label: words.shareResult,
              icon: const GameIcon(GameIcons.resultShare),
              showLabel: false,
              onPressed: () =>
                  showShareSheet(context, SharedGame.ofRecord(record, words)),
            ),
          ],
          child: LongColumn.page(
            spacing: Space.x16,
            children: [
              _RecordHero(record),
              if (replay != null) _WatchAgain(record.id),
              if (rounds != null && rounds.rows.isNotEmpty)
                _Rounds(record, rounds),
              if (play != null) _Moves(record, play),
            ],
          ),
        );
      },
    );
  }
}

/// The banner of the game, as the player who looks saw it end.
class _RecordHero extends ConsumerStatefulWidget {
  const _RecordHero(this.record);

  final GameRecord record;

  @override
  ConsumerState<_RecordHero> createState() => _RecordHeroState();
}

class _RecordHeroState extends ConsumerState<_RecordHero> {
  bool _showsRules = false;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final record = widget.record;
    final me = ref.watch(accountProvider.select((account) => account?.id));
    final outcome = GameOutcome.ofRecord(record, userId: me);
    final (tone, headline) = words.headline(outcome);
    final why = words.whyOutcome(outcome, record.game, how: '');
    final match = record.match;
    return ResultHero(
      tone: tone,
      headline: headline,
      subline: why.isEmpty ? null : why,
      gameName: words.gameName(record.game),
      gameArt: GameArt(record.game.look),
      place: record.round > 1
          ? words.gameOfRoom('${record.round}', record.roomName)
          : record.roomName,
      tag: switch (record.mode) {
        null => null,
        final mode => SavedGameTag(record, mode: mode),
      },
      players: [
        for (final side in outcome.sides)
          standOf(
            ref,
            words,
            record.game,
            side,
            me: outcome.mine,
            rules: record.rules,
          ),
      ],
      chips: [
        ResultChip(
          label: words.weekdayAndTime(record.finishedAt),
          icon: const GameIcon(GameIcons.scoreCal),
        ),
        if (record.minutes case final minutes?)
          ResultChip(
            label: words.minutesShort('$minutes'),
            icon: const GameIcon(GameIcons.scoreClock),
          ),
        ResultChip(
          label: words.rules,
          icon: const GameIcon(GameIcons.scoreInfo),
          selected: _showsRules,
          onPressed: () => setState(() => _showsRules = !_showsRules),
        ),
        if (match != null)
          ResultChip(
            label: '${match.tournament} · ${words.stageTitle(match.stage)}',
            icon: const GameIcon(GameIcons.trophy),
            onPressed: () =>
                AppNavigation.of(context)
                    .open(AppScreen.tournament.location(match.tournamentId)),
          ),
      ],
      footer: _showsRules ? FeltNote(words.rulesLine(record.rules)) : null,
    );
  }
}

class _WatchAgain extends StatelessWidget {
  const _WatchAgain(this.id);

  final String id;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    void open(AppScreen screen) =>
        AppNavigation.of(context).open(screen.location(id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x10,
      children: [
        GameButton(
          label: words.watchReplay,
          icon: const GameIcon(GameIcons.play),
          kind: GameButtonKind.gold,
          onPressed: () => open(AppScreen.replay),
        ),
        GameButton(
          label: words.clipShare,
          icon: const GameIcon(GameIcons.resultShare),
          kind: GameButtonKind.secondary,
          onPressed: () => open(AppScreen.clip),
        ),
      ],
    );
  }
}

Widget _avatarOf(GameRecordPlayer player, double size) => PlayerAvatar(
  userId: player.userId,
  name: player.name,
  seat: player.seat,
  size: size,
);

/// Everyone's rounds side by side.
class _Rounds extends StatelessWidget {
  const _Rounds(this.record, this.rounds);

  final GameRecord record;
  final CardRounds rounds;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final tones = {
      for (final (_, cells) in rounds.rows)
        for (final (_, tone) in cells) tone,
    };
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(rounds.title),
          ScoreTable(
            corner: rounds.corner,
            players: [
              for (final player in record.players)
                (_avatarOf(player, 30), firstNameOf(player.name)),
            ],
            rows: rounds.rows,
            totals: [
              (
                words.cardTotal,
                [
                  for (final player in record.players)
                    record.game.scoreText(player.score),
                ],
              ),
              (
                words.cardPlace,
                [
                  for (final player in record.players)
                    player.hasLeft ? '–' : words.place(player.rank),
                ],
              ),
            ],
          ),
          if (tones.length > 1 || !tones.contains(CardTone.plain))
            Padding(
              padding: const EdgeInsets.only(top: Space.x10),
              child: ToneLegend({
                if (tones.contains(CardTone.good))
                  CardTone.good: rounds.goodMeans,
                if (tones.contains(CardTone.bad)) CardTone.bad: rounds.badMeans,
              }),
            ),
        ],
      ),
    );
  }
}

/// What each player did, one player at a time.
class _Moves extends ConsumerStatefulWidget {
  const _Moves(this.record, this.play);

  final GameRecord record;
  final PlayGame play;

  @override
  ConsumerState<_Moves> createState() => _MovesState();
}

class _MovesState extends ConsumerState<_Moves> {
  /// Who was picked. Until then, who looks, or else the winner.
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final record = widget.record;
    if (record.players.every((player) => player.results.isEmpty)) {
      return const SizedBox.shrink();
    }
    final me = ref.watch(accountProvider.select((account) => account?.id));
    final shown = record.player(_picked ?? me ?? '') ?? record.players.first;
    final card = widget.play.card(record, shown, words);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x14,
      children: [
        FeltHeading(card.title),
        PlayerTabs<String>(
          value: shown.userId,
          onChanged: (id) => setState(() => _picked = id),
          players: [
            for (final player in record.players)
              (
                id: player.userId,
                avatar: _avatarOf(player, 34),
                name: player.name,
                score: record.game.scoreText(player.score),
              ),
          ],
        ),
        GameCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.x8,
            children: [
              StatGrid([
                for (final (value, label) in card.stats)
                  (value: value, label: label, isBest: false),
              ]),
              const SizedBox(height: Space.x4),
              if (card.lines.isEmpty)
                StatePanel(
                  icon: const GameIcon(GameIcons.games),
                  message: words.cardNoMoves,
                )
              else
                ...card.lines,
            ],
          ),
        ),
      ],
    );
  }
}
