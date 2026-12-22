import 'package:gn_game_engines/src/double_six/double_six_state.dart';

enum DiceOutcome {
  /// The roll is finished and counts.
  result,

  /// A double six: throw again.
  again,

  /// The third double six in a row: the roll is worth nothing.
  cancel,
}

/// What a throw did, as the screens show it. [toMap] and
/// [DoubleSixRoll.fromMap] are the server's form.
final class DoubleSixRoll {
  const DoubleSixRoll({
    required this.dice,
    required this.outcome,
    required this.chain,
    required this.done,
    required this.target,
    required this.score,
    required this.left,
    this.value,
    this.chase,
    this.hasPassed = false,
    this.isLast = true,
    this.superOver = 0,
  });

  factory DoubleSixRoll.fromMap(Map<String, Object?> map) {
    int? number(String key) => (map[key] as num?)?.toInt();
    return DoubleSixRoll(
      dice: chainFrom([map['dice'] ?? const <int>[]]).single,
      outcome:
          DiceOutcome.values.asNameMap()[map['outcome']] ?? DiceOutcome.result,
      chain: chainFrom(map['chain']),
      done: number('done') ?? 0,
      target: number('target') ?? 0,
      score: number('score') ?? 0,
      left: number('left') ?? 0,
      value: number('value'),
      chase: number('chase'),
      hasPassed: map['passed'] == true,
      // Games from before this was told ended when anyone passed.
      isLast: map['last'] != false,
      superOver: number('so') ?? 0,
    );
  }

  final Dice dice;
  final DiceOutcome outcome;

  /// Every throw of this roll, with this one last.
  final List<Dice> chain;

  /// Rolls the player has finished, and how many everyone gets.
  final int done;
  final int target;

  /// The player's score after it.
  final int score;

  /// Rolls they have left.
  final int left;

  /// What the roll is worth. Null while it goes on.
  final int? value;

  /// The score they are chasing. Null for whoever sets the target.
  final int? chase;
  final bool hasPassed;

  /// Nobody rolls after them.
  final bool isLast;
  final int superOver;

  Map<String, Object?> toMap() => {
    'dice': dice,
    'outcome': outcome.name,
    'value': value,
    'chain': chain,
    'done': done,
    'target': target,
    'chase': chase,
    'score': score,
    'passed': hasPassed,
    'last': isLast,
    'left': left,
    'so': superOver,
  };
}
