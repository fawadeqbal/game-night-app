import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/features/auth/perks.dart';
import 'package:game_night/l10n/failure_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:material_ui/material_ui.dart';

/// The one thing a new player is asked, and the last step of saving a guest.
class NameScreen extends ConsumerStatefulWidget {
  const NameScreen({super.key});

  @override
  ConsumerState<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends ConsumerState<NameScreen>
    with Submitting<NameScreen> {
  late final Account? _account = ref.read(accountProvider);
  late final bool _isUpgrade = _account?.upgrading ?? false;
  late final _name = TextEditingController(text: _chosen ?? '');

  /// The name a guest gave with their email.
  String? get _chosen {
    final name = _account?.chosenName;
    return name == null || PlayerName.isGuestName(name) ? null : name;
  }

  @override
  void initState() {
    super.initState();
    // Nothing left to ask.
    if (_isUpgrade && _chosen != null) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_save());
      });
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final words = AppLocalizations.of(context);
    final name = _name.text.trim();
    if (PlayerName.check(name) case final wrong?) {
      return showProblem(words.nameProblem(wrong));
    }
    final navigator = Navigator.of(context, rootNavigator: true);
    final isSaved = await submit(
      () => ref.read(servicesProvider).auth.setName(name),
    );
    if (!isSaved || !_isUpgrade) return;
    // Once home is there.
    await SchedulerBinding.instance.endOfFrame;
    if (navigator.mounted) {
      ref.read(buzzProvider)(BuzzKind.heavy);
      await _showWelcome(navigator.context, name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return WelcomePage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: GameIcon(GameIcons.star, size: 44, color: GameColors.gold),
          ),
          const SizedBox(height: Space.x6),
          CardTitle(_isUpgrade ? words.savedTitle : words.nameTitle),
          Lead(_isUpgrade ? words.savedBody : words.nameBody),
          if (problem case final problem?) Notice(problem),
          GameField(
            label: words.yourName,
            controller: _name,
            hint: words.nameHint,
            maxLength: PlayerName.maxLength,
            autofocus: true,
            action: TextInputAction.done,
            autofill: const [AutofillHints.nickname],
            capitalization: TextCapitalization.words,
            enabled: !isBusy,
            onSubmitted: _save,
          ),
          GameButton(
            label: _isUpgrade ? words.done : words.letsPlay,
            kind: GameButtonKind.gold,
            busyLabel: isBusy ? words.pleaseWait : null,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

Future<void> _showWelcome(BuildContext context, String name) => showGameSheet(
  context,
  builder: (context) {
    final words = AppLocalizations.of(context);
    void go(AppScreen screen) => AppNavigation.of(context).open(screen.path);
    return GameSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          const Center(
            child: GameIcon(GameIcons.trophy, size: 44, color: GameColors.gold),
          ),
          CardTitle(words.welcomeName(name), textAlign: TextAlign.center),
          Lead(words.welcomeBody, textAlign: TextAlign.center),
          PerkList(words.savedPerks, isNew: true),
          const SizedBox(height: Space.x6),
          GameButton(
            label: words.playRanked,
            kind: GameButtonKind.gold,
            onPressed: () => go(AppScreen.ranked),
          ),
          GameButton(
            label: words.findFriends,
            onPressed: () => go(AppScreen.friends),
          ),
          GameButton(
            label: words.backToMenu,
            kind: GameButtonKind.secondary,
            fullWidth: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  },
);
