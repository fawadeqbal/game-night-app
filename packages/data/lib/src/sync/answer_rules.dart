import 'package:gn_data/src/remote/json.dart';

/// Functions that answer with the player's new progress.
const _givesProgress = {
  'claim_topup',
  'challenge_reroll',
  'store_buy',
  'store_gift',
  'shop_buy',
  'shop_buy_gems',
  'shop_equip',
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

const _friends = {'friends_list'};
const _club = {'club_card'};
const _inbox = {'notif_list'};
const _invites = {'game_invites'};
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
  'stash_claim': _rewards,
  'stash_claim_all': _rewards,
  'activity_claim': _rewards,
  'referral_redeem': _rewards,
  'store_buy': {'store'},
  'store_gift': {'store'},
  'friend_request': _friends,
  'friend_respond': _friends,
  'friend_remove': _friends,
  'invite_decline': _invites,
  'invite_dismiss': _invites,
  'notif_read': _inbox,
  'notif_hide': _inbox,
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

/// Copies to fetch again when the server refuses [action], because this phone
/// had already changed them.
Set<String> undoes(String action) => switch (action) {
  'shop_equip' => const {'my_progress'},
  'watch_setting' => const {'watch_setting'},
  _ => outdates[action] ?? const {},
};
