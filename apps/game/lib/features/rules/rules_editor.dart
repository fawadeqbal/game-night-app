import 'package:flutter/widgets.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Every choice a host has for a game. What can be chosen comes from
/// [RuleChoices], so this is only how it is asked.
class RulesEditor extends StatelessWidget {
  const RulesEditor({
    required this.rules,
    required this.onChanged,
    this.isOffline = false,
    super.key,
  });

  final GameRules rules;
  final ValueChanged<GameRules> onChanged;

  /// Leaves out what only a server can do: the timer and re-rolls.
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Space.x18,
      children: switch (rules) {
        final DoubleSixRules rules => _doubleSix(words, rules),
        final SnakesRules rules => _snakes(words, rules),
        final CarromRules rules => _carrom(words, rules),
        final KatRules rules => _kat(words, rules),
        final LudoRules rules => _ludo(words, rules),
        final RungRules rules => _rung(words, rules),
        final CallBreakRules rules => _callBreak(words, rules),
        final ArcheryRules rules => _archery(words, rules),
        TicTacToeRules() || BluffRules() => [
          if (!isOffline)
            _timer(
              words,
              words.ruleTurnTimer,
              rules.timer == 0 ? words.noCountdown : null,
            ),
        ],
      },
    );
  }

  Widget _timer(AppLocalizations words, String label, [String? note]) =>
      ChoiceField(
        isLarge: true,
        label: label,
        options: {
          for (final n in RuleChoices.timersOf(rules.game))
            n: n == 0 ? words.off : words.seconds('$n'),
        },
        value: rules.timer,
        note: note,
        onChanged: (n) => onChanged(rules.withTimer(n)),
      );

  Widget _either(
    String label,
    ({String yes, String no}) options, {
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => LabeledField(
    isLarge: true,
    label: label,
    child: SegmentedChoice(
      options: {true: options.yes, false: options.no},
      value: value,
      onChanged: onChanged,
    ),
  );

  List<Widget> _doubleSix(AppLocalizations words, DoubleSixRules rules) => [
    LabeledField(
      isLarge: true,
      label: words.ruleDice,
      child: SegmentedChoice(
        options: {
          for (final n in RuleChoices.dice) n: words.diceCounted(n, '$n'),
        },
        value: rules.dice,
        onChanged: (n) => onChanged(rules.copyWith(dice: n)),
      ),
    ),
    LabeledField(
      isLarge: true,
      label: words.ruleResults,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.x12,
        children: [
          NumberStepper(
            label: words.ruleResults,
            value: rules.results,
            min: RuleChoices.leastResults,
            max: RuleChoices.mostResults,
            onChanged: (n) => onChanged(rules.copyWith(results: n)),
          ),
          ChoiceChips(
            options: {for (final n in RuleChoices.results) n: '$n'},
            value: rules.results,
            onChanged: (n) => onChanged(rules.copyWith(results: n)),
          ),
        ],
      ),
    ),
    if (!isOffline)
      _timer(
        words,
        words.ruleRollTime,
        rules.timer == 0
            ? words.noCountdown
            : words.rollTimeOn('${rules.timer}'),
      ),
    if (!isOffline)
      ChoiceField(
        isLarge: true,
        label: words.ruleRerolls,
        options: {
          for (final n in RuleChoices.rerolls)
            n: n == 0 ? words.off : words.eachCount('$n'),
        },
        value: rules.rerolls,
        note: rules.rerolls == 0
            ? words.rerollsOff
            : words.rerollsOn('${RuleChoices.rerollGems}'),
        onChanged: (n) => onChanged(rules.copyWith(rerolls: n)),
      ),
  ];

  List<Widget> _snakes(AppLocalizations words, SnakesRules rules) => [
    LabeledField(
      isLarge: true,
      label: words.ruleBoard,
      note: switch (rules.level) {
        SnakesLevel.easy => words.levelEasyNote,
        SnakesLevel.medium => words.levelMediumNote,
        SnakesLevel.hard => words.levelHardNote,
      },
      child: SegmentedChoice(
        options: {
          for (final level in SnakesLevel.values)
            level: words.snakesLevel(level),
        },
        value: rules.level,
        onChanged: (level) => onChanged(rules.copyWith(level: level)),
      ),
    ),
    _either(
      words.ruleFinish,
      (yes: words.exactRoll, no: words.anyRoll),
      value: rules.exact,
      onChanged: (exact) => onChanged(rules.copyWith(exact: exact)),
    ),
    _either(
      words.ruleSix,
      (yes: words.rollAgain, no: words.justSix),
      value: rules.sixRollsAgain,
      onChanged: (again) => onChanged(rules.copyWith(sixRollsAgain: again)),
    ),
    if (!isOffline) _timer(words, words.ruleTurnTimer),
  ];

  List<Widget> _carrom(AppLocalizations words, CarromRules rules) => [
    ChoiceField(
      isLarge: true,
      label: words.rulePlayers,
      options: {
        for (final n in RuleChoices.carromPlayers)
          n: n == 4 ? words.doubles : words.singles,
      },
      value: rules.players,
      note: rules.players == 4 ? words.doublesNote : words.singlesNote,
      onChanged: (n) => onChanged(rules.copyWith(players: n)),
    ),
    ChoiceField(
      isLarge: true,
      label: words.ruleLength,
      options: {
        for (final n in RuleChoices.carromTargets)
          n: n == 0 ? words.oneBoard : words.toPoints('$n'),
      },
      value: rules.target,
      note: rules.target == 0
          ? words.oneBoardNote
          : words.toPointsNote(
              '${rules.target}',
              '${RuleChoices.carromBoards(rules.target)}',
            ),
      onChanged: (n) => onChanged(rules.copyWith(target: n)),
    ),
    if (!isOffline)
      _timer(
        words,
        words.ruleShotTime,
        rules.timer == 0 ? words.noCountdown : words.shotTimeOn,
      ),
  ];

  List<Widget> _ludo(AppLocalizations words, LudoRules rules) => [
    LabeledField(
      isLarge: true,
      label: words.rulePlayers,
      note: rules.teams ? words.ludoTeamsNote : words.ludoSoloNote,
      child: SegmentedChoice(
        options: {false: words.ludoSolo, true: words.ludoTeams},
        value: rules.teams,
        onChanged: (teams) => onChanged(rules.copyWith(teams: teams)),
      ),
    ),
    LabeledField(
      isLarge: true,
      label: words.ruleLength,
      note: rules.pieces == 2 ? words.ludoQuickNote : words.ludoFullNote,
      child: SegmentedChoice(
        options: {
          for (final n in RuleChoices.ludoPieces)
            n: n == 2 ? words.ludoQuick : words.ludoFull,
        },
        value: rules.pieces,
        onChanged: (n) => onChanged(rules.copyWith(pieces: n)),
      ),
    ),
    if (!isOffline) _timer(words, words.ruleTurnTimer),
  ];

  List<Widget> _rung(AppLocalizations words, RungRules rules) => [
    LabeledField(
      isLarge: true,
      label: words.ruleSir,
      note: rules.isDouble ? words.rngDoubleNote : words.rngSingleNote,
      child: SegmentedChoice(
        options: {false: words.rngSingle, true: words.rngDouble},
        value: rules.isDouble,
        onChanged: (twice) => onChanged(rules.copyWith(isDouble: twice)),
      ),
    ),
    ChoiceField(
      isLarge: true,
      label: words.ruleLength,
      options: {
        for (final n in RuleChoices.rungTargets)
          n: n == 0 ? words.oneHand : words.toPoints('$n'),
      },
      value: rules.target,
      note: rules.target == 0 ? words.oneHandNote : words.rngPointsNote,
      onChanged: (n) => onChanged(rules.copyWith(target: n)),
    ),
    if (!isOffline) _timer(words, words.ruleTurnTimer),
  ];

  List<Widget> _callBreak(AppLocalizations words, CallBreakRules rules) => [
    ChoiceField(
      isLarge: true,
      label: words.ruleLength,
      options: {
        for (final n in RuleChoices.callBreakHands) n: words.sumHands(n),
      },
      value: rules.hands,
      note: words.cbrHandsNote,
      onChanged: (n) => onChanged(rules.copyWith(hands: n)),
    ),
    if (!isOffline) _timer(words, words.ruleTurnTimer),
  ];

  List<Widget> _archery(AppLocalizations words, ArcheryRules rules) => [
    LabeledField(
      isLarge: true,
      label: words.ruleRange,
      note: rules.isFar ? words.arcLongNote : words.arcShortNote,
      child: SegmentedChoice(
        options: {false: words.arcShort, true: words.arcLong},
        value: rules.isFar,
        onChanged: (far) => onChanged(rules.copyWith(isFar: far)),
      ),
    ),
    LabeledField(
      isLarge: true,
      label: words.ruleLength,
      note: words.arcRoundsNote('${rules.rounds * 3}'),
      child: SegmentedChoice(
        options: {
          for (final n in RuleChoices.archeryRounds) n: words.arcRounds(n),
        },
        value: rules.rounds,
        onChanged: (n) => onChanged(rules.copyWith(rounds: n)),
      ),
    ),
    if (!isOffline)
      _timer(
        words,
        words.ruleShotTime,
        rules.timer == 0 ? words.noCountdown : words.shotTimeOn,
      ),
  ];

  List<Widget> _kat(AppLocalizations words, KatRules rules) => [
    ChoiceField(
      isLarge: true,
      label: words.ruleBoard,
      options: {
        for (final n in RuleChoices.katPieces)
          n: switch (n) {
            3 => words.katThree,
            6 => words.katSix,
            12 => words.katTwelve,
            _ => words.katNine,
          },
      },
      value: rules.pieces,
      note: (rules.pieces == 12 ? words.piecesEachDiagonal : words.piecesEach)(
        words.morris('${rules.pieces}'),
        '${rules.pieces}',
      ),
      onChanged: (n) => onChanged(rules.withPieces(n)),
    ),
    if (!rules.isSmallest) ...[
      _either(
        words.ruleFly,
        (yes: words.flyAnywhere, no: words.keepSliding),
        value: rules.fly,
        onChanged: (fly) => onChanged(rules.copyWith(fly: fly)),
      ),
      ChoiceField(
        isLarge: true,
        label: words.ruleTake,
        options: {
          KatTake.protect: words.takeProtect,
          KatTake.always: words.takeAlways,
          KatTake.strict: words.takeStrict,
        },
        value: rules.take,
        onChanged: (take) => onChanged(rules.copyWith(take: take)),
      ),
      _either(
        words.ruleDouble,
        (yes: words.takeCount('2'), no: words.takeCount('1')),
        value: rules.doubleTake,
        onChanged: (twice) => onChanged(rules.copyWith(doubleTake: twice)),
      ),
    ],
    ChoiceField(
      isLarge: true,
      label: words.ruleQuiet,
      options: {
        for (final n in RuleChoices.katQuietLimits)
          n: n == 0 ? words.off : '$n',
      },
      value: rules.quietLimit,
      onChanged: (n) => onChanged(rules.copyWith(quietLimit: n)),
    ),
    if (!isOffline) _timer(words, words.ruleMoveTimer),
  ];
}
