import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/friends/invite_links.dart';
import 'package:game_night/features/friends/qr.dart';
import 'package:game_night/features/room/room_line.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// What a friend gets to read, with the link into the room. [partnerAt] asks them to be a partner.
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
}) => shareOnWhatsApp(
  context,
  ref,
  _textFor(AppLocalizations.of(context), room, partnerAt),
);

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
          onTap: () => unawaited(copyText(ref, _room.code, words.codeCopied)),
        ),
        if (isNearby) ...[
          SmallNote(words.nearbyInvite),
          const SizedBox(height: Space.x10),
          GameButton(
            label: words.qrShow,
            kind: GameButtonKind.secondary,
            fullWidth: true,
            icon: const GameIcon(QrSquare.icon),
            onPressed: () => unawaited(
              showQrSheet(
                context,
                link: InviteLink.nearby(_room.id, _room.code),
                title: _room.name,
                note: words.qrNearbyNote,
              ),
            ),
          ),
        ] else
          InviteLinks(
            code: _room.code,
            link: InviteLink.room(_room.code),
            title: _room.name,
            text: _textFor(words, _room),
            here: {for (final player in lobby.players) player.userId},
          ),
      ],
    );
  }
}
