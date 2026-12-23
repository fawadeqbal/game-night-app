import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/connection.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/features/shell/closed_screens.dart';
import 'package:game_night/l10n/failure_words.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// What a shared code is for.
sealed class Invited {
  const Invited();
}

final class InvitedToRoom extends Invited {
  const InvitedToRoom(this.room);

  final RoomPreview room;
}

/// The code belongs to another screen: a tournament, a club, or a room the
/// player is in already.
final class InvitedElsewhere extends Invited {
  const InvitedElsewhere(this.location);

  final String location;
}

final class InvitedNowhere extends Invited {
  const InvitedNowhere();
}

/// Rooms, tournaments and clubs share one kind of code, so each is asked in
/// turn. A room comes first: it is what most codes are for.
final _invitedProvider = FutureProvider.autoDispose
    .family<Result<Invited>, String>((ref, code) async {
      final services = ref.watch(servicesProvider);
      Future<Result<Invited>> look() async {
        final room = await services.rooms.preview(code);
        if (room.failureOrNull case final failure?) return Err(failure);
        if (room.valueOrNull case final room?) {
          return Ok(
            room.joined
                ? InvitedElsewhere(AppScreen.room.location(room.code))
                : InvitedToRoom(room),
          );
        }
        final (cup, club) = await (
          services.tournaments.preview(code),
          services.clubs.preview(code),
        ).wait;
        if (cup.valueOrNull case final cup?) {
          return Ok(InvitedElsewhere(AppScreen.tournament.location(cup.code)));
        }
        if (club.valueOrNull case final club?) {
          return Ok(InvitedElsewhere(AppScreen.joinClub.location(club.code)));
        }
        final failure = cup.failureOrNull ?? club.failureOrNull;
        return failure == null ? const Ok(InvitedNowhere()) : Err(failure);
      }

      final result = await look();
      if (ref.mounted) ref.askAgainOnline(result);
      return result;
    });

/// Someone shared a code: what it is for, and one button to be in.
class JoinScreen extends ConsumerWidget {
  const JoinScreen(this.code, {this.place, super.key});

  final String code;

  /// Where to sit in a team game, for someone asked to be a partner.
  final int? place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = _invitedProvider(code);
    ref.listen(provider, (_, invited) {
      if (invited.value case Ok(value: InvitedElsewhere(:final location))) {
        AppNavigation.of(context).replace(location, isSeamless: true);
      }
    });
    final words = AppLocalizations.of(context);
    void askAgain() => ref.invalidate(provider);
    return switch (ref.watch(provider).value) {
      Ok(value: InvitedToRoom(:final room)) => _RoomInvitation(
        room,
        place: place,
        onCheckAgain: askAgain,
      ),
      Ok(value: InvitedNowhere()) => ClosedScreen(
        bar: words.titleJoin,
        title: words.codeNotFound,
        body: words.codeNotFoundBody(code),
        buttons: [
          GameButton(
            label: words.goHome,
            kind: GameButtonKind.gold,
            onPressed: AppNavigation.of(context).home,
          ),
        ],
      ),
      Err(:final failure) => ClosedScreen(
        bar: words.titleJoin,
        title: words.somethingWrong,
        body: words.problem(failure),
        buttons: [
          GameButton(
            label: words.tryAgain,
            kind: GameButtonKind.gold,
            onPressed: askAgain,
          ),
        ],
      ),
      _ => GamePage(
        title: words.titleJoin,
        onBack: AppNavigation.of(context).back,
        centered: true,
        child: LoadingDie(words.lookingForCode(code)),
      ),
    };
  }
}

class _RoomInvitation extends ConsumerStatefulWidget {
  const _RoomInvitation(this.room, {required this.onCheckAgain, this.place});

  final RoomPreview room;
  final int? place;
  final VoidCallback onCheckAgain;

  @override
  ConsumerState<_RoomInvitation> createState() => _RoomInvitationState();
}

class _RoomInvitationState extends ConsumerState<_RoomInvitation>
    with Submitting {
  Future<void> _join() async {
    final navigation = AppNavigation.of(context);
    final code = widget.room.code;
    final rooms = ref.read(servicesProvider).rooms;
    final isIn = await submit(() async {
      final joined = await rooms.join(code);
      if (joined.isOk) await _sit(rooms);
      return joined;
    });
    if (isIn) navigation.replace(AppScreen.room.location(code));
  }

  /// They are in either way: when someone else sits there by now, the lobby
  /// shows what is free.
  Future<void> _sit(RoomsRepository rooms) async {
    final place = widget.place;
    if (place == null || !widget.room.rules.hasTeams) return;
    final snapshot = (await rooms.load(widget.room.code)).valueOrNull;
    if (snapshot != null) await rooms.takeSeat(snapshot.room.id, place);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final c = GameColors.of(context);
    final room = widget.room;
    final isFull = room.players >= room.maxPlayers;
    final isOpen = room.status == RoomStatus.lobby && !isFull;
    return GamePage(
      title: words.titleJoin,
      onBack: AppNavigation.of(context).back,
      maxWidth: GamePage.mid,
      child: GameCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GameBanner(room.game.look),
            const SizedBox(height: Space.x10),
            Text(
              words.invitedYouTo(room.hostName ?? words.aFriend),
              textAlign: TextAlign.center,
              style: GameType.body(
                FontSizes.base,
                weight: GameFonts.extraBold,
              ).copyWith(color: c.muted),
            ),
            const SizedBox(height: Space.x4),
            CardTitle(room.name, textAlign: TextAlign.center),
            Lead(
              [
                words.gameName(room.game),
                words.rulesLine(room.rules),
                words.playersOfMost('${room.players}', '${room.maxPlayers}'),
              ].join(' · '),
              textAlign: TextAlign.center,
            ),
            if (problem case final problem?) Notice(problem),
            if (isOpen)
              GameButton(
                label: words.joinRoom,
                kind: GameButtonKind.gold,
                busyLabel: isBusy ? words.joiningRoom : null,
                onPressed: () => unawaited(_join()),
              )
            else ...[
              WaitingStrip(isFull ? words.roomFull : words.roomStarted),
              const SizedBox(height: Space.x12),
              GameButton(
                label: words.startYourOwn,
                kind: GameButtonKind.gold,
                onPressed: () =>
                    AppNavigation.of(context)
                        .replace(AppScreen.newRoom.location(room.game.id)),
              ),
              const SizedBox(height: Space.x10),
              GameButton(
                label: words.checkAgain,
                kind: GameButtonKind.secondary,
                fullWidth: true,
                onPressed: widget.onCheckAgain,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
