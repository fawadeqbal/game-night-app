import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// What a roll means, in words.
typedef RollStory = ({
  String text,
  MessageTone tone,
  String? note,
  bool isNoteGood,
});

/// Double six as the players read it.
extension DoubleSixWords on AppLocalizations {
  /// What the player on turn has to do, with the number that matters between
  /// asterisks.
  String goal(Chase chase, {required int superOver}) {
    final (:target, :need, :left, isLast: _) = chase;
    if (superOver > 0) {
      final over = superOver > 1
          ? superOverNumber('$superOver')
          : this.superOver;
      return target == null ? goalExtraFirst(over) : goalExtra('$need', over);
    }
    if (target == null) return goalSetting(left);
    return need! > 0
        ? goalChase(left, '$need', '$target')
        : goalPassed('${1 - need}', left, '$target');
  }

  RollStory story(
    DoubleSixRoll roll, {
    required String name,
    required bool isMine,
    required bool isAuto,
  }) {
    final dice = roll.dice.length;
    final (text, tone, note, isNoteGood) = switch (roll.outcome) {
      DiceOutcome.cancel => (
        rollCancelled(dice),
        MessageTone.bad,
        roll.superOver > 0
            ? rollCancelledExtra
            : rollCancelledNote('${roll.target}'),
        false,
      ),
      DiceOutcome.again when roll.chain.length == 1 => (
        isMine ? sixAgain(dice) : sixAgainOf(dice, name),
        MessageTone.good,
        sixNote,
        false,
      ),
      DiceOutcome.again => (
        isMine ? sixTwice(dice) : sixTwiceOf(dice),
        MessageTone.good,
        sixTwiceNote,
        false,
      ),
      DiceOutcome.result => _result(roll, name: name, isMine: isMine),
    };
    return (
      text: text,
      tone: tone,
      note: isAuto ? timeUp : note,
      isNoteGood: !isAuto && isNoteGood,
    );
  }

  (String, MessageTone, String?, bool) _result(
    DoubleSixRoll roll, {
    required String name,
    required bool isMine,
  }) {
    final value = '${roll.value}';
    final isChain = roll.chain.length > 1;
    final (note, isGood) = _note(roll);
    return (
      isChain
          ? chainDone(value)
          : isMine
          ? youScored(value)
          : playerScored(value, name),
      isChain ? MessageTone.good : MessageTone.plain,
      note ??
          (isChain
              ? roll.chain.map((dice) => dice.join('+')).join(' · ')
              : null),
      isGood,
    );
  }

  /// How the chase stands after a finished roll.
  (String?, bool) _note(DoubleSixRoll roll) {
    final DoubleSixRoll(:chase, :score, :left) = roll;
    if (chase == null) return (null, false);
    if (roll.hasPassed) {
      if (roll.isLast || roll.superOver > 0) {
        return (notePassed('$chase'), true);
      }
      if (left == 0) return (noteNewTarget('$score'), true);
      final wasPassed = score - (roll.value ?? 0) > chase;
      return wasPassed
          ? (noteAhead('${score - chase}', left, '$chase'), false)
          : (notePassedOn('$chase'), true);
    }
    if (left > 0) return (noteNeed(left, '${chase - score + 1}'), false);
    return (
      score == chase ? noteLevel('$score') : noteShort('${chase - score + 1}'),
      false,
    );
  }

  /// What jumps out of the board when the dice land.
  PopText pop(DoubleSixRoll roll) {
    final DoubleSixRoll(:value, :score, :chain) = roll;
    final hasJustPassed =
        roll.hasPassed &&
        (roll.isLast ||
            roll.superOver > 0 ||
            score - (value ?? 0) <= roll.chase!);
    return switch (roll.outcome) {
      DiceOutcome.cancel => PopText(popCancelled, PopKind.stamp),
      DiceOutcome.again => PopText(
        popSix(roll.dice.length),
        PopKind.big,
        detail: chain.length == 1
            ? popRollAgain
            : popCareful('${chain.length}'),
      ),
      DiceOutcome.result when hasJustPassed => PopText(
        popPassed,
        PopKind.big,
        detail: popPassedDetail('$value', '$score'),
      ),
      DiceOutcome.result => PopText(
        '+$value',
        chain.length > 1 ? PopKind.goldPoints : PopKind.points,
      ),
    };
  }
}
