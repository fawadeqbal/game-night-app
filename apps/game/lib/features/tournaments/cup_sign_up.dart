import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/instant.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/friends/invite_links.dart';
import 'package:game_night/features/profile/open_player.dart';
import 'package:game_night/features/tournaments/cup_parts.dart';
import 'package:game_night/features/tournaments/cup_session.dart';
import 'package:game_night/features/tournaments/cup_settings.dart';
import 'package:game_night/features/tournaments/tournament_tile.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Before the draw: how others get in, who is in, and what will be played.
class CupSignUp extends StatelessWidget {
  const CupSignUp(this.code, this.cup, {super.key});

  final String code;
  final TournamentDetail cup;

  @override
  Widget build(BuildContext context) =>
      SideBySide(_Players(code, cup), CupSettings(code, cup));
}

class _Players extends ConsumerWidget {
  const _Players(this.code, this.cup);

  final String code;
  final TournamentDetail cup;

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    TournamentPlayer player,
  ) async {
    final words = AppLocalizations.of(context);
    final isSure = await showConfirmSheet(
      context,
      title: words.removePlayerAsk(player.name),
      body: words.cupRemoveBody,
      action: words.remove,
      cancel: words.keepThem,
    );
    if (!isSure || !context.mounted) return;
    final removed = ref.read(
      instantProvider.of((code, CupChoice.removed), const <String>{}),
    );
    await ref.read(cupProvider(code).notifier).choose(CupChoice.removed, {
      ...removed,
      player.userId,
    }, (cups, id) => cups.remove(id, player.userId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final me = ref.watch(accountProvider)?.id;
    final Tournament(:name, :maxPlayers, :hostId, :clubs) = cup.tournament;
    final players = cup.players;
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          SectionTitle(words.cupInvitePlayers),
          if (clubs != null)
            SmallNote(words.cupClubsCode(clubs.clubAName, clubs.clubBName)),
          SmallNote(words.cupCode),
          BigCode(
            code,
            label: words.cupCodeSpoken(code.split('').join(' ')),
            onTap: () => unawaited(copyText(ref, code, words.codeCopied)),
          ),
          InviteLinks(
            code: code,
            link: InviteLink.tournament(code),
            title: name,
            text: cupInviteText(words, cup.tournament),
            here: {for (final player in players) player.userId},
          ),
          const SizedBox(height: Space.x8),
          SectionTitle(
            words.rulePlayers,
            count: words.playersOf('${players.length}', '$maxPlayers'),
          ),
          FillBar((players.length / maxPlayers).clamp(0, 1), height: 10),
          for (final player in players)
            PlayerRow(
              key: ValueKey(player.userId),
              avatar: cup.avatarOf(player.userId, player.name),
              name: player.userId == me
                  ? words.nameYou(player.name)
                  : player.name,
              tag: cup.clubOf(player),
              onOpen: () => openPlayer(context, player.userId),
              trailing: player.userId == hostId
                  ? GoldPill(words.cupOrganiser)
                  : hostId == me
                  ? RemoveButton(
                      label: words.removePlayer(player.name),
                      onPressed: () => unawaited(_remove(context, ref, player)),
                    )
                  : null,
            ),
          if (players.length < maxPlayers)
            EmptyRow(
              players.length < 2
                  ? words.cupWaitingPlayers
                  : words.cupMoreCanJoin,
              trailing: InviteDot(
                label: words.inviteEmptySeat,
                onPressed: () => unawaited(
                  shareOnWhatsApp(
                    context,
                    ref,
                    cupInviteText(words, cup.tournament),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The organiser's button, or what everyone waits for.
class CupStart extends ConsumerStatefulWidget {
  const CupStart(this.code, this.cup, {super.key});

  final String code;
  final TournamentDetail cup;

  @override
  ConsumerState<CupStart> createState() => _CupStartState();
}

class _CupStartState extends ConsumerState<CupStart> {
  bool _isBusy = false;

  Future<void> _start() async {
    final toasts = ref.read(toastsProvider.notifier);
    setState(() => _isBusy = true);
    final result = await ref
        .read(cupProvider(widget.code).notifier)
        .ask((cups, id) => cups.start(id));
    if (result.failureOrNull case final failure?) toasts.showFailure(failure);
    if (mounted) setState(() => _isBusy = false);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final cup = widget.cup;
    final hostId = cup.tournament.hostId;
    if (hostId != ref.watch(accountProvider)?.id) {
      final host = cup.player(hostId ?? '')?.name;
      return WaitingStrip(words.cupWaitsForHost(host ?? words.cupTheOrganiser));
    }
    final clubs = cup.tournament.clubs;
    if (clubs != null &&
        (cup.sizeOf(clubs.clubAId) == 0 || cup.sizeOf(clubs.clubBId) == 0)) {
      return WaitingStrip(words.cupStartNeedsClubs);
    }
    if (cup.players.length < 2) return WaitingStrip(words.cupStartNeedsTwo);
    return GameButton(
      label: words.cupStart,
      kind: GameButtonKind.gold,
      busyLabel: _isBusy ? words.cupDrawing : null,
      onPressed: () => unawaited(_start()),
    );
  }
}
