import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseClubsRepository implements ClubsRepository {
  const SupabaseClubsRepository(this._backend);

  final Backend _backend;

  @override
  Future<Result<Club?>> club({String? id}) => _backend.rpc(
    'club_card',
    params: {'p_club': id},
    decode: (json) => json == null ? null : _club(asJson(json)),
  );

  @override
  Future<Result<ClubPreview?>> preview(String code) => _backend.rpc(
    'club_preview',
    params: {'p_code': code},
    decode: (answer) {
      final json = asJsonOrNull(answer);
      if (json == null) return null;
      return ClubPreview(
        badge: _badge(json),
        code: json.text('code'),
        isMember: json.flag('member'),
        inAClub: json.flag('in_club'),
      );
    },
  );

  @override
  Future<Result<List<ClubBadge>>> search(String text) => _backend.rpc(
    'club_search',
    params: {'p_q': text},
    decode: (json) => asList(json, _badge),
  );

  @override
  Future<Result<List<ClubStanding>>> standings({String? month}) => _backend.rpc(
    'club_board',
    params: {'p_month': month},
    decode: (json) => asList(
      json,
      (row) => ClubStanding(
        badge: _badge(row),
        place: row.integer('place'),
        points: row.integer('points'),
        games: row.integer('games'),
        wins: row.integer('wins'),
      ),
    ),
  );

  @override
  Future<Result<String>> create({
    required String name,
    required String tag,
    required ClubEmblem emblem,
  }) => _backend.rpc(
    'club_create',
    params: {'p_name': name, 'p_tag': tag, 'p_emblem': emblem.name},
    decode: (json) => json! as String,
  );

  @override
  Future<Result<void>> join(String code) =>
      _backend.run('club_join', {'p_code': code});

  @override
  Future<Result<void>> leave() => _backend.run('club_leave');

  @override
  Future<Result<void>> remove(String userId) =>
      _backend.run('club_kick', {'p_user': userId});

  @override
  Future<Result<void>> makeOwner(String userId) =>
      _backend.run('club_transfer', {'p_user': userId});

  @override
  Future<Result<String>> challenge(
    String clubId,
    GameRules rules, {
    String? name,
  }) => _backend.guard(
    // Not `rpc`: it leaves nulls out, and this function has no default name.
    () => _backend.client.rpc<String>(
      'club_challenge',
      params: {
        'p_club': clubId,
        'p_name': name,
        'p_game': rules.game.id,
        'p_rules': rules.toMap(),
      },
    ),
  );
}

ClubBadge _badge(Json row) => ClubBadge(
  // Lists name it club_id.
  id: row.textOrNull('id') ?? row.text('club_id'),
  name: row.text('name'),
  tag: row.text('tag'),
  emblem: ClubEmblem.values.asNameMap()[row['emblem']] ?? ClubEmblem.shield,
  members: switch (row['members']) {
    final int count => count,
    final List<Object?> members => members.length,
    _ => 0,
  },
);

Club _club(Json json) => Club(
  badge: _badge(json),
  ownerId: json.text('owner_id'),
  isMember: json.flag('member'),
  code: json.textOrNull('code'),
  month: json.text('month'),
  points: json.integer('points'),
  place: json['place'] as int?,
  trophies: json.integer('trophies'),
  myClubId: json.textOrNull('my_club'),
  members: asList(
    json['members'],
    (row) => ClubMember(
      userId: row.text('user_id'),
      name: row.text('name'),
      isOwner: row['role'] == 'owner',
      points: row.integer('points'),
      games: row.integer('games'),
      wins: row.integer('wins'),
    ),
  ),
  events: asList(
    json['events'],
    (row) => ClubEvent(
      code: row.text('code'),
      name: row.text('name'),
      status: TournamentStatus.values.byName(row.text('status')),
      clubA: row.textOrNull('club_a') ?? '',
      clubB: row.textOrNull('club_b') ?? '',
      isClubA: row.flag('mine'),
      winnerClubId: row.textOrNull('winner_club'),
    ),
  ),
);
