import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/sharing.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/friends/invite_friends_sheet.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// Opens WhatsApp with an invite, to pick who gets it.
Future<void> shareOnWhatsApp(
  BuildContext context,
  WidgetRef ref,
  String text,
) async {
  final words = AppLocalizations.of(context);
  final toasts = ref.read(toastsProvider.notifier);
  if (await ref.read(servicesProvider).sharing.whatsApp(text)) return;
  toasts.show(words.noWhatsApp, ToastKind.error);
}

/// Copies [text], and says it is [done].
Future<void> copyText(WidgetRef ref, String text, String done) async {
  final toasts = ref.read(toastsProvider.notifier);
  await ref.read(servicesProvider).sharing.copy(text);
  toasts.show(done, ToastKind.ok);
}

/// The link into a room, tournament or club, and who to send it to.
class InviteLinks extends ConsumerWidget {
  const InviteLinks({
    required this.code,
    required this.link,
    required this.title,
    required this.text,
    this.here,
    super.key,
  });

  final String code;
  final String link;

  /// Its name.
  final String title;

  /// What a friend gets to read, with the link in it.
  final String text;

  /// The players who are in it already. Null when friends can't be invited
  /// inside the game, such as to a club.
  final Set<String>? here;

  /// For a friend who sits right here.
  Future<void> _showQr(BuildContext context) => showGameSheet(
    context,
    builder: (context) {
      final words = AppLocalizations.of(context);
      return GameSheet(
        title: title,
        onClose: Navigator.of(context).pop,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: Space.x12,
          children: [
            QrSquare(link, label: words.qrOf(title)),
            Lead(words.qrNote),
          ],
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final c = GameColors.of(context);
    final sharing = ref.watch(servicesProvider).sharing;
    final isGuest = ref.watch(accountProvider)?.isGuest ?? true;
    final share = Builder(
      builder: (context) => GameButton(
        label: words.share,
        kind: GameButtonKind.secondary,
        fullWidth: true,
        icon: const GameIcon(GameIcons.swipeShare),
        iconSize: 20,
        onPressed: () => unawaited(
          sharing.share(text, title: title, from: placeOf(context)),
        ),
      ),
    );
    final whatsApp = GameButton(
      label: words.whatsApp,
      kind: GameButtonKind.whatsApp,
      fullWidth: true,
      icon: const GameIcon(GameIcons.whatsApp),
      iconSize: 20,
      onPressed: () => unawaited(shareOnWhatsApp(context, ref, text)),
    );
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
        Row(
          spacing: Space.x4,
          children: [
            Expanded(
              child: LinkBox(
                link,
                label: words.copyLink,
                actionLabel: words.copyWord,
                onTap: () => unawaited(copyText(ref, link, words.linkCopied)),
              ),
            ),
            GameIconButton(
              label: words.qrShow,
              icon: const GameIcon(QrSquare.icon),
              onPressed: () => unawaited(_showQr(context)),
            ),
          ],
        ),
        const SizedBox(height: Space.x8),
        if (isLargeText(context))
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.x8,
            children: [share, whatsApp],
          )
        else
          Row(
            spacing: Space.x8,
            children: [
              Expanded(flex: 4, child: share),
              Expanded(flex: 5, child: whatsApp),
            ],
          ),
        // Guests have no friends list.
        if (here case final here? when !isGuest) ...[
          const SizedBox(height: Space.x10),
          GameButton(
            label: words.inviteFriends,
            kind: GameButtonKind.accent,
            icon: const GameIcon(GameIcons.friends),
            iconSize: 20,
            onPressed: () => unawaited(
              showInviteFriends(context, code: code, title: title, here: here),
            ),
          ),
        ],
      ],
    );
  }
}
