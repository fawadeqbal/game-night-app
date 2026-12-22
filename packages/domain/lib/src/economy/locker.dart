import 'package:gn_domain/src/economy/reward.dart';
import 'package:gn_domain/src/economy/store.dart';
import 'package:gn_domain/src/progress/progress.dart';

/// Something to do that gives a look.
enum LookQuest {
  winTen,
  winFifty,
  playTwentyFive,
  playHundred,
  sevenDays,
  reachFinal,
  winTournament,
  ownTwelve,
}

/// The kinds of looks in the locker, with those this app can draw, in the
/// order they are shown. The server knows the kinds by [name].
enum LookKind {
  dice([
    'classic',
    'ruby',
    'ocean',
    'emerald',
    'marble',
    'ice',
    'midnight',
    'candy',
    'neon',
    'wood',
    'gold',
    'galaxy',
    'lava',
    ..._premium,
  ]),
  theme([
    'classic',
    'emerald',
    'ocean',
    'midnight',
    'sunset',
    'royal',
    'sakura',
    'desert',
    'arctic',
    'wood',
    'galaxy',
    'arcade',
    ..._premium,
  ]),
  frame(
    [
      'none',
      'silver',
      'ice',
      'neon',
      'gold',
      'rainbow',
      'fire',
      'loyal',
      'champion',
      ..._premium,
    ],
    quests: {
      'fire': LookQuest.winTen,
      'loyal': LookQuest.sevenDays,
      'champion': LookQuest.winTournament,
    },
  ),
  title(
    [
      'none',
      'rookie',
      'regular',
      'veteran',
      'winner',
      'royalty',
      'loyal',
      'finalist',
      'champion',
      'collector',
      'roller',
      'legend',
    ],
    quests: {
      'regular': LookQuest.playTwentyFive,
      'veteran': LookQuest.playHundred,
      'winner': LookQuest.winTen,
      'royalty': LookQuest.winFifty,
      'loyal': LookQuest.sevenDays,
      'finalist': LookQuest.reachFinal,
      'champion': LookQuest.winTournament,
      'collector': LookQuest.ownTwelve,
    },
  ),
  sound(['classic', 'arcade', 'chimes']),

  /// Not worn: everyone who has a pack can send from it.
  stickers(['party', 'royal']);

  const LookKind(this.ids, {this.quests = const {}});

  /// Looks the server doesn't know until they go on sale, and which older apps
  /// don't know.
  static const _premium = ['onyx', 'mughal', 'truck'];

  final List<String> ids;
  final Map<String, LookQuest> quests;

  bool get isWorn => this != stickers;

  LookId look(String id) => LookId(name, id);

  /// This kind as it is for a player, without what can't be had any more.
  /// Prices are missing until [prices] are known, and with them the looks that
  /// may not be on sale yet.
  List<LockerLook> forPlayer(Progress progress, PriceList? prices) => [
    for (final id in ids)
      if (LockerLook(
            this,
            id,
            isOwned: progress.owns(name, id),
            isInUse: isWorn && progress.equipped[name] == id,
            coins: prices?.looks[look(id)]?.coins,
            gems: prices?.looks[look(id)]?.gems,
            level: prices?.looks[look(id)]?.level,
            quest: quests[id],
          )
          case final mine
          when mine.isOwned ||
              mine.quest != null ||
              !(prices?.looks[look(id)]?.retired ?? _premium.contains(id)))
        mine,
  ];
}

/// One look, and how a player stands with it.
final class LockerLook {
  const LockerLook(
    this.kind,
    this.id, {
    required this.isOwned,
    required this.isInUse,
    this.coins,
    this.gems,
    this.level,
    this.quest,
  });

  final LookKind kind;
  final String id;
  final bool isOwned;
  final bool isInUse;

  /// What it costs. Null when it can't be paid that way.
  final int? coins;
  final int? gems;

  /// It is a gift at this level.
  final int? level;
  final LookQuest? quest;

  LookId get look => kind.look(id);
}

/// Things that are used up. [id] is what the server calls them.
enum LockerItem {
  boost('boost'),
  swap('reroll'),
  freeze('freeze'),
  reroll('dice_reroll');

  const LockerItem(this.id);

  final String id;

  /// The others are used for the player when they are needed.
  bool get isStartedByHand => this == boost;
}
