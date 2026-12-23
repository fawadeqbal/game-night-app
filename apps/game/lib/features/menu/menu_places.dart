import 'package:game_night/app/waiting.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// One tile of the menu.
final class MenuPlace {
  const MenuPlace(
    this.screen,
    this.label,
    this.icon, {
    this.count = 0,
    this.hasNews = false,
  });

  final AppScreen screen;
  final String label;
  final GameIconData icon;

  /// How many things wait there.
  final int count;

  /// Something waits that has no number.
  final bool hasNews;
}

typedef MenuSection = ({String title, MenuHue hue, List<MenuPlace> places});

/// What the menu holds, in order. A new screen gets its line here.
List<MenuSection> menuGroups(
  AppLocalizations words,
  Waiting waiting, {
  bool isInBrowser = false,
}) => [
  (
    title: words.play,
    hue: MenuHue.play,
    places: [
      MenuPlace(AppScreen.play, words.play, GameIcons.play),
      MenuPlace(AppScreen.quick, words.titleQuick, GameIcons.bolt),
      MenuPlace(AppScreen.ranked, words.titleRanked, GameIcons.medal),
      MenuPlace(AppScreen.season, words.titleSeason, GameIcons.podium),
      MenuPlace(
        AppScreen.tournaments,
        words.titleTournaments,
        GameIcons.cup,
        count: waiting.tournamentInvites,
      ),
      MenuPlace(AppScreen.cpu, words.titleCpu, GameIcons.bot),
      MenuPlace(AppScreen.offline, words.offline, GameIcons.table),
      if (!isInBrowser)
        MenuPlace(AppScreen.nearby, words.titleNearby, GameIcons.cupUsers),
      MenuPlace(AppScreen.join, words.join, GameIcons.join),
      MenuPlace(
        AppScreen.rooms,
        words.menuRooms,
        GameIcons.rooms,
        count: waiting.gameInvites,
      ),
      MenuPlace(
        AppScreen.openRooms,
        words.titleOpenRooms,
        GameIcons.resultGlobe,
      ),
    ],
  ),
  (
    title: words.menuRewards,
    hue: MenuHue.rewards,
    places: [
      MenuPlace(
        AppScreen.activities,
        words.titleActivities,
        GameIcons.ecoicGoals,
        count: waiting.activities,
        hasNews: waiting.isRewardReady,
      ),
      MenuPlace(
        AppScreen.calendar,
        words.titleCalendar,
        GameIcons.menuCal,
        hasNews: waiting.isCalendarReady,
      ),
      MenuPlace(
        AppScreen.stash,
        words.titleStash,
        GameIcons.ecoicChest,
        count: waiting.stash,
      ),
      MenuPlace(
        AppScreen.lucky,
        words.titleLucky,
        GameIcons.menuLuck,
        count: waiting.luckyRolls,
      ),
      MenuPlace(AppScreen.invite, words.menuInvite, GameIcons.gift),
    ],
  ),
  (
    title: words.titleShop,
    hue: MenuHue.shop,
    places: [
      MenuPlace(
        AppScreen.store,
        words.titleShop,
        GameIcons.ecoicCart,
        hasNews: waiting.isShopNew,
      ),
      MenuPlace(AppScreen.shop, words.titleLocker, GameIcons.locker),
      MenuPlace(AppScreen.inventory, words.titleInventory, GameIcons.menuBag),
      MenuPlace(AppScreen.wallet, words.titleWallet, GameIcons.menuWallet),
    ],
  ),
  (
    title: words.titleFriends,
    hue: MenuHue.friends,
    places: [
      MenuPlace(
        AppScreen.friends,
        words.titleFriends,
        GameIcons.friends,
        count: waiting.friendRequests,
      ),
      MenuPlace(AppScreen.clubs, words.titleClubs, GameIcons.menuClub),
      MenuPlace(
        AppScreen.leaderboard,
        words.titleLeaderboard,
        GameIcons.trophy,
      ),
      MenuPlace(AppScreen.history, words.menuMyGames, GameIcons.games),
      MenuPlace(
        AppScreen.notifications,
        words.menuInbox,
        GameIcons.bell,
        count: waiting.unread,
      ),
    ],
  ),
  (
    title: words.menuYou,
    hue: MenuHue.you,
    places: [
      MenuPlace(AppScreen.profile, words.menuProfile, GameIcons.menuUser),
      MenuPlace(AppScreen.settings, words.settings, GameIcons.menuGear),
      MenuPlace(AppScreen.rules, words.titleRules, GameIcons.help),
      MenuPlace(AppScreen.fair, words.menuFair, GameIcons.menuDice),
    ],
  ),
];
