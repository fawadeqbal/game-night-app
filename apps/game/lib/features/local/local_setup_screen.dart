import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/local/carry_on_row.dart';
import 'package:game_night/features/local/local_session.dart';
import 'package:game_night/features/local/local_setup.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/local/local_words.dart';
import 'package:game_night/features/new_room/new_room_screen.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/rules/how_to_play.dart';
import 'package:game_night/features/rules/rules_sheet.dart';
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

  void _start(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final setup = ref.read(localSetupProvider);
    final account = ref.read(accountProvider);
    final rules = setup.rulesOf(game);
    final (:least, :most) = LocalTable.seatsOf(rules);
    String nameOf(int seat) {
      final typed = setup.names[seat]?.trim() ?? '';
      return typed.isEmpty ? _defaultName(words, account, seat) : typed;
    }

    final me = RoomPlayer(
      userId: account?.id ?? 'friend:1',
      name: mode == LocalMode.onePhone
          ? nameOf(0)
          : _defaultName(words, account, 0),
      seat: 0,
    );
    final others = switch (mode) {
      LocalMode.computer => LocalTable.bots(
        (setup.computers + 1).clamp(least, most) - 1,
        ref.read(chanceProvider),
      ),
      LocalMode.onePhone => [
        for (var seat = 1; seat < setup.friends.clamp(least, most); seat++)
          LocalTable.friend(seat, nameOf(seat)),
      ],
    };
    ref
        .read(localTableProvider.notifier)
        .sitDown(
          LocalTable(
            mode: mode,
            rules: rules,
            players: [me, ...others],
            level: setup.level,
          ),
        );
    AppNavigation.of(context).open(mode.screen.location(LocalModeLook.game));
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
          onPressed: () => _start(context, ref),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CarryOnRow(mode, game: game),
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
                  if (isPractice) _Computers(rules) else _Friends(rules),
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
                        onSaved: ref.read(localSetupProvider.notifier).setRules,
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

String _defaultName(AppLocalizations words, Account? account, int seat) =>
    (seat == 0 ? account?.name : null) ?? words.playerNumber('${seat + 1}');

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
            value: ref.watch(localSetupProvider.select((s) => s.computers)),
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
  final _names = <int, TextEditingController>{};

  TextEditingController _nameOf(int seat) =>
      _names[seat] ??= TextEditingController(
        text:
            ref.read(localSetupProvider).names[seat] ??
            _defaultName(
              AppLocalizations.of(context),
              ref.read(accountProvider),
              seat,
            ),
      );

  @override
  void dispose() {
    for (final name in _names.values) {
      name.dispose();
    }
    super.dispose();
  }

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
        LabeledField(
          isLarge: true,
          label: words.playerNames,
          child: Column(
            spacing: Space.x8,
            children: [
              for (var seat = 0; seat < count; seat++)
                NumberedRow(
                  key: ValueKey(seat),
                  number: seat + 1,
                  child: GameField(
                    isBare: true,
                    label: words.playerNumber('${seat + 1}'),
                    controller: _nameOf(seat),
                    maxLength: 20,
                    capitalization: TextCapitalization.words,
                    action: seat == count - 1
                        ? TextInputAction.done
                        : TextInputAction.next,
                    onChanged: (name) => setup.setName(seat, name),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
