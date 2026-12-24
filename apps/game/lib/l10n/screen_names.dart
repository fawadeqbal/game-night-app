import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';

extension ScreenNames on AppLocalizations {
  /// What a screen is called in its bar.
  String screenName(AppScreen screen) => switch (screen) {
    AppScreen.home || AppScreen.login || AppScreen.name => appTitle,
    AppScreen.save => titleSave,
    AppScreen.settings => settings,
    AppScreen.fair => titleFair,
    AppScreen.rules => titleRules,
    AppScreen.notifications => titleNotifications,
    AppScreen.play => createRoom,
    AppScreen.newRoom => titleNewRoom,
    AppScreen.join => titleJoin,
    AppScreen.room => titleRoom,
    AppScreen.rooms => titleRooms,
    AppScreen.openRooms => titleOpenRooms,
    AppScreen.watch => titleWatch,
    AppScreen.quick => titleQuick,
    AppScreen.ranked => titleRanked,
    AppScreen.cpu => titleCpu,
    AppScreen.offline => titleOffline,
    AppScreen.nearby => titleNearby,
    AppScreen.history => titleHistory,
    AppScreen.game => titleGame,
    AppScreen.replay => titleReplay,
    AppScreen.clip => clipShare,
    AppScreen.tournaments => titleTournaments,
    AppScreen.newTournament => titleNewTournament,
    AppScreen.tournament => titleTournament,
    AppScreen.season => titleSeason,
    AppScreen.leaderboard => titleLeaderboard,
    AppScreen.clubs => titleClubs,
    AppScreen.club || AppScreen.joinClub => titleClub,
    AppScreen.friends => titleFriends,
    AppScreen.addFriend => titleAddFriend,
    AppScreen.invite || AppScreen.invited => titleInvite,
    AppScreen.player => titlePlayer,
    AppScreen.profile => titleProfile,
    AppScreen.shop => titleLocker,
    AppScreen.store => titleShop,
    AppScreen.stash => titleStash,
    AppScreen.inventory => titleInventory,
    AppScreen.activities => titleActivities,
    AppScreen.calendar => titleCalendar,
    AppScreen.lucky => titleLucky,
    AppScreen.wallet => titleWallet,
  };

  String gateTitle(GuestGate gate) => switch (gate) {
    GuestGate.quickMatch => gateQuickMatch,
    GuestGate.ranked => gateRanked,
    GuestGate.season => gateSeason,
    GuestGate.tournaments => gateTournaments,
    GuestGate.clubs => gateClubs,
    GuestGate.friends => gateFriends,
  };
}
