import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/local/carry_on_row.dart';
import 'package:game_night/features/local/local_setup.dart';
import 'package:game_night/features/local/local_start.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/local/local_words.dart';
import 'package:game_night/features/new_room/new_room_screen.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/rules/how_to_play.dart';
import 'package:game_night/features/rules/rules_sheet.dart';
import 'package:game_night/features/training/training_card.dart';
import 'package:game_night/features/training/training_offer.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:material_ui/material_ui.dart';

/// Who plays on this phone, and by which rules.
class LocalSetupScreen extends ConsumerWidget {
  const LocalSetupScreen(this.mode, this.game, {super.key});

  final LocalMode mode;
  final GameKind game;

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    if (mode == LocalMode.computer) {
      final canStart = await offerTraining(context, ref, game);
      if (!canStart || !context.mounted) return;
    }
    final setup = ref.read(localSetupProvider);
    startLocalGame(context, ref, mode, setup.rulesOf(game));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final setup = ref.watch(localSetupProvider);
    final rules = setup.rulesOf(game);
    final isPractice = mode == LocalMode.computer;
    final detail = isPractice ? words.practiceFun : words.passOnTurn;
    return GamePage(
      title: mode.title(words),
      onBack: navigation.back,
      actions: [HowToButton(rules)],
      maxWidth: NewRoomScreen.maxWidth,
      dock: ActionDock(
        child: DockButton(
          label: isPractice ? words.startPractice : words.startPlaying,
          detail: Text(detail),
          detailLabel: detail,
          onPressed: () => unawaited(_start(context, ref)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CarryOnRow(mode, game: game),
          if (isPractice && game == GameKind.carrom)
            const Padding(
              padding: EdgeInsets.only(bottom: Space.x14),
              child: TrainingCard(),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.x14,
            children: [
              StepCard(
                number: 1,
                title: words.stepGame,
                children: [
                  ChosenRow(
                    picture: GameArt(game.look),
                    title: words.gameName(game),
                    detail: words.gameAbout(game),
                    actionLabel: words.change,
                    onAction: () => navigation.open(mode.screen.path),
                  ),
                ],
              ),
              StepCard(
                number: 2,
                title: isPractice ? words.stepSettings : words.rulePlayers,
                children: [
                  if (rules case final LudoRules rules) _Sides(rules),
                  if (isPractice) _Computers(rules) else _Friends(rules),
                  if (RuleChoices.hasOffline(game))
                    ChosenRow.setting(
                      picture: const GameIcon(GameIcons.swipeRules),
                      title: words.rules,
                      detail: words.rulesLine(rules),
                      actionLabel: words.customize,
                      onAction: () => unawaited(
                        showRulesSheet(
                          context,
                          rules: rules,
                          isOffline: true,
                          onSaved: ref
                              .read(localSetupProvider.notifier)
                              .setRules,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Whether everyone plays for themselves in Ludo or two against two. It
/// decides who is needed, so it isn't kept with the other rules.
class _Sides extends ConsumerWidget {
  const _Sides(this.rules);

  final LudoRules rules;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    return LabeledField(
      isLarge: true,
      label: words.ludoSides,
      note: rules.teams ? words.ludoTeamsNote : words.ludoSoloNote,
      child: SegmentedChoice(
        options: {false: words.ludoSolo, true: words.ludoTeams},
        value: rules.teams,
        onChanged: (teams) => ref
            .read(localSetupProvider.notifier)
            .setRules(rules.copyWith(teams: teams)),
      ),
    );
  }
}

/// How many computer players and how good they are, for a game that leaves it
/// open.
class _Computers extends ConsumerWidget {
  const _Computers(this.rules);

  final GameRules rules;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final change = ref.read(localSetupProvider.notifier);
    final (:least, :most) = LocalTable.seatsOf(rules);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x12,
      children: [
        if (least < most)
          ChoiceField(
            isLarge: true,
            label: words.computerPlayers,
            options: {for (var n = least - 1; n < most; n++) n: '$n'},
            value: ref.watch(
              // Another game may need more of them, or take fewer.
              localSetupProvider.select(
                (s) => s.computers.clamp(least - 1, most - 1),
              ),
            ),
            onChanged: change.setComputers,
          ),
        // Dice fall the same for everyone.
        if (!playGames[rules.game]!.isThrown)
          ChoiceField(
            isLarge: true,
            label: words.computerLevel,
            options: {
              BotLevel.easy: words.levelEasy,
              BotLevel.medium: words.levelMedium,
              BotLevel.hard: words.levelHard,
            },
            value: ref.watch(localSetupProvider.select((s) => s.level)),
            onChanged: change.setLevel,
          ),
      ],
    );
  }
}

/// How many friends share the phone, and what they are called.
class _Friends extends ConsumerStatefulWidget {
  const _Friends(this.rules);

  final GameRules rules;

  @override
  ConsumerState<_Friends> createState() => _FriendsState();
}

class _FriendsState extends ConsumerState<_Friends> {
  /// By seat, made when a seat is first shown.
  final _typed = <int, TextEditingController>{};

  TextEditingController _nameOf(int seat) =>
      _typed[seat] ??= TextEditingController(
        text:
            ref.read(localSetupProvider).names[seat] ??
            localPlayerName(
              AppLocalizations.of(context),
              ref.read(accountProvider),
              seat,
            ),
      );

  @override
  void dispose() {
    for (final name in _typed.values) {
      name.dispose();
    }
    super.dispose();
  }

  Widget _names(String label, List<int> seats) => LabeledField(
    isLarge: true,
    label: label,
    child: Column(
      spacing: Space.x8,
      children: [
        for (final seat in seats)
          NumberedRow(
            key: ValueKey(seat),
            number: seat + 1,
            child: GameField(
              isBare: true,
              label: AppLocalizations.of(context).playerNumber('${seat + 1}'),
              controller: _nameOf(seat),
              maxLength: 20,
              capitalization: TextCapitalization.words,
              action: seat == seats.last
                  ? TextInputAction.done
                  : TextInputAction.next,
              onChanged: (name) =>
                  ref.read(localSetupProvider.notifier).setName(seat, name),
            ),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final setup = ref.read(localSetupProvider.notifier);
    final (:least, :most) = LocalTable.seatsOf(widget.rules);
    final count = ref
        .watch(localSetupProvider.select((setup) => setup.friends))
        .clamp(least, most);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x12,
      children: [
        if (least < most)
          ChoiceField(
            isLarge: true,
            label: words.howManyPlayers,
            options: {for (var n = least; n <= most; n++) n: '$n'},
            value: count,
            onChanged: setup.setFriends,
          ),
        if (widget.rules.hasTeams)
          // Partners sit opposite, so they take turns with the others.
          for (final team in const [0, 1])
            _names(words.teamNumber('${team + 1}'), [
              for (var seat = team; seat < count; seat += 2) seat,
            ])
        else
          _names(words.playerNames, [for (var s = 0; s < count; s++) s]),
      ],
    );
  }
}
