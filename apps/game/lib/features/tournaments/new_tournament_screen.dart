import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/making.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/games/pick_game_page.dart';
import 'package:game_night/features/new_room/new_room_screen.dart';
import 'package:game_night/features/rules/rules_sheet.dart';
import 'package:game_night/features/tables/choose_table.dart';
import 'package:game_night/features/tables/table_row.dart';
import 'package:game_night/features/tournaments/new_tournament.dart';
import 'package:game_night/features/wallet/wallet_action.dart';
import 'package:game_night/l10n/failure_words.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:game_night/l10n/tournament_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// A new tournament of the game in the address. An address without one, or
/// with a game that is switched off, first asks which game.
class NewTournamentGate extends ConsumerWidget {
  const NewTournamentGate(this.gameId, {super.key});

  final String? gameId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(configProvider);
    final game = GameKind.fromId(gameId ?? '');
    if (game != null && config.isOn(game, PlayMode.tournament)) {
      return NewTournamentScreen(game);
    }
    final words = AppLocalizations.of(context);
    final games = config.gamesFor(PlayMode.tournament);
    final busy = {for (final g in games) g: ref.watch(liveNowProvider(g))};
    String number(int? n) => n == null ? '–' : formatShort(n);
    return PickGamePage(
      title: words.titleChooseGame,
      note: words.chooseGameNote,
      games: games,
      initial: ref.read(newCupProvider).game,
      popular: busiestOf(busy),
      actions: const [WalletAction()],
      numbersOf: (game) => (
        TableNumber(words.onlineCount, Text(number(busy[game]?.online))),
        TableNumber(words.titleOpenRooms, Text(number(busy[game]?.openRooms))),
      ),
      nextOf: words.cupChooseNext,
      onNext: (game) {
        ref.read(newCupProvider.notifier).choose(game);
        AppNavigation.of(context)
            .open(AppScreen.newTournament.location(game.id));
      },
    );
  }
}

/// The game, the format, how many can join, what it costs and the rules.
class NewTournamentScreen extends ConsumerStatefulWidget {
  const NewTournamentScreen(this.game, {super.key});

  final GameKind game;

  @override
  ConsumerState<NewTournamentScreen> createState() =>
      _NewTournamentScreenState();
}

class _NewTournamentScreenState extends ConsumerState<NewTournamentScreen>
    with Submitting {
  final _name = TextEditingController();

  /// A club match is made on a club's page.
  static const _formats = [
    TournamentFormat.knockout,
    TournamentFormat.roundRobin,
    TournamentFormat.league,
  ];

  NewCupNotifier get _setup => ref.read(newCupProvider.notifier);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_name.text.isNotEmpty) return;
    final player = ref.read(accountProvider)?.name ?? '';
    _name.text =
        ref.read(newCupProvider).name ??
        AppLocalizations.of(context).cupNameOf(player);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create(int fee) async {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    Made? made;
    await submit(() async {
      final result = await _setup.create(
        widget.game,
        name: _name.text.trim(),
        fee: fee,
      );
      made = result.valueOrNull;
      return result;
    });
    final cup = made;
    if (cup == null) return;
    if (cup.price case final failure?) {
      toasts.show(words.cupFeeFailed(words.problem(failure)), ToastKind.error);
    } else if (cup.public case final failure?) {
      toasts.show(
        words.cupPublicFailed(words.problem(failure)),
        ToastKind.error,
      );
    }
    unawaited(ref.read(servicesProvider).tournaments.mine().load());
    navigation.replace(AppScreen.tournament.location(cup.code));
  }

  Future<void> _pickFee(List<int> fees, int fee) async {
    final picked = await chooseTable(
      context,
      game: widget.game,
      stakes: fees,
      initial: fee,
      room: _pot,
      isFee: true,
    );
    if (picked != null) _setup.setFee(picked);
  }

  /// Only the organiser is in it, and everyone who comes adds to it.
  static const _pot = TablePot(players: 1, canGrow: true);

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final setup = ref.watch(newCupProvider);
    final config = ref.watch(configProvider);
    final game = widget.game;
    final coins = ref.watch(progressProvider).value?.value.balance.coins ?? 0;
    final isGuest = ref.watch(accountProvider)?.isGuest ?? true;
    final fees = [
      for (final fee in config.feesOf(game))
        if (fee == 0 || !isGuest) fee,
    ];
    final fee = setup.feeFor(fees, coins);
    final detail = fee == null
        ? words.cupNoFeeYet
        : fee == 0
        ? words.cupCreateFree
        : words.cupCreateFee(CoinText.amount(fee, isStake: true));
    return GamePage(
      title: words.titleNewTournament,
      onBack: AppNavigation.of(context).back,
      actions: const [WalletAction()],
      maxWidth: NewRoomScreen.maxWidth,
      dock: ActionDock(
        note: config.has(AppScreen.clubs.feature!) ? words.cupClubHint : null,
        child: DockButton(
          label: words.cupCreate,
          detail: CoinText(detail),
          detailLabel: CoinText.plain(detail),
          busyLabel: isBusy ? words.cupCreating : null,
          onPressed: fee == null || fee > coins
              ? null
              : () => unawaited(_create(fee)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          if (problem case final problem?) GameCard(child: Notice(problem)),
          StepCard(
            number: 1,
            title: words.stepGame,
            children: [
              ChosenRow(
                picture: GameArt(game.look),
                title: words.gameName(game),
                detail: words.gameAbout(game),
                actionLabel: words.change,
                onAction: () =>
                    AppNavigation.of(context)
                        .replace(AppScreen.newTournament.path),
              ),
              GameField(
                isBare: true,
                label: words.cupNameLabel,
                icon: GameIcons.pen,
                controller: _name,
                maxLength: 40,
                action: TextInputAction.done,
                onChanged: _setup.setName,
              ),
            ],
          ),
          StepCard(
            number: 2,
            title: words.cupSettings,
            children: [
              LabeledField(
                label: words.cupFormat,
                isLarge: true,
                gap: Space.x6,
                note: words.cupFormatNote(setup.format),
                child: SegmentedChoice(
                  options: {
                    for (final format in _formats)
                      format: words.cupFormatName(format),
                  },
                  value: setup.format,
                  onChanged: _setup.setFormat,
                ),
              ),
              CupSizeField(
                format: setup.format,
                most: setup.most,
                onChanged: _setup.setMost,
              ),
              LabeledField(
                label: words.whoCanJoin,
                isLarge: true,
                gap: Space.x6,
                note: setup.isPublic
                    ? words.cupPublicNote
                    : words.cupInviteOnlyNote,
                child: SplitChoice(
                  options: {
                    true: (GameIcons.resultGlobe, words.publicRoom),
                    false: (GameIcons.lock, words.inviteOnly),
                  },
                  value: setup.isPublic,
                  onChanged: (isPublic) => _setup.setPublic(isPublic: isPublic),
                ),
              ),
              if (fee != null)
                LabeledField(
                  label: words.cupFee,
                  isLarge: true,
                  gap: Space.x6,
                  note: isGuest
                      ? words.cupSaveForFee
                      : fee == 0
                      ? words.cupFree
                      : [
                          words.cupFeeEach(
                            NumberFormat.decimalPattern().format(fee),
                          ),
                          words.cupPrize(
                            setup.format,
                            config.winnerPercentOf(game),
                          ),
                        ].join(' '),
                  child: CoinTableRow(
                    game: game,
                    stake: fee,
                    room: _pot,
                    freeNote: words.cupFree,
                    onPressed: fees.length < 2
                        ? null
                        : () => unawaited(_pickFee(fees, fee)),
                  ),
                ),
              ChosenRow.setting(
                picture: const GameIcon(GameIcons.swipeRules),
                title: words.rules,
                detail: words.rulesLine(setup.rulesOf(game)),
                actionLabel: words.customize,
                onAction: () => unawaited(
                  showRulesSheet(
                    context,
                    rules: setup.rulesOf(game),
                    onSaved: _setup.setRules,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// How many players can join, and what that comes to.
class CupSizeField extends StatelessWidget {
  const CupSizeField({
    required this.format,
    required this.most,
    required this.onChanged,
    this.least = 2,
    super.key,
  });

  final TournamentFormat format;
  final int most;

  /// How many are in it already.
  final int least;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return ChoiceField(
      label: words.rulePlayers,
      isLarge: true,
      options: {
        for (final size in format.sizes)
          if (size >= least) size: '$size',
      },
      value: most,
      onChanged: onChanged,
      note: '${words.cupUpTo('$most')} ${words.cupPlan(format, most)}',
    );
  }
}
