import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/app/player_looks.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/reward_pop.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/features/locker/balance.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Three dice, three free plays a day.
class LuckyScreen extends ConsumerStatefulWidget {
  const LuckyScreen({super.key});

  @override
  ConsumerState<LuckyScreen> createState() => _LuckyScreenState();
}

class _LuckyScreenState extends ConsumerState<LuckyScreen>
    with Submitting<LuckyScreen> {
  static const _dice = 3;

  /// The play on the table. Until a roll here, the one left open before.
  LuckyPlay? _played;

  /// Places of the dice that stay.
  Set<int> _kept = const {};

  /// Which roll each die is from.
  List<int> _throws = List.filled(_dice, 0);
  bool _isRolling = false;

  Future<void> _roll(
    Future<Result<LuckyPlay>> Function() ask, {
    required Set<int> kept,
  }) async {
    ref.read(buzzProvider)(BuzzKind.light);
    setState(() {
      _isRolling = true;
      _kept = kept;
    });
    LuckyPlay? play;
    await submit(() async {
      final result = await ask();
      play = result.valueOrNull;
      return result;
    });
    if (!mounted) return;
    setState(() {
      _isRolling = false;
      if (play == null) return;
      _played = play;
      _throws = [
        for (final (at, id) in _throws.indexed) kept.contains(at) ? id : id + 1,
      ];
    });
  }

  Future<void> _start() =>
      _roll(ref.read(servicesProvider).progress.startLucky, kept: const {});

  Future<void> _rollAgain(LuckyPlay play) async {
    if (_kept.length == _dice) {
      showProblem(AppLocalizations.of(context).luckyAllKept);
      return;
    }
    await _roll(
      () => ref.read(servicesProvider).progress.rollLucky(play.id, _kept),
      kept: _kept,
    );
  }

  Future<void> _cash(LuckyPlay play) async {
    final pops = ref.read(rewardPopProvider.notifier);
    final words = AppLocalizations.of(context);
    LuckyPlay? done;
    final isDone = await submit(() async {
      final result = await ref
          .read(servicesProvider)
          .progress
          .cashLucky(play.id);
      done = result.valueOrNull;
      return result;
    });
    if (!isDone) return;
    pops.show(_hand(words, done!.hand).$1, done!.reward);
    if (!mounted) return;
    setState(() {
      _played = done;
      _kept = const {};
    });
  }

  void _keep(int at) {
    ref.read(buzzProvider)(BuzzKind.light);
    setState(() {
      problem = null;
      _kept = _kept.contains(at) ? _kept.difference({at}) : {..._kept, at};
    });
  }

  static (String, String) _hand(AppLocalizations words, LuckyHand hand) =>
      switch (hand) {
        LuckyHand.sixes => (words.luckySixes, words.luckySixesPays),
        LuckyHand.triple => (words.luckyTriple, words.luckyTriplePays),
        LuckyHand.straight => (words.luckyStraight, words.luckyStraightPays),
        LuckyHand.pair => (words.luckyPair, words.luckyPairPays),
        LuckyHand.none => (words.luckyNone, words.luckyNonePays),
      };

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final progress = ref.watch(progressProvider).value?.value;
    final play = _played ?? progress?.lucky;
    final left = play?.playsLeft ?? progress?.luckyLeft ?? 0;
    final faces = play?.dice ?? const [6, 6, 6];
    final pays = PayTable(
      rows: [for (final hand in LuckyHand.values) _hand(words, hand)],
      lit: _isRolling ? null : play?.hand.index,
    );
    return GamePage(
      title: words.titleLucky,
      onBack: AppNavigation.of(context).back,
      maxWidth: GamePage.mid,
      actions: const [BalanceButton()],
      onRefresh: () => refreshAll(ref),
      dock: progress == null ? null : _actions(words, play, left),
      child: Column(
        spacing: Space.x14,
        children: [
          FeltNote(words.luckyHow),
          // In large words it would push the dice off the screen.
          if (!isLargeText(context)) pays,
          LuckyTable(
            dice: [
              for (final (at, face) in faces.indexed)
                (
                  face: face,
                  throwId: _throws[at],
                  isKept: _kept.contains(at),
                  label: words.luckyDie('${at + 1}', '$face'),
                ),
            ],
            keepLabel: words.luckyKeep,
            keptLabel: words.luckyKept,
            isRolling: _isRolling,
            skin: ref.watch(
              playerDiceProvider(ref.watch(accountProvider)?.id ?? ''),
            ),
            onPressed: play != null && play.canRoll && !isBusy ? _keep : null,
          ),
          _result(words, play),
          if (isLargeText(context)) pays,
        ],
      ),
    );
  }

  Widget _result(AppLocalizations words, LuckyPlay? play) {
    if (play == null || _isRolling) return const BoardMessage('');
    final (name, pays) = _hand(words, play.hand);
    final amount = play.hand == LuckyHand.none
        ? words.dailyCoins('${play.reward.money.coins}')
        : pays;
    return BoardMessage(
      '$name $amount',
      tone: play.hand == LuckyHand.none ? MessageTone.plain : MessageTone.good,
      note: play.canRoll ? words.luckyTapToKeep : null,
    );
  }

  Widget _actions(AppLocalizations words, LuckyPlay? play, int left) {
    final isOpen = play != null && !play.isDone;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x10,
      children: [
        if (problem case final problem?) Notice(problem),
        if (isOpen) ...[
          if (play.canRoll)
            GameButton(
              label: words.luckyReroll(play.rollsLeft),
              fullWidth: true,
              onPressed: isBusy ? null : () => _rollAgain(play),
            ),
          GameButton(
            label: words.luckyCash,
            kind: GameButtonKind.gold,
            fullWidth: true,
            onPressed: isBusy ? null : () => _cash(play),
          ),
        ] else if (left > 0)
          GameButton(
            label: play == null
                ? words.luckyRoll(left)
                : words.luckyAgain(left),
            kind: GameButtonKind.gold,
            fullWidth: true,
            onPressed: isBusy ? null : _start,
          )
        else ...[
          FeltNote(words.luckyOver),
          FeltButton(
            label: words.lockerInventory,
            icon: const GameIcon(GameIcons.menuBag),
            onPressed: () =>
                AppNavigation.of(context).open(AppScreen.inventory.path),
          ),
        ],
      ],
    );
  }
}
