import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/friends/invite_friends_sheet.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// What a friend gets to read, with the link into the room.
String _textFor(AppLocalizations words, Room room) => words.inviteText(
  words.gameName(room.game),
  InviteLink.room(room.code),
  room.name,
);

/// Opens WhatsApp with an invite to [room], to pick who gets it.
Future<void> inviteOnWhatsApp(
  BuildContext context,
  WidgetRef ref,
  Room room,
) async {
  final words = AppLocalizations.of(context);
  final toasts = ref.read(toastsProvider.notifier);
  final sharing = ref.read(servicesProvider).sharing;
  if (await sharing.whatsApp(_textFor(words, room))) return;
  toasts.show(words.noWhatsApp, ToastKind.error);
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
    final sharing = ref.watch(servicesProvider).sharing;
    final toasts = ref.read(toastsProvider.notifier);
    final link = InviteLink.room(_room.code);
    final isGuest = ref.watch(accountProvider)?.isGuest ?? true;

    Future<void> copy(String text, String done) async {
      await sharing.copy(text);
      toasts.show(done, ToastKind.ok);
    }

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
        SmallNote(words.roomCode),
        BigCode(
          _room.code,
          label: words.roomCodeSpoken(_room.code.split('').join(' ')),
          onTap: () => unawaited(copy(_room.code, words.codeCopied)),
        ),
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
          onTap: () => unawaited(copy(link, words.linkCopied)),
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
                      from: _placeOf(context),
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

  static Rect? _placeOf(BuildContext context) =>
      switch (context.findRenderObject()) {
        final RenderBox box when box.hasSize =>
          box.localToGlobal(Offset.zero) & box.size,
        _ => null,
      };
}
