import 'package:game_night/app/copies.dart';

/// The player's own tournaments, the latest changed first.
final myCupsProvider = copyProvider((services) => services.tournaments.mine());

/// Public ones that still take players.
final openCupsProvider = copyProvider(
  (services) => services.tournaments.open(),
);
