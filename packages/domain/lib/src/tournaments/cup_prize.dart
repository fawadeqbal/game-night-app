import 'package:gn_domain/src/economy/rewards.dart';
import 'package:gn_domain/src/tournaments/bracket.dart';
import 'package:gn_domain/src/tournaments/tournament.dart';

/// What a finished tournament brought one of its players: the title, second
/// place, and everything it paid that hasn't been collected.
final class CupPrize {
  const CupPrize._(this.cup, this.items, {required this.isChampion});

  final TournamentDetail cup;
  final List<StashItem> items;

  /// Or the runner-up.
  final bool isChampion;

  int get coins => items.fold(0, (sum, item) => sum + item.reward.money.coins);
  int get gems => items.fold(0, (sum, item) => sum + item.reward.money.gems);

  /// The match that decided it. Only a knockout has one.
  TournamentMatch? get last =>
      cup.tournament.format.isKnockout && cup.tournament.rounds != null
      ? cup.matchesIn(cup.tournament.rounds!).firstOrNull
      : null;

  static const _prefixes = ['champion', 'prize'];

  /// The code of the tournament that paid [item]. Null for anything else.
  static String? codeOf(StashItem item) => switch (item.source.split(':')) {
    [final kind, final code] when _prefixes.contains(kind) => code,
    _ => null,
  };

  /// For how long a title is news when its prizes are collected already.
  static const _isNews = Duration(days: 1);

  /// Null when there is nothing to celebrate for [userId]. Second place is a
  /// moment only when it paid.
  static CupPrize? of(
    TournamentDetail cup, {
    required String userId,
    required List<StashItem> waiting,
    required DateTime now,
  }) {
    final Tournament(:status, :format, :championId, :finishedAt, :code) =
        cup.tournament;
    if (status != TournamentStatus.finished ||
        format == TournamentFormat.clubs) {
      return null;
    }
    final isChampion = championId == userId;
    final items = [
      for (final item in waiting)
        if (code != null && codeOf(item) == code) item,
    ];
    final isFresh = finishedAt != null && now.difference(finishedAt) < _isNews;
    if (items.isEmpty && !(isChampion && isFresh)) return null;
    return CupPrize._(cup, items, isChampion: isChampion);
  }
}
