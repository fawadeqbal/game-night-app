import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

typedef _Place = ({String code, String name, GameKind game, bool isTournament});

final _placesProvider =
    NotifierProvider.autoDispose<_Places, CopyView<List<_Place>>>(_Places.new);

/// Where a friend can be invited to: the player's open rooms, and the
/// tournaments they are in that still take players.
final class _Places extends LiveNotifier<List<_Place>> {
  @override
  Future<Result<List<_Place>>> ask() async {
    final Services(:rooms, :tournaments) = ref.read(servicesProvider);
    final (mine, cups) = await (
      rooms.mine(statuses: {RoomStatus.lobby, RoomStatus.finished}),
      tournaments.mine().load(),
    ).wait;
    if ((mine, cups) case (Err(:final failure), Err())) return Err(failure);
    return Ok([
      for (final room in mine.valueOrNull ?? const <RoomSummary>[])
        if (room.matchId == null && room.kind == RoomKind.casual)
          (
            code: room.code,
            name: room.name,
            game: room.game,
            isTournament: false,
          ),
      for (final cup in cups.valueOrNull ?? const <TournamentSummary>[])
        if (cup.tournament case Tournament(:final code?) && final tournament
            when tournament.status == TournamentStatus.registration &&
                cup.players < tournament.maxPlayers)
          (
            code: code,
            name: tournament.name,
            game: tournament.game,
            isTournament: true,
          ),
    ]);
  }
}

/// One friend, and the games they can be invited to.
Future<void> showInviteFriend(BuildContext context, Person friend) =>
    showGameSheet(context, builder: (_) => _InviteFriend(friend));

class _InviteFriend extends ConsumerStatefulWidget {
  const _InviteFriend(this.friend);

  final Person friend;

  @override
  ConsumerState<_InviteFriend> createState() => _InviteFriendState();
}

class _InviteFriendState extends ConsumerState<_InviteFriend> {
  final _invitedTo = <String>{};

  /// Shows at once; a failure takes it back.
  Future<void> _invite(String code) async {
    final toasts = ref.read(toastsProvider.notifier);
    setState(() => _invitedTo.add(code));
    final result = await ref
        .read(servicesProvider)
        .friends
        .invite(widget.friend.userId, code: code);
    if (result case Err(:final failure)) {
      if (mounted) setState(() => _invitedTo.remove(code));
      toasts.showFailure(failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final name = widget.friend.name;
    return GameSheet(
      title: words.inviteThem(name),
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          Lead(words.inviteThemNote),
          CopyArea(
            _placesProvider,
            icon: GameIcons.rooms,
            builder: (places) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.x8,
              children: [
                if (places.isEmpty)
                  SmallNote(words.inviteNowhere, textAlign: TextAlign.center),
                for (final place in places)
                  PlayerRow(
                    key: ValueKey(place.code),
                    avatar: GameIcon(
                      place.isTournament ? GameIcons.cup : GameIcons.play,
                      size: 24,
                      color: GameColors.of(context).ink,
                    ),
                    name: place.name,
                    detail: place.isTournament
                        ? words.inviteToTournament
                        : words.gameName(place.game),
                    trailing: _action(words, place),
                  ),
              ],
            ),
          ),
          GameButton(
            label: words.inviteNewRoom,
            kind: GameButtonKind.gold,
            onPressed: () =>
                AppNavigation.of(context).open(AppScreen.play.path),
          ),
        ],
      ),
    );
  }

  Widget _action(AppLocalizations words, _Place place) {
    final isInvited = _invitedTo.contains(place.code);
    return RowButton(
      label: isInvited ? words.invited : words.inviteVerb,
      spokenLabel: isInvited ? null : words.inviteToPlace(place.name),
      onPressed: isInvited ? null : () => unawaited(_invite(place.code)),
    );
  }
}
