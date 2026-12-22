import 'package:game_night/app/copies.dart';

/// The player's own tournaments, the latest changed first.
final myCupsProvider = copyProvider((services) => services.tournaments.mine());

/// Those that come back every week. Null until the phone knows, which is never
/// with a server that has none yet.
final weeklyCupsProvider = copyProvider(
  (services) => services.weeklyCups.mine(),
);

/// Public ones that still take players.
final openCupsProvider = copyProvider(
  (services) => services.tournaments.open(),
);
