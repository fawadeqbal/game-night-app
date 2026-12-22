import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_domain/gn_domain.dart';

/// What there is to do. The titles come from the server in English, where the
/// team can change them: those of a known form have a translation, whatever
/// the number in them, and others stay as they are written.
extension ActivityWords on AppLocalizations {
  static final _number = RegExp(r'\d+');

  String activityTitle(String title) {
    final n = _number.firstMatch(title)?.group(0) ?? '';
    return switch (title.replaceFirst(_number, '#')) {
      'Play # games with friends' => actPlayWithFriends(n),
      'Win a game' => actWinGame,
      'Roll a double six' => actRollSix,
      'Play a coin table' => actPlayTable,
      'Claim your daily reward' => actClaimDaily,
      'Play # games' => actPlayGames(n),
      'Win # games' => actWinGames(n),
      'Roll # double sixes' => actRollSixes(n),
      'Play # games of Snakes and ladders' => actPlaySnakes(n),
      'Play # games of Carrom' => actPlayCarrom(n),
      'Play # coin tables' => actPlayTables(n),
      'Claim the daily reward # times' => actClaimDailies(n),
      'Play Lucky dice # times' => actPlayLucky(n),
      'Reach level #' => actReachLevel(n),
      'Make a friend' => actMakeFriend,
      'Make # friends' => actMakeFriends(n),
      'Win a coin table' => actWinTable,
      'Win # coin tables' => actWinTables(n),
      'Win a tournament' => actWinCup,
      'Win # tournaments' => actWinCups(n),
      'Keep a #-day daily streak' => actKeepStreak(n),
      'Bring in a friend' => actBringFriend,
      'Bring in # friends' => actBringFriends(n),
      _ => title,
    };
  }

  /// A picture and what to do for one of today's challenges.
  (String emoji, String words) challenge(String id) => (
    switch (id) {
      'win2' => '🏅',
      'dsix2' => '🎯',
      'lastroll' => '😮',
      'chain1' => '⚡',
      'score20' => '🎰',
      'ladders3' => '🪜',
      'snakewin' => '🐍',
      _ => '🎲',
    },
    challengeName(id) ?? chalUnknown,
  );

  String activityKind(Activity activity) => switch (activity.kind) {
    ActivityKind.daily => activityDaily,
    ActivityKind.weekly => activityWeekly,
    ActivityKind.milestone => activityMilestone('${activity.tier}'),
  };
}
