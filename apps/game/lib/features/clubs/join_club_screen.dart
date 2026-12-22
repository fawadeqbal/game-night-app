import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/clubs/club_copies.dart';
import 'package:game_night/features/clubs/club_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

final _invitedProvider = NotifierProvider.autoDispose
    .family<_Invited, CopyView<ClubPreview?>, String>(_Invited.new);

final class _Invited extends LiveNotifier<ClubPreview?> {
  _Invited(this.code);

  final String code;

  @override
  Object get about => (runtimeType, code);

  @override
  Future<Result<ClubPreview?>> ask() =>
      ref.read(servicesProvider).clubs.preview(code);
}

/// The club behind an invite. One's own opens at once.
class JoinClubScreen extends ConsumerWidget {
  const JoinClubScreen(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    ref.listen(_invitedProvider(code), (_, now) {
      if (now.value?.isMember ?? false) {
        navigation.replace(AppScreen.clubs.path);
      }
    });
    return GamePage(
      title: words.titleClub,
      onBack: navigation.back,
      maxWidth: GamePage.mid,
      child: CopyArea(
        _invitedProvider(code),
        icon: GameIcons.menuClub,
        builder: (club) => club == null
            ? GameCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CardTitle(words.clubNotFound),
                    Lead(words.clubNoCode(code)),
                    GameButton(
                      label: words.titleClubs,
                      kind: GameButtonKind.gold,
                      onPressed: () => navigation.replace(AppScreen.clubs.path),
                    ),
                  ],
                ),
              )
            : _Invitation(club),
      ),
    );
  }
}

class _Invitation extends ConsumerStatefulWidget {
  const _Invitation(this.club);

  final ClubPreview club;

  @override
  ConsumerState<_Invitation> createState() => _InvitationState();
}

class _InvitationState extends ConsumerState<_Invitation> with Submitting {
  Future<void> _join() async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    final navigation = AppNavigation.of(context);
    final clubs = ref.read(servicesProvider).clubs;
    final isIn = await submit(
      () => changeClub(clubs, () => clubs.join(widget.club.code)),
    );
    if (!isIn) return;
    toasts.show(words.clubWelcome(widget.club.badge.name), ToastKind.ok);
    navigation.replace(AppScreen.clubs.path);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final c = GameColors.of(context);
    final ClubPreview(:badge, :inAClub) = widget.club;
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          Center(child: ClubArt(badge.emblem.art, size: ClubArt.big)),
          Text(
            words.clubInvited,
            textAlign: TextAlign.center,
            style: GameType.body(
              FontSizes.base,
              weight: GameFonts.extraBold,
            ).copyWith(color: c.muted),
          ),
          CardTitle(badge.name, textAlign: TextAlign.center),
          Center(child: ClubTag(badge.tag)),
          Lead(
            words.clubInvitedNote(words.clubMembers(badge.members)),
            textAlign: TextAlign.center,
          ),
          if (problem case final problem?) Notice(problem),
          if (inAClub) ...[
            NoteStrip(icon: GameIcons.lock, text: words.clubInOne),
            GameButton(
              label: words.clubMine,
              kind: GameButtonKind.gold,
              onPressed: () =>
                  AppNavigation.of(context).replace(AppScreen.clubs.path),
            ),
          ] else
            GameButton(
              label: words.clubJoin,
              kind: GameButtonKind.gold,
              busyLabel: isBusy ? words.cupJoining : null,
              onPressed: () => unawaited(_join()),
            ),
        ],
      ),
    );
  }
}
