import 'dart:math';

import 'package:gn_data/src/progress/supabase_progress_repository.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';

/// Reads the reward in [json]: coins, gems, one `item` with its `qty`, a
/// bundle of `items`, and a `look`. Every table of rewards uses these names.
Reward rewardFromJson(Json json) => Reward(
  money: moneyFromJson(json),
  items: {
    ...countsFrom(json['items']),
    // One of the item, unless it says how many.
    ?json.textOrNull('item'): max(json.integer('qty'), 1),
  },
  look: switch (json.textOrNull('look')) {
    null => null,
    final look => LookId.parse(look),
  },
);

/// Amounts by id. Null is none.
Map<String, int> countsFrom(Object? value) => {
  for (final MapEntry(:key, value: count)
      in (asJsonOrNull(value) ?? const {}).entries)
    key: (count! as num).toInt(),
};
