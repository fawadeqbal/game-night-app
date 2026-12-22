import 'package:game_night/app/copies.dart';
import 'package:gn_domain/gn_domain.dart';

/// What the shop sells now.
final CopyProvider<Store> storeProvider = copyProvider(
  (services) => services.store.store(),
);

/// What each box can give, and how often.
final CopyProvider<Map<BoxKind, List<BoxOdds>>> boxOddsProvider = copyProvider(
  (services) => services.store.boxOdds(),
);
