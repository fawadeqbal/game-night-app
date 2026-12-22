import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// A match together with the tournament it is in.
@immutable
final class CupOfMatch {
  const CupOfMatch(this.cup, this.match);

  final TournamentDetail cup;
  final TournamentMatch match;

  Tournament get tournament => cup.tournament;

  /// What it came to for [me], or for someone who watched when null.
  MatchEnd endFor(String? me, {bool isTied = false}) =>
      MatchEnd.of(cup, match, userId: me, isTied: isTied);

  MatchStage get stage => cup.stage(match.round);
}

/// The tournament a match room is for, live for as long as the room is open.
/// Null until it is known.
final cupOfMatchProvider = Provider.autoDispose.family<CupOfMatch?, String>((
  ref,
  matchId,
) {
  final cup = ref.watch(matchCupProvider(matchId)).value;
  final match = cup?.matches.where((match) => match.id == matchId).firstOrNull;
  return cup == null || match == null ? null : CupOfMatch(cup, match);
});

final matchCupProvider = NotifierProvider.autoDispose
    .family<MatchCup, CopyView<TournamentDetail?>, String>(MatchCup.new);

final class MatchCup extends LiveNotifier<TournamentDetail?> {
  MatchCup(this.matchId);

  final String matchId;

  @override
  Object get about => (runtimeType, matchId);
  StreamSubscription<void>? _changes;

  TournamentsRepository get _cups => ref.read(servicesProvider).tournaments;

  @override
  Duration get every => const Duration(seconds: 20);

  @override
  CopyView<TournamentDetail?> build() {
    ref.onDispose(() {
      unawaited(_changes?.cancel());
      _changes = null;
    });
    return super.build();
  }

  @override
  Future<Result<TournamentDetail?>> ask() async {
    final result = await _cups.ofMatch(matchId);
    if (result.valueOrNull case final cup? when ref.mounted) {
      _changes ??= _cups
          .changes(cup.tournament.id)
          .listen((_) => unawaited(refresh()));
    }
    return result;
  }
}
