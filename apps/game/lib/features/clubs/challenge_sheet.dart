import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/clubs/club_copies.dart';
import 'package:game_night/features/rules/rules_sheet.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// A match of the player's own club against [club].
Future<void> showChallengeSheet(BuildContext context, ClubBadge club) =>
    showGameSheet(context, builder: (_) => _Challenge(club));

class _Challenge extends ConsumerStatefulWidget {
  const _Challenge(this.club);

  final ClubBadge club;

  @override
  ConsumerState<_Challenge> createState() => _ChallengeState();
}

class _ChallengeState extends ConsumerState<_Challenge> with Submitting {
  late final List<GameKind> _games = ref
      .read(configProvider)
      .gamesFor(PlayMode.tournament);
  late GameRules _rules = GameRules.of(
    _games.firstOrNull ?? GameKind.doubleSix,
  );

  Future<void> _create() async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    final navigation = AppNavigation.of(context);
    String? code;
    final isMade = await submit(() async {
      final clubs = ref.read(servicesProvider).clubs;
      final result = await changeClub(
        clubs,
        () => clubs.challenge(widget.club.id, _rules),
      );
      code = result.valueOrNull;
      return result;
    });
    if (!isMade || code == null) return;
    toasts.show(words.clubMatchMade, ToastKind.ok);
    navigation.open(AppScreen.tournament.location(code!));
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return GameSheet(
      title: words.clubChallenge(widget.club.name),
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          Lead(words.clubChallengeNote),
          ChoiceField(
            label: words.titleChooseGame,
            options: {for (final game in _games) game: words.gameName(game)},
            value: _rules.game,
            // Every game has rules of its own.
            onChanged: (game) => setState(() => _rules = GameRules.of(game)),
          ),
          ChosenRow.setting(
            picture: const GameIcon(GameIcons.swipeRules),
            title: words.rules,
            detail: words.rulesLine(_rules),
            actionLabel: words.customize,
            onAction: () => unawaited(
              showRulesSheet(
                context,
                rules: _rules,
                onSaved: (rules) => setState(() => _rules = rules),
              ),
            ),
          ),
          if (problem case final problem?) Notice(problem),
          GameButton(
            label: words.clubMatchCreate,
            kind: GameButtonKind.gold,
            busyLabel: isBusy ? words.cupCreating : null,
            onPressed: () => unawaited(_create()),
          ),
        ],
      ),
    );
  }
}
