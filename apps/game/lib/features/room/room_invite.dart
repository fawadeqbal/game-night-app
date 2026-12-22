import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/sharing.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/friends/invite_friends_sheet.dart';
import 'package:game_night/features/room/room_line.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// What a friend gets to read, with the link into the room.
/// What a friend gets. [partnerAt] asks them to be a partner.
String inviteTextFor(
  AppLocalizations words, {
  required GameKind game,
  required String code,
  required String name,
  int? partnerAt,
}) => (partnerAt == null ? words.inviteText : words.invitePartnerText)(
  words.gameName(game),
  InviteLink.room(code, place: partnerAt),
  name,
);

String _textFor(AppLocalizations words, Room room, [int? partnerAt]) =>
    inviteTextFor(
      words,
      game: room.game,
      code: room.code,
      name: room.name,
      partnerAt: partnerAt,
    );

/// Opens WhatsApp with an invite to [room], to pick who gets it. It asks for
/// a partner when there is a place for one, [partnerAt].
Future<void> inviteOnWhatsApp(
  BuildContext context,
  WidgetRef ref,
  Room room, {
  int? partnerAt,
}) async {
  final words = AppLocalizations.of(context);
  final toasts = ref.read(toastsProvider.notifier);
  final sharing = ref.read(servicesProvider).sharing;
  if (await sharing.whatsApp(_textFor(words, room, partnerAt))) return;
  toasts.show(words.noWhatsApp, ToastKind.error);
}

Future<void> _copy(WidgetRef ref, String text, String done) async {
  final toasts = ref.read(toastsProvider.notifier);
  await ref.read(servicesProvider).sharing.copy(text);
  toasts.show(done, ToastKind.ok);
}

/// The room's name and code, and every way to bring a friend in.
class RoomInvite extends ConsumerWidget {
  const RoomInvite(this.lobby, {super.key});

  final Lobby lobby;

  Room get _room => lobby.room;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final c = GameColors.of(context);
    final isNearby = ref.watch(roomLineProvider(_room.code)).isNearby;
    final letters = _room.code.split('').join(' ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          words.gameLobby(words.gameName(_room.game)),
          style: GameType.body(
            FontSizes.base,
            weight: GameFonts.extraBold,
          ).copyWith(color: c.muted),
        ),
        CardTitle(_room.name),
        SmallNote(isNearby ? words.nearbyCode : words.roomCode),
        BigCode(
          _room.code,
          label: isNearby
              ? words.nearbyCodeSpoken(letters)
              : words.roomCodeSpoken(letters),
          onTap: () => unawaited(_copy(ref, _room.code, words.codeCopied)),
        ),
        if (isNearby) SmallNote(words.nearbyInvite) else _InviteLinks(lobby),
      ],
    );
  }
}

/// The link into the room, and who to send it to.
class _InviteLinks extends ConsumerWidget {
  const _InviteLinks(this.lobby);

  final Lobby lobby;

  Room get _room => lobby.room;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final c = GameColors.of(context);
    final sharing = ref.watch(servicesProvider).sharing;
    final link = InviteLink.room(_room.code);
    final isGuest = ref.watch(accountProvider)?.isGuest ?? true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          words.inviteWithLink,
          style: GameType.body(
            FontSizes.base,
            weight: GameFonts.extraBold,
          ).copyWith(color: c.ink),
        ),
        const SizedBox(height: Space.x10),
        LinkBox(
          link,
          label: words.copyLink,
          actionLabel: words.copyWord,
          onTap: () => unawaited(_copy(ref, link, words.linkCopied)),
        ),
        const SizedBox(height: Space.x8),
        Row(
          spacing: Space.x8,
          children: [
            Expanded(
              flex: 4,
              child: Builder(
                builder: (context) => GameButton(
                  label: words.share,
                  kind: GameButtonKind.secondary,
                  fullWidth: true,
                  icon: const GameIcon(GameIcons.swipeShare),
                  iconSize: 20,
                  onPressed: () => unawaited(
                    sharing.share(
                      _textFor(words, _room),
                      title: _room.name,
                      from: placeOf(context),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: GameButton(
                label: words.whatsApp,
                kind: GameButtonKind.whatsApp,
                fullWidth: true,
                icon: const GameIcon(GameIcons.whatsApp),
                iconSize: 20,
                onPressed: () =>
                    unawaited(inviteOnWhatsApp(context, ref, _room)),
              ),
            ),
          ],
        ),
        // Guests have no friends list.
        if (!isGuest) ...[
          const SizedBox(height: Space.x10),
          GameButton(
            label: words.inviteFriends,
            kind: GameButtonKind.accent,
            icon: const GameIcon(GameIcons.friends),
            iconSize: 20,
            onPressed: () => unawaited(
              showInviteFriends(
                context,
                code: _room.code,
                title: _room.name,
                here: {for (final player in lobby.players) player.userId},
              ),
            ),
          ),
        ],
      ],
    );
  }
}
