import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseConfigRepository implements ConfigRepository {
  const SupabaseConfigRepository(this._backend);

  final Backend _backend;

  @override
  Kept<AppConfig> current() =>
      _backend.kept('app_config', decode: (json) => _config(asJson(json)));

  @override
  Kept<List<QuickEmote>> emotes() => _backend.kept(
    'emote_sets',
    fetch: () => _backend.client
        .from('emote_sets')
        .select('id, kind, value')
        .order('kind', ascending: true)
        .order('sort', ascending: true),
    decode: (json) => asList(
      json,
      (row) => QuickEmote(
        row.text('id'),
        row.text('value'),
        isPhrase: row.text('kind') == 'phrase',
      ),
    ),
  );
}

AppConfig _config(Json json) {
  final closed = asJsonOrNull(json['maintenance']);
  // Older apps show every game in `games`, so it holds only those they know.
  final games = {...asJson(json['games']), ...?asJsonOrNull(json['newGames'])};
  return AppConfig(
    // The team gets in while the game is closed.
    maintenance: closed == null || json['staff'] == true
        ? null
        : Maintenance(
            title: closed.textOrNull('title'),
            message: closed.textOrNull('message'),
            until: closed.timeOrNull('until'),
          ),
    off: {
      for (final MapEntry(:key, :value) in asJson(json['features']).entries)
        if (value == false) key,
    },
    announcements: asList(
      json['announcements'],
      (row) => Announcement(
        id: '${row['id']}',
        title: row.textOrNull('title') ?? '',
        body: row.textOrNull('body'),
        tone: row.textOrNull('tone'),
        buttonLabel: row.textOrNull('ctaLabel'),
        buttonLink: row.textOrNull('ctaHref'),
      ),
    ),
    games: {
      for (final game in GameKind.values)
        if (games.containsKey(game.id))
          game: _game(game, asJson(games[game.id])),
    },
    tables: asList(
      json['looks'],
      (row) => TableLook(
        stake: row.integer('coins'),
        name: row.text('name'),
        tagline: row.textOrNull('tagline') ?? '',
        icon: row.textOrNull('icon') ?? '',
        light: _colour(row.text('c1')),
        dark: _colour(row.text('c2')),
      ),
    ),
    text: asJson(json['text'])
        .map((language, words) => MapEntry(language, asJson(words).cast())),
  );
}

GameSettings _game(GameKind game, Json json) {
  final modes = asJson(json['modes']);
  return GameSettings(
    modes: {
      for (final mode in PlayMode.values)
        if (modes[mode.name] == true) mode,
    },
    tables: asValues(json['tables']),
    freeTable: json.flag('free'),
    quickRules: GameRules.fromMap(game, asJson(json['quick'])),
    rankedRules: GameRules.fromMap(game, asJson(json['ranked'])),
    tournamentFees: asValues(json['tfees']),
    freeTournaments: json.flag('tfree'),
    winnerPercent: json.integer('tsplit'),
  );
}

/// Reads `#rrggbb` as an opaque colour.
int _colour(String hex) => 0xFF000000 | int.parse(hex.substring(1), radix: 16);
