import 'package:gn_data/src/remote/json.dart';

/// Functions that answer with the player's new progress.
const _givesProgress = {
  'claim_topup',
  'challenge_reroll',
  'store_buy',
  'store_gift',
  'shop_buy',
  'shop_buy_gems',
  'item_buy',
  'item_use',
  'gems_to_coins',
};

/// The progress inside the [answer] to the function [name], if there is any.
Object? progressIn(String name, Object? answer) => switch (name) {
  'box_open' => asJson(answer)['progress'],
  _ when _givesProgress.contains(name) => answer,
  _ => null,
};

const _club = {'club_card'};
const _rewards = {'my_progress', 'stash_list', 'activity_list', 'inbox_counts'};
const _tournaments = {'tournaments', 'my_progress'};

/// What a finished game may have changed.
const afterGame = {
  ..._rewards,
  'games',
  'wallet',
  'my_profile',
  'my_ranked',
  'tournaments',
};

/// Copies that no longer match the server after calling a function.
const outdates = <String, Set<String>>{
  'claim_daily': {..._rewards, 'my_calendar'},
  'calendar_claim': {..._rewards, 'my_calendar'},
  'lucky_start': _rewards,
  'lucky_reroll': {'my_progress'},
  'lucky_cash': _rewards,
  'stash_claim': _rewards,
  'stash_claim_all': _rewards,
  'activity_claim': _rewards,
  'referral_redeem': _rewards,
  'training_save': {'my_progress'},
  'daily_shot_save': {'my_progress'},
  'store_buy': {'store'},
  'store_gift': {'store'},
  'club_create': {..._club, 'my_progress'},
  'club_join': _club,
  'club_leave': _club,
  'club_kick': _club,
  'club_transfer': _club,
  'tournament_new': _tournaments,
  'tournament_join': _tournaments,
  'tournament_leave': _tournaments,
  // Stakes are taken when a game starts, which every phone sees here.
  'room_loaded': {'my_progress'},
  'room_forfeit': {'my_progress'},
  'room_leave': {'my_progress'},
};

/// Actions that change how the player looks to others.
const changesLooks = {'shop_equip'};

/// The [progress] of a player who puts on the look [id] of a [kind].
Json wearing(Json progress, Object? kind, Object? id) => {
  ...progress,
  'equipped': {...asJson(progress['equipped']), '$kind': id},
};

/// Copies to fetch again after the server applied or refused an [action] from
/// the outbox.
Set<String> touches(String action) => switch (action) {
  'shop_equip' => const {'my_progress'},
  'watch_setting' => const {'watch_setting'},
  'friend_request' ||
  'friend_respond' ||
  'friend_remove' => const {'friends_list'},
  'invite_decline' || 'invite_dismiss' => const {'game_invites'},
  _ when action.startsWith('notif_') => const {'notif_list'},
  _ => const {},
};
