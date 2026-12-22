import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseWeeklyCupsRepository implements WeeklyCupsRepository {
  const SupabaseWeeklyCupsRepository(this._backend);

  final Backend _backend;

  @override
  Kept<List<WeeklyCup>> mine() => _backend.kept(
    'weekly_cups_list',
    decode: (json) => asList(json, _cup, where: knowsGame),
  );

  @override
  Future<Result<void>> make(
    String tournamentId, {
    required String zone,
    bool wholeClub = false,
  }) => _change('weekly_cup_make', {
    'p_t': tournamentId,
    'p_zone': zone,
    'p_club': wholeClub,
  });

  @override
  Future<Result<void>> setOn(String id, {required bool isOn}) =>
      _change('weekly_cup_set', {'p_id': id, 'p_on': isOn});

  @override
  Future<Result<void>> setInvited(String id, {required bool isInvited}) =>
      _change('weekly_cup_invites', {'p_id': id, 'p_on': isInvited});

  @override
  Future<Result<void>> stop(String id) =>
      _change('weekly_cup_stop', {'p_id': id});

  Future<Result<void>> _change(String name, Map<String, Object?> params) async {
    final result = await _backend.run(name, params);
    // It holds already, so a slow or lost answer here is no failure.
    if (result.isOk) await mine().load();
    return result;
  }

  static WeeklyCup _cup(Json row) => WeeklyCup(
    id: row.text('id'),
    name: row.text('name'),
    game: gameOf(row),
    hostId: row.text('host_id'),
    hostName: row.text('host'),
    nextAt: row.time('next_at'),
    isOn: row['is_on'] == true,
    isInvited: row['invites'] == true,
    clubName: row.textOrNull('club'),
    tournamentId: row.textOrNull('tournament_id'),
    code: row.textOrNull('code'),
    champions: asList(
      row['champions'],
      (row) => PastChampion(
        tournamentId: row.text('tournament_id'),
        name: row.text('name'),
        at: row.time('at'),
        userId: row.textOrNull('user_id'),
      ),
    ),
  );
}
