import 'package:gn_domain/src/config/app_config.dart';
import 'package:gn_domain/src/game_kind.dart';

/// The coin tables: which stakes a game has, and what each one is called.
/// Every table from one named look up to the next wears that look.
extension CoinTables on AppConfig {
  /// Until the server's own are known.
  static const _stakes = [
    100, 500, 1000, 5000, 25000, 100000, 500000, 1000000, 5000000, //
  ];

  /// How finely the looks are spread, whatever their number.
  static const topTier = 12;

  bool isOn(GameKind game, PlayMode mode) =>
      games[game]?.modes.contains(mode) ??
      (game.isOnline || mode == PlayMode.cpu);

  /// The games that can be played that way, in the app's order.
  List<GameKind> gamesFor(PlayMode mode) => [
    for (final game in GameKind.values)
      if (isOn(game, mode)) game,
  ];

  /// The stakes of a game's open tables, lowest first.
  List<int> stakesOf(GameKind game) => games[game]?.tables ?? _stakes;

  /// What a tournament of [game] can cost to enter, lowest first. 0 is free.
  List<int> feesOf(GameKind game) => [
    if (games[game]?.freeTournaments ?? true) 0,
    ...?games[game]?.tournamentFees,
  ];

  /// The champion's share of a tournament's pot, in percent.
  int winnerPercentOf(GameKind game) => games[game]?.winnerPercent ?? 70;

  List<TableLook> get _looks => tables.isEmpty ? _starting : tables;

  int _indexFor(int stake) {
    final above = _looks.indexWhere((look) => look.stake > stake);
    return above < 0
        ? _looks.length - 1
        : above == 0
        ? 0
        : above - 1;
  }

  TableLook lookOf(int stake) =>
      stake == 0 ? _freeTable : _looks[_indexFor(stake)];

  /// Where a table stands among all of them, from 0 to [topTier].
  int tierOf(int stake) => _looks.length < 2
      ? 0
      : (_indexFor(stake) * topTier / (_looks.length - 1)).round();
}

/// The table without coins, as a choice among the others.
const _freeTable = TableLook(
  stake: 0,
  name: 'Free table',
  tagline: 'Just for fun',
  icon: '🤝',
  light: 0xFF56A57C,
  dark: 0xFF1F5239,
);

const _starting = [
  TableLook(
    stake: 50,
    name: 'Garden Café',
    tagline: 'Easy start, quick wins',
    icon: '☕',
    light: 0xFF4CC27A,
    dark: 0xFF1D7444,
  ),
  TableLook(
    stake: 100,
    name: 'Harbour Club',
    tagline: 'Your first real stakes',
    icon: '⚓',
    light: 0xFF3FC1A8,
    dark: 0xFF146E66,
  ),
  TableLook(
    stake: 250,
    name: 'Lantern Lounge',
    tagline: 'A cosy table, a warm pot',
    icon: '🏮',
    light: 0xFFF0A04B,
    dark: 0xFF9A4A12,
  ),
  TableLook(
    stake: 500,
    name: 'Marble Hall',
    tagline: 'Smooth tables, bigger pots',
    icon: '🏛️',
    light: 0xFF9FB0C8,
    dark: 0xFF4A5873,
  ),
  TableLook(
    stake: 1000,
    name: 'Velvet Room',
    tagline: 'Where the regulars play',
    icon: '🌹',
    light: 0xFFE2546F,
    dark: 0xFF85173A,
  ),
  TableLook(
    stake: 5000,
    name: 'Skyline Terrace',
    tagline: 'High above the city',
    icon: '🌆',
    light: 0xFF6F8CFF,
    dark: 0xFF2F3FBD,
  ),
  TableLook(
    stake: 25000,
    name: 'Sapphire Suite',
    tagline: 'Only sharp players',
    icon: '💎',
    light: 0xFF3FA9F5,
    dark: 0xFF123E8C,
  ),
  TableLook(
    stake: 100000,
    name: 'Emerald Palace',
    tagline: 'A palace-sized pot',
    icon: '🏰',
    light: 0xFF2FD69A,
    dark: 0xFF0B6B4F,
  ),
  TableLook(
    stake: 500000,
    name: 'Golden Arena',
    tagline: 'Champions only',
    icon: '🏆',
    light: 0xFFFFC94D,
    dark: 0xFFA8620C,
  ),
  TableLook(
    stake: 1000000,
    name: 'Diamond Club',
    tagline: "The millionaires' table",
    icon: '💠',
    light: 0xFF7FDCFF,
    dark: 0xFF1F6F99,
  ),
  TableLook(
    stake: 5000000,
    name: 'Royal Court',
    tagline: 'For kings and queens',
    icon: '👑',
    light: 0xFFB26CFF,
    dark: 0xFF4A1D8F,
  ),
  TableLook(
    stake: 50000000,
    name: "Emperor's Throne",
    tagline: 'The biggest table there is',
    icon: '🐉',
    light: 0xFFFFCC55,
    dark: 0xFFB8233F,
  ),
];
