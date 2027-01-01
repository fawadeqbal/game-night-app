import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/sharing.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

extension MarkOf on GameOutcome {
  /// Someone who left has lost.
  GameMark get mark => switch (result) {
    OutcomeFor.win => GameMark.win,
    OutcomeFor.tie => GameMark.draw,
    _ => GameMark.loss,
  };
}

extension HistoryWords on AppLocalizations {
  String markWord(GameMark mark) => switch (mark) {
    GameMark.win => markWin,
    GameMark.draw => markDraw,
    GameMark.loss => markLoss,
  };

  String modeName(RecordMode mode) => switch (mode) {
    RecordMode.coins => coinTable,
    RecordMode.friendly => friendly,
    RecordMode.ranked => titleRanked,
    RecordMode.tournament => titleTournament,
  };
}

/// How a saved game was set up. A coin table shows its stake.
class SavedGameTag extends StatelessWidget {
  const SavedGameTag(this.record, {required this.mode, super.key});

  final GameRecord record;
  final RecordMode mode;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final stake = mode == RecordMode.coins && record.stake > 0;
    return GameTag(
      label: stake ? formatShort(record.stake) : words.modeName(mode),
      icon: stake ? const CoinIcon(size: 14) : null,
      tone: switch (mode) {
        RecordMode.coins => GameTagTone.coins,
        RecordMode.friendly => GameTagTone.friendly,
        RecordMode.ranked => GameTagTone.ranked,
        RecordMode.tournament => GameTagTone.tournament,
      },
    );
  }
}

/// A saved game in a list, as the player it was read for saw it end. Leads to
/// its scorecard; a swipe replays or shares it.
class SavedGameRow extends ConsumerWidget {
  const SavedGameRow(this.record, this.outcome, {super.key});

  final GameRecord record;
  final GameOutcome outcome;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final mine = outcome.mine;
    final others = [
      for (final side in outcome.sides)
        if (side != mine) ...side.players,
    ];
    final sides = outcome.sides.length;
    final mark = outcome.mark;
    final place = mine != null && sides > 2
        ? words.placeOf('$sides', words.place(mine.place))
        : null;
    final best = outcome.sides.where((side) => side != mine).firstOrNull;
    final names = [
      for (final player in others.take(2)) firstNameOf(player.name),
    ].join(', ');
    final time = words.timeOfDay(record.finishedAt);
    final unit = words.unitOf(record.game, record.rules);
    final scoreOf = record.game.scoreText;
    return SwipeActions(
      start: [
        SwipeAction(
          label: words.replayVerb,
          icon: GameIcons.replayPlay,
          tone: SwipeTone.gray,
          onSelected: () =>
              AppNavigation.of(context)
                  .open(AppScreen.replay.location(record.id)),
        ),
      ],
      end: [
        SwipeAction(
          label: words.shareVerb,
          icon: GameIcons.swipeShare,
          tone: SwipeTone.blue,
          onSelected: () => unawaited(
            ref
                .read(servicesProvider)
                .sharing
                .share(
                  words.shareScorecard(InviteLink.game(record.id)),
                  title: words.titleGame,
                  from: placeOf(context),
                ),
          ),
        ),
      ],
      child: GameRow(
        mark: mark,
        result: words.markWord(mark),
        place: place,
        art: record.game.look,
        game: '${words.gameShort(record.game)} · $time',
        tag: switch (record.mode) {
          null => null,
          final mode => SavedGameTag(record, mode: mode),
        },
        avatars: [
          for (final player in others.take(3))
            PlayerAvatar(
              userId: player.userId,
              name: player.name,
              seat: player.seat,
              size: 30,
            ),
        ],
        opponents: others.length > 2 ? '$names +${others.length - 2}' : names,
        score: mine == null ? '–' : scoreOf(mine.score),
        otherScore: best == null ? null : scoreOf(best.score),
        unit: unit,
        spokenLabel: [
          words.markWord(mark),
          ?place,
          words.gameName(record.game),
          words.againstThem(words.listed([for (final p in others) p.name])),
          if (mine != null && best != null)
            words.scoreTo(scoreOf(mine.score), scoreOf(best.score)),
          time,
        ].join(', '),
        onPressed: () =>
            AppNavigation.of(context).open(AppScreen.game.location(record.id)),
      ),
    );
  }
}
