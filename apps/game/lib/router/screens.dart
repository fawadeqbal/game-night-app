import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/activities/activities_screen.dart';
import 'package:game_night/features/auth/name_screen.dart';
import 'package:game_night/features/auth/save_screen.dart';
import 'package:game_night/features/auth/sign_in_screen.dart';
import 'package:game_night/features/calendar/calendar_screen.dart';
import 'package:game_night/features/clubs/club_screen.dart';
import 'package:game_night/features/clubs/clubs_screen.dart';
import 'package:game_night/features/clubs/join_club_screen.dart';
import 'package:game_night/features/daily/daily_gate.dart';
import 'package:game_night/features/friends/add_friend_screen.dart';
import 'package:game_night/features/friends/friends_screen.dart';
import 'package:game_night/features/history/history_screen.dart';
import 'package:game_night/features/history/scorecard_screen.dart';
import 'package:game_night/features/home/home_screen.dart';
import 'package:game_night/features/inventory/inventory_screen.dart';
import 'package:game_night/features/invites/invited_screen.dart';
import 'package:game_night/features/invites/invites_screen.dart';
import 'package:game_night/features/join/join_screen.dart';
import 'package:game_night/features/leaderboard/leaderboard_screen.dart';
import 'package:game_night/features/local/local_gate.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/locker/locker_screen.dart';
import 'package:game_night/features/lucky/lucky_screen.dart';
import 'package:game_night/features/nearby/nearby_screen.dart';
import 'package:game_night/features/new_room/choose_game_screen.dart';
import 'package:game_night/features/new_room/new_room_gate.dart';
import 'package:game_night/features/notifications/notifications_screen.dart';
import 'package:game_night/features/profile/player_screen.dart';
import 'package:game_night/features/profile/profile_screen.dart';
import 'package:game_night/features/quick/quick_gate.dart';
import 'package:game_night/features/ranked/ranked_screen.dart';
import 'package:game_night/features/ranked/season_screen.dart';
import 'package:game_night/features/replay/clip_screen.dart';
import 'package:game_night/features/replay/replay_screen.dart';
import 'package:game_night/features/room/room_screen.dart';
import 'package:game_night/features/rooms/open_rooms_screen.dart';
import 'package:game_night/features/rooms/rooms_screen.dart';
import 'package:game_night/features/rules/how_to_play.dart';
import 'package:game_night/features/settings/fair_dice_screen.dart';
import 'package:game_night/features/settings/settings_screen.dart';
import 'package:game_night/features/shell/closed_screens.dart';
import 'package:game_night/features/stash/stash_screen.dart';
import 'package:game_night/features/store/store_screen.dart';
import 'package:game_night/features/support/support_screen.dart';
import 'package:game_night/features/support/ticket_screen.dart';
import 'package:game_night/features/tournaments/cup_session.dart';
import 'package:game_night/features/tournaments/new_tournament_screen.dart';
import 'package:game_night/features/tournaments/tournament_screen.dart';
import 'package:game_night/features/tournaments/tournaments_screen.dart';
import 'package:game_night/features/tournaments/watch_screen.dart';
import 'package:game_night/features/training/training_gate.dart';
import 'package:game_night/features/wallet/wallet_screen.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_domain/gn_domain.dart';

/// The screen at an address, or why it is closed for this player now.
class GuardedScreen extends ConsumerStatefulWidget {
  const GuardedScreen(this.screen, {this.argument, super.key});

  final AppScreen screen;

  /// What it is about, such as a room's code, or its tab.
  final String? argument;

  @override
  ConsumerState<GuardedScreen> createState() => _GuardedScreenState();
}

class _GuardedScreenState extends ConsumerState<GuardedScreen> {
  /// A screen that is open stays open when the connection drops, so nothing
  /// typed or shown is lost.
  bool _hasOpened = false;

  AppScreen get screen => widget.screen;

  @override
  Widget build(BuildContext context) {
    final access = Access.of(
      screen,
      ref.watch(accountProvider),
      ref.watch(configProvider),
      isOnline: ref.watch(isOnlineProvider) || _hasOpened,
    );
    if (access is Allowed) _hasOpened = true;
    return switch (access) {
      Allowed() => _build(),
      GuestsOut(:final gate) => GuestGateScreen(screen, gate),
      FeatureOff() => FeatureOffScreen(screen),
      NeedsOnline() => NeedsOnlineScreen(screen),
    };
  }

  /// Each feature replaces its line here when it is built.
  Widget _build() => switch (screen) {
    AppScreen.home => const HomeScreen(),
    AppScreen.login => const SignInScreen(),
    AppScreen.name => const NameScreen(),
    AppScreen.save => const SaveScreen(),
    AppScreen.settings => const SettingsScreen(),
    AppScreen.fair => const FairDiceScreen(),
    AppScreen.play => const ChooseGameScreen(),
    AppScreen.newRoom => NewRoomGate(widget.argument),
    AppScreen.cpu => LocalGate(LocalMode.computer, widget.argument),
    AppScreen.training => TrainingGate(widget.argument),
    AppScreen.dailyShot => DailyGate(widget.argument),
    AppScreen.offline => LocalGate(LocalMode.onePhone, widget.argument),
    AppScreen.nearby => NearbyGate(widget.argument),
    AppScreen.quick => QuickGate(widget.argument),
    AppScreen.ranked => const RankedScreen(),
    AppScreen.leaderboard => const LeaderboardScreen(),
    AppScreen.season => SeasonScreen(widget.argument),
    AppScreen.history => const HistoryScreen(),
    AppScreen.notifications => NotificationsScreen(widget.argument),
    AppScreen.support => switch (int.tryParse(widget.argument ?? '')) {
      final id? => TicketScreen(id, key: ValueKey(id)),
      null => const SupportScreen(),
    },
    AppScreen.rooms => const RoomsScreen(),
    AppScreen.tournaments => const TournamentsScreen(),
    AppScreen.tournament => switch (widget.argument) {
      final code? => TournamentScreen(
        CupSession.isId(code) ? code : code.toUpperCase(),
        key: ValueKey(code),
      ),
      null => NotReadyScreen(screen),
    },
    AppScreen.newTournament => NewTournamentGate(widget.argument),
    AppScreen.openRooms => OpenRoomsScreen(widget.argument),
    AppScreen.rules => const HowToScreen(),
    AppScreen.join => switch (widget.argument) {
      final asked? => JoinScreen(
        JoinCode.of(asked.split('-').first),
        place: int.tryParse(asked.split('-').last),
      ),
      null => NotReadyScreen(screen),
    },
    AppScreen.room => switch (widget.argument) {
      final code? => RoomScreen(code.toUpperCase(), key: ValueKey(code)),
      null => NotReadyScreen(screen),
    },
    AppScreen.friends => const FriendsScreen(),
    AppScreen.addFriend => switch (widget.argument) {
      final code? => AddFriendScreen(code, key: ValueKey(code)),
      null => const FriendsScreen(),
    },
    AppScreen.clubs => const ClubsScreen(),
    AppScreen.club => switch (widget.argument) {
      final id? => ClubScreen(id, key: ValueKey(id)),
      null => const ClubsScreen(),
    },
    AppScreen.joinClub => switch (widget.argument) {
      final code? => JoinClubScreen(JoinCode.of(code), key: ValueKey(code)),
      null => const ClubsScreen(),
    },
    AppScreen.watch => switch (widget.argument) {
      final id? => WatchScreen(id, key: ValueKey(id)),
      null => NotReadyScreen(screen),
    },
    AppScreen.profile => const ProfileScreen(),
    AppScreen.player => switch (widget.argument) {
      final id? => PlayerScreen(id, key: ValueKey(id)),
      null => const ProfileScreen(),
    },
    AppScreen.inventory => const InventoryScreen(),
    AppScreen.wallet => const WalletScreen(),
    AppScreen.activities => ActivitiesScreen(widget.argument),
    AppScreen.calendar => const CalendarScreen(),
    AppScreen.lucky => const LuckyScreen(),
    AppScreen.invite => const InvitesScreen(),
    AppScreen.invited => switch (widget.argument) {
      final code? => InvitedScreen(code, key: ValueKey(code)),
      null => const InvitesScreen(),
    },
    AppScreen.stash => const StashScreen(),
    AppScreen.store => StoreScreen(widget.argument),
    AppScreen.shop => LockerScreen(widget.argument),
    AppScreen.game => switch (widget.argument) {
      final id? => ScorecardScreen(id, key: ValueKey(id)),
      null => const HistoryScreen(),
    },
    AppScreen.replay => switch (widget.argument) {
      final id? => ReplayScreen(id, key: ValueKey(id)),
      null => NotReadyScreen(screen),
    },
    AppScreen.clip => switch (widget.argument) {
      final id? => ClipScreen(id, key: ValueKey(id)),
      null => NotReadyScreen(screen),
    },
  };
}
