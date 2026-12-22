import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/features/clubs/club_copies.dart';
import 'package:game_night/features/clubs/club_page.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// The page of any club.
class ClubScreen extends ConsumerWidget {
  const ClubScreen(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    // One's own is kept up to date in one place.
    final isMine = ref.watch(clubProvider(null)).value?.badge.id == id;
    final copy = clubProvider(isMine ? null : id);
    return GamePage(
      title: words.titleClub,
      onBack: AppNavigation.of(context).back,
      maxWidth: GamePage.mid,
      onRefresh: ref.read(copy.notifier).refresh,
      child: CopyArea(
        copy,
        icon: GameIcons.menuClub,
        builder: (club) => club == null
            ? GameCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CardTitle(words.clubNotFound),
                    Lead(words.clubMayHaveClosed),
                  ],
                ),
              )
            : ClubPage(club),
      ),
    );
  }
}
