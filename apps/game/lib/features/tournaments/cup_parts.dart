import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/tournament_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// How a tournament stands, as a tag.
CupTag cupStatusTag(AppLocalizations words, TournamentStatus status) =>
    switch (status) {
      TournamentStatus.registration => CupTag(
        words.cupSignUpOpen,
        look: CupTagLook.signUp,
      ),
      TournamentStatus.playing => CupTag(words.cupLive, look: CupTagLook.live),
      TournamentStatus.finished => CupTag(words.cupFinished),
    };

extension CupPlayers on TournamentDetail {
  /// A player keeps one colour all over the tournament.
  PlayerAvatar avatarOf(
    String userId,
    String name, {
    double size = 36,
    AvatarRing? ring,
  }) => PlayerAvatar(
    userId: userId,
    name: name,
    seat: _seatOf(userId),
    size: size,
    ring: ring,
  );

  /// Null for someone who isn't in it any more.
  int? _seatOf(String userId) {
    final at = players.indexWhere((player) => player.userId == userId);
    return at < 0 ? null : at;
  }

  /// How many play for the club with [clubId].
  int sizeOf(String clubId) =>
      players.where((player) => player.clubId == clubId).length;

  /// The club of [player] when it is club against club, by its short name
  /// when it has one, such as the "ABC" of "Aces [ABC]".
  String? clubOf(TournamentPlayer player) {
    final clubs = tournament.clubs;
    if (clubs == null) return null;
    final name = player.clubId == clubs.clubAId
        ? clubs.clubAName
        : clubs.clubBName;
    return RegExp(r'\[(\w+)\]$').firstMatch(name)?.group(1) ?? name;
  }
}

extension CupWords on AppLocalizations {
  /// The name on one side of [match], or who may still come there.
  String cupSide(
    TournamentDetail cup,
    TournamentMatch match, {
    required bool first,
  }) {
    final side = first ? match.first : match.second;
    if (side.name case final name?) return name;
    if (match.status == MatchStatus.bye) return cupBye;
    final from = cup.feederOf(match, first: first);
    if (from == null) return cupTbd;
    return switch ((from.first.name, from.second.name)) {
      (final a?, final b?) => cupEither(a, b),
      _ => cupWinnerOf(stage(cup.stage(from.round))),
    };
  }
}

/// Opens the room of this player's [match], which the first of the two makes.
class PlayMatchButton extends ConsumerStatefulWidget {
  const PlayMatchButton(this.match, {super.key});

  final TournamentMatch match;

  @override
  ConsumerState<PlayMatchButton> createState() => _PlayMatchButtonState();
}

class _PlayMatchButtonState extends ConsumerState<PlayMatchButton> {
  bool _isBusy = false;

  Future<void> _play(String id) async {
    final navigation = AppNavigation.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    setState(() => _isBusy = true);
    final room = await ref.read(servicesProvider).tournaments.matchRoom(id);
    if (!mounted) return;
    setState(() => _isBusy = false);
    switch (room) {
      case Ok(value: final code):
        navigation.open(AppScreen.room.location(code));
      case Err(:final failure):
        toasts.showFailure(failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final id = widget.match.id;
    return GameButton(
      label: widget.match.roomId == null
          ? words.cupPlayMatch
          : words.cupGoToMatch,
      kind: GameButtonKind.gold,
      busyLabel: _isBusy ? words.cupOpeningMatch : null,
      onPressed: id == null ? null : () => unawaited(_play(id)),
    );
  }
}
