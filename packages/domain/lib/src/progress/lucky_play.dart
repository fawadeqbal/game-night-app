import 'package:gn_domain/src/economy/reward.dart';

/// What three dice come to, the best first.
enum LuckyHand { sixes, triple, straight, pair, none }

/// One play of the Lucky dice: three dice, of which the player keeps some and
/// rolls the rest again. The server rolls.
final class LuckyPlay {
  const LuckyPlay({
    required this.id,
    required this.dice,
    required this.rollsLeft,
    required this.hand,
    required this.reward,
    required this.isDone,
    required this.playsLeft,
  });

  final String id;
  final List<int> dice;
  final int rollsLeft;

  /// What [dice] come to now.
  final LuckyHand hand;

  /// What [hand] pays, or paid once [isDone].
  final Reward reward;
  final bool isDone;

  /// Free plays left today after this one.
  final int playsLeft;

  bool get canRoll => !isDone && rollsLeft > 0;
}
