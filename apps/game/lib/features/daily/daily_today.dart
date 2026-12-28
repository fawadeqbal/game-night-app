import 'package:flutter/widgets.dart';
import 'package:game_night/features/daily/daily_share.dart';
import 'package:game_night/features/daily/daily_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Today's shot: its board, what to do, and how the player did so far.
class DailyToday extends StatelessWidget {
  const DailyToday(this.daily, {required this.shot, super.key});

  final DailyShots daily;
  final DailyShot shot;

  static const double _board = 250;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final c = GameColors.of(context);
    final best = daily.best;
    final hasPlayed = daily.tries.isNotEmpty;
    TextStyle quiet(Color color) => GameType.body(
      FontSizes.body,
      weight: GameFonts.bold,
      height: 1.35,
    ).copyWith(color: color);
    return GameCard(
      child: Column(
        spacing: Space.x12,
        children: [
          Kicker('${words.dailyName(shot)} · ${words.dailyDay(shot)}'),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _board),
            child: AspectRatio(
              aspectRatio: 1,
              child: CarromBoardView(
                side: 0,
                shooter: 0,
                team: 0,
                pieces: shot.pieces,
                pose: null,
                label: words.dailyTask(shot),
              ),
            ),
          ),
          if (best != null) ...[
            Semantics(
              label: words.trnStars(best.stars),
              child: StarRow(stars: best.stars, size: 40),
            ),
            Text(
              words.dailyResult(best),
              textAlign: TextAlign.center,
              style: GameType.display(
                FontSizes.h3,
                letterSpacing: 0,
              ).copyWith(color: c.ink),
            ),
            if (daily.canPlay)
              Text(
                words.dlyBeat(daily.triesLeft),
                textAlign: TextAlign.center,
                style: quiet(c.muted),
              ),
          ] else ...[
            Text(
              hasPlayed && !daily.canPlay
                  ? words.dlyMissed
                  : words.dailyTask(shot),
              textAlign: TextAlign.center,
              style: GameType.display(
                FontSizes.h3,
                letterSpacing: 0,
              ).copyWith(color: c.ink, height: 1.2),
            ),
            if (daily.canPlay) ...[
              Text(
                hasPlayed ? words.dailyHint(shot) : words.dlyRules,
                textAlign: TextAlign.center,
                style: quiet(c.muted),
              ),
              if (daily.coins > 0)
                CoinText(
                  words.dlyPays(CoinText.amount(daily.coins)),
                  style: quiet(c.ink),
                ),
            ] else
              Text(
                words.dlyMissedNote,
                textAlign: TextAlign.center,
                style: quiet(c.muted),
              ),
          ],
          if (best != null || hasPlayed && !daily.canPlay)
            DailyShare(shot, best: best),
        ],
      ),
    );
  }
}
