import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// One tile of the menu.
final class MenuPlace {
  const MenuPlace(this.screen, this.label, this.icon);

  final AppScreen screen;
  final String label;
  final GameIconData icon;
}

typedef MenuSection = ({String title, MenuHue hue, List<MenuPlace> places});

/// What the menu holds, in order: games to start first, the player's own
/// things last. A new screen gets its line here.
List<MenuSection> menuGroups(
  AppLocalizations words, {
  bool isInBrowser = false,
}) => [
  (
    title: words.play,
    hue: MenuHue.play,
    places: [
      MenuPlace(AppScreen.quick, words.titleQuick, GameIcons.bolt),
      MenuPlace(AppScreen.play, words.createRoom, GameIcons.kindPlus),
      MenuPlace(AppScreen.cpu, words.titleCpu, GameIcons.bot),
      MenuPlace(AppScreen.offline, words.offline, GameIcons.table),
      MenuPlace(AppScreen.rooms, words.menuRooms, GameIcons.rooms),
      MenuPlace(
        AppScreen.openRooms,
        words.titleOpenRooms,
        GameIcons.resultGlobe,
      ),
      MenuPlace(AppScreen.join, words.join, GameIcons.join),
      if (!isInBrowser)
        MenuPlace(AppScreen.nearby, words.titleNearby, GameIcons.cupUsers),
    ],
  ),
  (
    title: words.menuCompete,
    hue: MenuHue.play,
    places: [
      MenuPlace(AppScreen.ranked, words.titleRanked, GameIcons.medal),
      MenuPlace(AppScreen.season, words.titleSeason, GameIcons.podium),
      MenuPlace(AppScreen.tournaments, words.titleTournaments, GameIcons.cup),
      MenuPlace(
        AppScreen.leaderboard,
        words.titleLeaderboard,
        GameIcons.trophy,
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
      ),
      MenuPlace(AppScreen.calendar, words.titleCalendar, GameIcons.menuCal),
      MenuPlace(AppScreen.stash, words.titleStash, GameIcons.ecoicChest),
      MenuPlace(AppScreen.lucky, words.titleLucky, GameIcons.menuLuck),
    ],
  ),
  (
    title: words.titleShop,
    hue: MenuHue.shop,
    places: [
      MenuPlace(AppScreen.store, words.titleShop, GameIcons.ecoicCart),
      MenuPlace(AppScreen.shop, words.titleLocker, GameIcons.locker),
      MenuPlace(AppScreen.inventory, words.titleInventory, GameIcons.menuBag),
      MenuPlace(AppScreen.wallet, words.titleWallet, GameIcons.menuWallet),
    ],
  ),
  (
    title: words.titleFriends,
    hue: MenuHue.friends,
    places: [
      MenuPlace(AppScreen.friends, words.titleFriends, GameIcons.friends),
      MenuPlace(AppScreen.clubs, words.titleClubs, GameIcons.menuClub),
      MenuPlace(AppScreen.invite, words.menuInvite, GameIcons.gift),
      MenuPlace(AppScreen.notifications, words.menuInbox, GameIcons.bell),
    ],
  ),
  (
    title: words.menuYou,
    hue: MenuHue.you,
    places: [
      MenuPlace(AppScreen.profile, words.menuProfile, GameIcons.menuUser),
      MenuPlace(AppScreen.history, words.menuMyGames, GameIcons.games),
      MenuPlace(AppScreen.settings, words.settings, GameIcons.menuGear),
      MenuPlace(AppScreen.rules, words.titleRules, GameIcons.help),
      MenuPlace(AppScreen.fair, words.menuFair, GameIcons.menuDice),
      MenuPlace(AppScreen.support, words.menuSupport, GameIcons.chat),
    ],
  ),
];
