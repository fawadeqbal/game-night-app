import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/clubs/club_copies.dart';
import 'package:game_night/features/clubs/club_page.dart';
import 'package:game_night/features/clubs/club_words.dart';
import 'package:game_night/features/clubs/new_club_sheet.dart';
import 'package:game_night/features/home/join_sheet.dart';
import 'package:game_night/features/ranked/season_words.dart';
import 'package:game_night/l10n/failure_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The player's club or a way into one, finding others, and the month's best.
class ClubsScreen extends ConsumerWidget {
  const ClubsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    return GamePage(
      title: words.titleClubs,
      onBack: AppNavigation.of(context).back,
      maxWidth: GamePage.mid,
      onRefresh: () => Future.wait<void>([
        refreshAll(ref),
        ref.read(clubProvider(null).notifier).refresh(),
        ref.read(topClubsProvider.notifier).refresh(),
      ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          CopyArea(
            clubProvider(null),
            icon: GameIcons.menuClub,
            builder: (club) => club == null ? const _NoClub() : ClubPage(club),
          ),
          const _FindClub(),
          const _TopClubs(),
        ],
      ),
    );
  }
}

class _NoClub extends StatelessWidget {
  const _NoClub();

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          CardTitle(words.clubIntroTitle),
          Lead(words.clubIntroBody),
          GameButton(
            label: words.clubStart,
            kind: GameButtonKind.gold,
            onPressed: () => unawaited(showNewClubSheet(context)),
          ),
          GameButton(
            label: words.clubJoinCode,
            kind: GameButtonKind.secondary,
            fullWidth: true,
            onPressed: () => unawaited(showJoinSheet(context)),
          ),
        ],
      ),
    );
  }
}

class _FindClub extends ConsumerStatefulWidget {
  const _FindClub();

  @override
  ConsumerState<_FindClub> createState() => _FindClubState();
}

class _FindClubState extends ConsumerState<_FindClub> {
  final _text = TextEditingController();
  Timer? _typing;
  int _asked = 0;

  /// Null until something was looked for.
  Result<List<ClubBadge>>? _found;

  static const _pause = Duration(milliseconds: 250);
  static const _least = 2;

  @override
  void dispose() {
    _typing?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _onChanged(String _) {
    _typing?.cancel();
    _typing = Timer(_pause, () => unawaited(_find()));
  }

  Future<void> _find() async {
    final text = _text.text.trim();
    final turn = ++_asked;
    final found = text.length < _least
        ? null
        : await ref.read(servicesProvider).clubs.search(text);
    if (mounted && turn == _asked) setState(() => _found = found);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          SectionTitle(words.clubFind),
          GameField(
            isBare: true,
            label: words.clubFind,
            hint: words.clubFindHint,
            controller: _text,
            maxLength: 24,
            action: TextInputAction.search,
            onChanged: _onChanged,
          ),
          ...switch (_found) {
            null => const <Widget>[],
            Err(:final failure) => [Notice(words.problem(failure))],
            Ok(value: []) => [
              SmallNote(words.clubNoneFound, textAlign: TextAlign.center),
            ],
            Ok(:final value) => [
              for (final club in value)
                _row(context, club, words.clubMembers(club.members)),
            ],
          },
        ],
      ),
    );
  }
}

ClubRow _row(
  BuildContext context,
  ClubBadge club,
  String note, {
  ClubStanding? standing,
  bool isMine = false,
}) => ClubRow(
  key: ValueKey(club.id),
  emblem: club.emblem.art,
  name: club.name,
  tag: club.tag,
  note: note,
  place: standing?.place,
  points: standing == null ? null : '${standing.points}',
  isMine: isMine,
  onPressed: () =>
      AppNavigation.of(context).open(AppScreen.club.location(club.id)),
);

class _TopClubs extends ConsumerWidget {
  const _TopClubs();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final mine = ref.watch(clubProvider(null)).value?.badge.id;
    final month = SeasonMonth.at(ref.watch(servicesProvider).clock.now());
    return CopyArea(
      topClubsProvider,
      icon: GameIcons.menuClub,
      builder: (clubs) => GameCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x6,
          children: [
            SectionTitle(words.clubTop(words.seasonName(month))),
            if (clubs.isEmpty)
              SmallNote(words.clubTopNone, textAlign: TextAlign.center),
            for (final club in clubs)
              _row(
                context,
                club.badge,
                '${words.clubMembers(club.badge.members)} · '
                '${words.winsInGames('${club.games}', club.wins)}',
                standing: club,
                isMine: club.badge.id == mine,
              ),
          ],
        ),
      ),
    );
  }
}
