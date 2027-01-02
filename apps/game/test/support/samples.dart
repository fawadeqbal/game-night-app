import 'package:gn_domain/gn_domain.dart';

/// What a player has earned, with only what a test is about.
Progress sampleProgress({
  int coins = 0,
  int gems = 0,
  int level = 1,
  int intoLevel = 0,
  bool claimedToday = false,
  int luckyLeft = 0,
}) => Progress(
  balance: Money(coins: coins, gems: gems),
  xp: (level - 1) * 100 + intoLevel,
  level: level,
  intoLevel: intoLevel,
  streak: 0,
  bestStreak: 0,
  claimedToday: claimedToday,
  luckyLeft: luckyLeft,
  freezesNeeded: 0,
  challenges: const [],
  swapsUsed: 0,
  swapCost: SwapCost.free,
  canTopUp: false,
  boostGames: 0,
  owned: const {},
  items: const {},
  equipped: const {},
  today: DateTime(2026, 12, 22),
);

/// A room with only what a test is about.
Room sampleRoom({
  String code = 'ABC234',
  GameRules rules = const GameRules.doubleSix(),
  String name = "Ali's room",
  String hostId = 'ali',
  RoomStatus status = RoomStatus.lobby,
  int stake = 0,
  bool isPublic = true,
}) => Room(
  id: 'room-$code',
  code: code,
  game: rules.game,
  name: name,
  hostId: hostId,
  rules: rules,
  status: status,
  kind: RoomKind.casual,
  maxPlayers: 8,
  round: 0,
  updatedAt: DateTime(2026, 12, 22),
  stake: stake,
  isPublic: isPublic,
);

const aliInRoom = RoomPlayer(userId: 'ali', name: 'Ali', seat: 0);
const saraInRoom = RoomPlayer(userId: 'sara', name: 'Sara', seat: 1);
const botInRoom = RoomPlayer(userId: 'bot', name: 'Bot Ali', seat: 7);

/// The web's screenshots: "Friday night", with Sara or without.
RoomSnapshot sampleLobby({
  GameRules rules = const GameRules.doubleSix(),
  List<RoomPlayer> players = const [aliInRoom],
  int stake = 0,
}) => RoomSnapshot(
  room: sampleRoom(
    code: 'MKEM2K',
    name: 'Friday night',
    rules: rules,
    stake: stake,
  ),
  players: players,
);

/// What the server says once Tic tac toe is on.
const withTicTacToe = AppConfig(
  games: {
    GameKind.ticTacToe: GameSettings(
      modes: {PlayMode.cpu, PlayMode.room, PlayMode.quick},
      tables: [50, 100, 250, 500, 1000, 5000, 25000, 100000],
      freeTable: false,
      quickRules: GameRules.ticTacToe(),
      rankedRules: GameRules.ticTacToe(),
      tournamentFees: [],
      freeTournaments: true,
      winnerPercent: 70,
    ),
  },
);

/// What the server says once Archery is on.
const withArchery = AppConfig(
  games: {
    GameKind.archery: GameSettings(
      modes: {PlayMode.cpu, PlayMode.room, PlayMode.quick},
      tables: [50, 100, 250, 500, 1000, 5000, 25000, 100000],
      freeTable: false,
      quickRules: GameRules.archery(),
      rankedRules: GameRules.archery(),
      tournamentFees: [],
      freeTournaments: true,
      winnerPercent: 70,
    ),
  },
);

/// What the server says once the card games are on.
final withCards = AppConfig(
  games: {
    for (final game in GameKind.values)
      if (game.hasHands)
        game: GameSettings(
          modes: const {PlayMode.cpu, PlayMode.room},
          tables: const [50, 100, 250, 500, 1000, 5000, 25000, 100000],
          freeTable: false,
          quickRules: GameRules.of(game),
          rankedRules: GameRules.of(game),
          tournamentFees: const [],
          freeTournaments: true,
          winnerPercent: 70,
        ),
  },
);

/// Friends round a card table, in the seats from 0.
List<RoomPlayer> cardPlayers(int count) => [
  for (final (seat, name) in const [
    'Ali',
    'Sara',
    'Omar',
    'Hina',
    'Bilal',
    'Zara',
  ].take(count).indexed)
    RoomPlayer(userId: name.toLowerCase(), name: name, seat: seat),
];
