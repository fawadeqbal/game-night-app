import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/rules/rules_sheet.dart';
import 'package:game_night/features/tables/choose_table.dart';
import 'package:game_night/features/tables/table_row.dart';
import 'package:game_night/features/tables/who_can_join.dart';
import 'package:game_night/features/tournaments/cup_parts.dart';
import 'package:game_night/features/tournaments/cup_session.dart';
import 'package:game_night/features/tournaments/cup_start_time.dart';
import 'package:game_night/features/tournaments/new_tournament_screen.dart';
import 'package:game_night/features/weekly/weekly_choice.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:game_night/l10n/tournament_words.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/intl.dart';

/// The rules, how many can join, who, for how much and when, for the organiser
/// to change until the draw and everyone to see. And the way out.
class CupSettings extends ConsumerStatefulWidget {
  const CupSettings(this.code, this.cup, {super.key});

  final String code;
  final TournamentDetail cup;

  @override
  ConsumerState<CupSettings> createState() => _CupSettingsState();
}

class _CupSettingsState extends ConsumerState<CupSettings> {
  Tournament get _cup => widget.cup.tournament;
  int get _players => widget.cup.players.length;

  /// Shows [value] at once, and says [done] when the server has it too.
  Future<void> _choose<T>(
    CupChoice<T> what,
    T value,
    Future<Result<void>> Function(TournamentsRepository cups, String id) save, [
    String? done,
  ]) async {
    final toasts = ref.read(toastsProvider.notifier);
    final session = ref.read(cupProvider(widget.code).notifier);
    final isSaved = await session.choose(what, value, save);
    if (isSaved && done != null) toasts.show(done, ToastKind.ok);
  }

  /// The rules and the size are saved together, so each goes with the newest
  /// of the other.
  Future<Result<void>> _update(TournamentsRepository cups, String id) {
    final cup = ref.read(shownCupProvider(widget.code))?.tournament ?? _cup;
    return cups.update(
      id,
      name: cup.name,
      rules: cup.rules,
      maxPlayers: cup.maxPlayers,
    );
  }

  Future<void> _pickFee(List<int> fees) async {
    final words = AppLocalizations.of(context);
    final fee = await chooseTable(
      context,
      game: _cup.game,
      stakes: fees,
      initial: _cup.fee,
      room: _pot,
      isFee: true,
    );
    if (fee == null || fee == _cup.fee || !mounted) return;
    await _choose(
      CupChoice.fee,
      fee,
      (cups, id) => cups.setFee(id, fee),
      fee == 0 ? words.cupNowFree : words.cupFeeSet(_number(fee)),
    );
    // Theirs is paid with it.
    unawaited(ref.read(servicesProvider).progress.mine().load());
  }

  TablePot get _pot =>
      TablePot(players: _players, canGrow: _players < _cup.maxPlayers);

  static String _number(int coins) =>
      NumberFormat.decimalPattern().format(coins);

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final cup = _cup;
    final isHost = cup.hostId == ref.watch(accountProvider)?.id;
    final isForClubs = cup.format == TournamentFormat.clubs;
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          ChosenRow.setting(
            picture: const GameIcon(GameIcons.swipeRules),
            title: words.rules,
            detail: words.rulesLine(cup.rules),
            actionLabel: isHost ? words.customize : null,
            onAction: () => unawaited(
              showRulesSheet(
                context,
                rules: cup.rules,
                onSaved: (rules) => unawaited(
                  _choose(CupChoice.rules, rules, _update, words.rulesSaved),
                ),
              ),
            ),
          ),
          if (isHost && !isForClubs)
            CupSizeField(
              format: cup.format,
              most: cup.maxPlayers,
              least: _players,
              onChanged: (most) =>
                  unawaited(_choose(CupChoice.most, most, _update)),
            ),
          IconNote(
            icon: const GameIcon(GameIcons.cupBracket),
            text: _plan(words),
          ),
          if (!isForClubs) ...[
            WhoCanJoin(
              isPublic: cup.isPublic,
              note: !isHost
                  ? null
                  : cup.isPublic
                  ? words.cupPublicNote
                  : words.cupInviteOnlyNote,
              onChanged: !isHost
                  ? null
                  : (isPublic) => unawaited(
                      _choose(
                        CupChoice.isPublic,
                        isPublic,
                        (cups, id) => cups.setPublic(id, public: isPublic),
                        isPublic ? words.cupNowPublic : words.cupNowInviteOnly,
                      ),
                    ),
            ),
            _fee(words, isHost: isHost),
          ],
          CupStartTime(
            at: cup.startsAt,
            onChanged: !isHost
                ? null
                : (at) => unawaited(
                    _choose(
                      CupChoice.startsAt,
                      at,
                      (cups, id) => cups.schedule(id, at),
                      at == null ? words.cupTimeCleared : words.cupTimeSaved,
                    ),
                  ),
          ),
          WeeklyChoice(cup),
          LeaveCup(widget.code, isHost: isHost),
        ],
      ),
    );
  }

  /// What the draw comes to with the players there are.
  String _plan(AppLocalizations words) {
    final cup = _cup;
    if (cup.clubs case final clubs?) {
      final a = widget.cup.sizeOf(clubs.clubAId);
      final b = widget.cup.sizeOf(clubs.clubBId);
      return words.cupClubSides('$a', '$b', a * b);
    }
    return [
      cup.format.isKnockout
          ? words.cupTheDraw
          : words.cupFormatName(cup.format),
      words.cupPlan(cup.format, _players),
    ].join(': ');
  }

  Widget _fee(AppLocalizations words, {required bool isHost}) {
    final Tournament(:fee, :game) = _cup;
    final config = ref.watch(configProvider);
    final isGuest = ref.watch(accountProvider)?.isGuest ?? true;
    final offered = config.feesOf(game);
    final canChange = isHost && !isGuest && _players < 2;
    final notes = [
      if (fee == 0)
        words.cupFree
      else ...[
        words.cupPotSoFar(_number(fee), _number(_cup.pot)),
        words.cupPrize(_cup.format, config.winnerPercentOf(game)),
        words.cupFeeBack,
      ],
      if (isHost && !canChange) words.cupFeeLocked,
    ].join(' ');
    return LabeledField(
      label: words.cupFee,
      isLarge: true,
      gap: Space.x6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          if (canChange)
            CoinTableRow(
              game: game,
              stake: fee,
              room: _pot,
              freeNote: words.cupFree,
              onPressed: () =>
                  unawaited(_pickFee({...offered, fee}.toList()..sort())),
            ),
          if (!canChange || fee > 0)
            IconNote(
              icon: fee > 0 ? const CoinIcon(size: 20) : null,
              text: notes,
            ),
          if (canChange && !offered.contains(fee)) Notice(words.cupFeeClosed),
        ],
      ),
    );
  }
}

/// The way out, with a second tap to be sure. An organiser deletes it for
/// everyone.
class LeaveCup extends ConsumerStatefulWidget {
  const LeaveCup(this.code, {required this.isHost, super.key});

  final String code;
  final bool isHost;

  @override
  ConsumerState<LeaveCup> createState() => _LeaveCupState();
}

class _LeaveCupState extends ConsumerState<LeaveCup> {
  bool _isLeaving = false;

  Future<void> _leave() async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    setState(() => _isLeaving = true);
    final result = await ref.read(cupProvider(widget.code).notifier).leave();
    if (result case Err(:final failure)) {
      if (mounted) setState(() => _isLeaving = false);
      return toasts.showFailure(failure);
    }
    toasts.show(widget.isHost ? words.cupDeleted : words.cupLeft);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return ConfirmButton(
      label: widget.isHost ? words.cupDelete : words.cupLeave,
      confirmLabel: widget.isHost ? words.cupTapDelete : words.cupTapLeave,
      busyLabel: !_isLeaving
          ? null
          : widget.isHost
          ? words.cupDeleting
          : words.cupLeaving,
      onConfirmed: () => unawaited(_leave()),
    );
  }
}
