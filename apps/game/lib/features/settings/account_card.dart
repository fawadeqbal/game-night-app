import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/settings/delete_account_sheet.dart';
import 'package:game_night/features/settings/name_sheet.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Who is signed in, and the way out.
class AccountCard extends ConsumerWidget {
  const AccountCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final account = ref.watch(accountProvider);
    final isGuest = account?.isGuest ?? false;
    final auth = ref.watch(servicesProvider).auth;
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(words.account),
          _Who(
            name: account?.name ?? '',
            detail: isGuest ? words.guestAccount : account?.email ?? '',
          ),
          const SizedBox(height: Space.x16),
          if (isGuest) ...[
            GameButton(
              label: words.saveProgress,
              kind: GameButtonKind.gold,
              onPressed: () =>
                  AppNavigation.of(context).open(AppScreen.save.path),
            ),
            const SizedBox(height: Space.x10),
          ],
          GameButton(
            label: words.changeName,
            kind: GameButtonKind.secondary,
            fullWidth: true,
            icon: const GameIcon(GameIcons.pen),
            iconSize: 18,
            onPressed: () => unawaited(showNameSheet(context)),
          ),
          const SizedBox(height: Space.x10),
          GameButton(
            label: words.signOut,
            kind: GameButtonKind.dangerSmall,
            onPressed: () => unawaited(
              isGuest ? _showGuestSignOut(context) : auth.signOut(),
            ),
          ),
          Center(
            child: LinkButton(
              words.accountDelete,
              isSmall: true,
              onPressed: () => unawaited(showDeleteAccountSheet(context)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Who extends StatelessWidget {
  const _Who({required this.name, required this.detail});

  final String name;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return MergeSemantics(
      child: Row(
        spacing: Space.x12,
        children: [
          const ExcludeSemantics(child: MyAvatar(size: 52)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GameType.body(
                    FontSizes.base,
                    weight: GameFonts.bold,
                  ).copyWith(color: c.ink),
                ),
                Text(
                  detail,
                  style: GameType.body(
                    FontSizes.label,
                    weight: GameFonts.bold,
                  ).copyWith(color: c.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A guest who signs out can't come back, so they are told what goes.
Future<void> _showGuestSignOut(BuildContext context) =>
    showGameSheet(context, builder: (_) => const _GuestSignOut());

class _GuestSignOut extends ConsumerWidget {
  const _GuestSignOut();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final progress = ref.watch(progressProvider).value?.value;
    return GameSheet(
      title: words.guestOutTitle,
      onClose: () => Navigator.of(context).pop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          Lead(
            words.guestOutBody(
              formatShort(progress?.balance.coins ?? 0),
              progress?.level ?? 1,
            ),
          ),
          GameButton(
            label: words.guestOutSaveFirst,
            kind: GameButtonKind.gold,
            onPressed: () =>
                AppNavigation.of(context).open(AppScreen.save.path),
          ),
          GameButton(
            label: words.guestOutLose,
            kind: GameButtonKind.danger,
            onPressed: () {
              Navigator.of(context).pop();
              unawaited(ref.read(servicesProvider).auth.signOut());
            },
          ),
        ],
      ),
    );
  }
}
