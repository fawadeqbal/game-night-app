import 'package:game_night/app/copies.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// The club with an id, or the player's own for null.
final clubProvider = copyProviderFamily<Club?, String?>(
  (services, id) => services.clubs.club(id: id),
);

/// This month's best.
final topClubsProvider = copyProvider((services) => services.clubs.standings());

/// Asks for something about the player's own club, and reads it again. The
/// answer comes once what the screens show has changed.
Future<Result<T>> changeClub<T>(
  ClubsRepository clubs,
  Future<Result<T>> Function() ask,
) async {
  final result = await ask();
  if (result.isOk) await clubs.club().load();
  return result;
}
