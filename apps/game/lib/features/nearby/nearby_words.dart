import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_nearby/gn_nearby.dart';

/// Tables nearby in words.
extension NearbyWords on AppLocalizations {
  /// What is played there and whether there is room.
  String nearbyLine(NearbyTable table) {
    final game = gameName(table.game);
    if (table.version != NearbyProtocol.version) return nearbyOtherVersion;
    if (table.isPlaying) return nearbyPlaying(game);
    if (table.isFull) return nearbyFull(game);
    return nearbyPlaces(game, '${table.places}', '${table.players}');
  }

  /// Why [host]'s phone said no.
  String nearbyRefusal(NearbyRefusal why, String host) => switch (why) {
    NearbyRefusal.version => nearbyOtherVersion,
    NearbyRefusal.wrongCode => nearbyWrongCode(host),
    NearbyRefusal.tooManyTries => nearbyTooManyTries,
    NearbyRefusal.full => nearbyNoPlace,
    NearbyRefusal.started => nearbyStarted,
    NearbyRefusal.removed => nearbyRemoved,
    NearbyRefusal.taken => nearbyTaken,
  };
}
