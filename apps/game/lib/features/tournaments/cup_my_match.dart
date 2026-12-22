import 'package:flutter/widgets.dart';
import 'package:game_night/features/tournaments/cup_parts.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:game_night/l10n/tournament_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// What this player has to do in the tournament now, or wait for.
class CupMyMatch extends StatelessWidget {
  const CupMyMatch(this.cup, this.part, {required this.me, super.key});

  final TournamentDetail cup;
  final MyPart part;
  final String me;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final c = GameColors.of(context);
    String title(int round) => words.stageTitle(cup.stage(round));
    final children = switch (part) {
      MyMatchReady(:final match, :final left) => [
        _Words(
          [
            if (match.status != MatchStatus.playing)
              words.cupMatchReady
            else if (match.replays > 0)
              words.cupReplayOn
            else
              words.cupMatchOn,
            if (!cup.tournament.format.isKnockout) words.cupToPlay(left),
          ].join(' · '),
        ),
        LitTitle(title(match.round)),
        _faces(context, words, match),
        PlayMatchButton(match),
        _Words('${words.rulesLine(cup.tournament.rules)}. ${_howToWin(words)}'),
      ],
      MyMatchWaits(:final match) => [
        _Words(words.cupThrough),
        LitTitle(words.cupNext(words.stage(cup.stage(match.round)))),
        _faces(context, words, match),
        _Words(words.cupWaitsForOther),
      ],
      MyMatchesPlayed() => [
        _Words(words.cupAllPlayedKick),
        LitTitle(words.cupAllPlayed),
        _Words(words.cupWaitsForOthers),
      ],
      KnockedOut(:final round, :final match) => [
        _Words(words.cupKnockedOut),
        LitTitle(title(round)),
        if (_lostTo(words, match) case final text?) _Words(text),
      ],
    };
    return Center(
      child: LitCard(
        colors: (light: c.trophyHi, dark: c.trophy),
        isGrand: part is MyMatchReady,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x10,
          children: children,
        ),
      ),
    );
  }

  String _howToWin(AppLocalizations words) {
    final Tournament(:format, :game) = cup.tournament;
    if (!format.isKnockout) return words.cupTablePoints;
    return game == GameKind.doubleSix
        ? words.cupTieSuperOver
        : words.cupHigherGoesThrough;
  }

  Widget _faces(
    BuildContext context,
    AppLocalizations words,
    TournamentMatch match,
  ) {
    final (mine, theirs) = match.sidesOf(me);
    final size = MatchFace.faceSize(context);
    Widget face(MatchSide side) {
      final userId = side.userId;
      final name = words.cupSide(cup, match, first: side == match.first);
      return MatchFace(
        avatar: userId == null
            ? SearchingFace(size: size)
            : cup.avatarOf(userId, name, size: size, ring: MatchFace.ring),
        name: userId == me ? words.you : name,
        isWaiting: userId == null,
      );
    }

    return MatchFaces([face(mine), face(theirs)]);
  }

  /// Who went through instead, and by how much.
  String? _lostTo(AppLocalizations words, TournamentMatch? match) {
    if (match == null) return null;
    final (mine, theirs) = match.sidesOf(me);
    final winner = theirs.name ?? '';
    if (match.walkover) return words.cupLostWalkover(winner);
    return words.cupLostTo(
      winner,
      words.cupScoreTo('${theirs.score ?? 0}', '${mine.score ?? 0}'),
    );
  }
}

class _Words extends StatelessWidget {
  const _Words(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, textAlign: TextAlign.center);
}
