import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/tournament_words.dart';
import 'package:gn_domain/gn_domain.dart';

/// What to tell the player with [me] as a tournament goes from [before] to
/// [now]. Null when there is nothing to say.
String? cupNews(
  AppLocalizations words,
  TournamentDetail before,
  TournamentDetail now, {
  required String me,
}) {
  final was = before.tournament.status;
  final status = now.tournament.status;
  if (was == TournamentStatus.registration) {
    if (status == TournamentStatus.playing) return words.cupDrawMade;
    final known = {for (final player in before.players) player.userId};
    final joined = now.players
        .where((p) => p.userId != me && !known.contains(p.userId))
        .firstOrNull;
    return joined == null ? null : words.cupPlayerJoined(joined.name);
  }
  if (status != TournamentStatus.playing) return null;
  // A match is known by its place: an id can be hidden from a viewer.
  Set<(int, int)> places(bool Function(TournamentMatch match) test) => {
    for (final match in before.matches)
      if (test(match)) (match.round, match.slot),
  };
  final wasOpen = places((m) => m.isOpen);
  final ready = now.matches
      .where((m) => m.isOpen && m.has(me))
      .where((m) => !wasOpen.contains((m.round, m.slot)))
      .firstOrNull;
  if (ready != null) {
    return words.cupYourStageReady(words.stage(now.stage(ready.round)));
  }
  final wasLive = places((m) => m.status == MatchStatus.playing);
  final live = now
      .liveFor(me)
      .where((m) => !wasLive.contains((m.round, m.slot)))
      .firstOrNull;
  return live == null
      ? null
      : words.cupNowLive(live.first.name ?? '', live.second.name ?? '');
}
