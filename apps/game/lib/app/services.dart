import 'dart:async';
import 'dart:ui' show Color;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/alert_phone.dart';
import 'package:game_night/app/code_scanner.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/app/home_widgets.dart';
import 'package:game_night/app/kept_photo.dart';
import 'package:game_night/app/photo_picker.dart';
import 'package:game_night/app/sharing.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_voice/gn_voice.dart';

/// Everything the screens may ask for, as interfaces. `bootstrap` makes the
/// real ones and tests make their own, so nothing above this line knows where
/// data comes from.
final class Services {
  const Services({
    required this.auth,
    required this.config,
    required this.profile,
    required this.progress,
    required this.training,
    required this.dailyShot,
    required this.history,
    required this.friends,
    required this.notifications,
    required this.rewards,
    required this.store,
    required this.online,
    required this.devices,
    required this.alerts,
    required this.alertPhone,
    required this.matchmaking,
    required this.rooms,
    required this.roomChannels,
    required this.moves,
    required this.voiceServers,
    required this.voicePhone,
    required this.nearby,
    required this.proximity,
    required this.scanner,
    required this.ongoing,
    required this.seasons,
    required this.tournaments,
    required this.weeklyCups,
    required this.clubs,
    required this.support,
    required this.outbox,
    required this.settings,
    required this.connectivity,
    required this.refresh,
    required this.keepAwake,
    required this.sharing,
    required this.sounds,
    required this.photos,
    required this.pictures,
    required this.timeZone,
    this.homeWidgets = const NoHomeWidgets(),
    this.paintEdges,
    this.saved = const {},
    this.isSmallPhone = false,
    this.isInBrowser = false,
    this.clock = const SystemClock(),
  });

  final AuthRepository auth;
  final ConfigRepository config;
  final ProfileRepository profile;
  final ProgressRepository progress;
  final TrainingRepository training;
  final DailyShotRepository dailyShot;
  final HistoryRepository history;
  final FriendsRepository friends;
  final NotificationsRepository notifications;
  final RewardsRepository rewards;
  final StoreRepository store;
  final OnlineRepository online;
  final DevicesRepository devices;
  final AlertsRepository alerts;

  /// Notifications while the game is closed, as this phone allows them.
  final AlertPhone alertPhone;
  final MatchmakingRepository matchmaking;
  final RoomsRepository rooms;
  final RoomChannels roomChannels;
  final GameMoves moves;
  final VoiceServersRepository voiceServers;

  /// The microphone and the way to other phones, for talking.
  final VoicePhone voicePhone;

  /// Friends in the same place, without the server.
  final NearbyTransport nearby;

  /// The friend whose phone is held next to this one.
  final ProximityFinder proximity;
  final CodeScanner scanner;
  final OngoingRepository ongoing;
  final SeasonsRepository seasons;
  final TournamentsRepository tournaments;
  final WeeklyCupsRepository weeklyCups;
  final ClubsRepository clubs;

  /// Writing with the Game Night team.
  final SupportRepository support;
  final Outbox outbox;
  final LocalSettings settings;

  /// What [settings] held when the app opened, so nothing flashes.
  final Map<String, String> saved;
  final Connectivity connectivity;
  final Clock clock;

  /// Renews what is old, for when the app comes to the front, or [all] when
  /// the player asks.
  final Future<void> Function({bool all}) refresh;

  /// Gives what is around the app, such as the page it is on in a browser, the
  /// colour of its screens. Null where nothing is around it.
  final void Function(Color color)? paintEdges;

  /// Whether the phone's screen stays on by itself.
  final Future<void> Function({required bool on}) keepAwake;
  final Sharing sharing;

  /// With little memory: it starts with less to draw.
  final bool isSmallPhone;

  /// Without what only an installed app can do: finding phones nearby and
  /// scanning codes.
  final bool isInBrowser;
  final SoundPlayer sounds;
  final PhotoPicker photos;
  final PictureFiles pictures;

  /// Where the phone is by its clock, such as "Asia/Karachi".
  final Future<String> Function() timeZone;

  /// What the player put on the phone's home screen.
  final HomeWidgets homeWidgets;
}

final servicesProvider = Provider<Services>(
  (ref) => throw StateError('Services are given to the app when it starts'),
);

/// The signed-in player, or null.
final accountProvider = NotifierProvider<AccountNotifier, Account?>(
  AccountNotifier.new,
);

final class AccountNotifier extends Notifier<Account?> {
  @override
  Account? build() {
    final auth = ref.watch(servicesProvider).auth;
    final changes = auth.watch().listen((account) => state = account);
    ref.onDispose(changes.cancel);
    return auth.current;
  }
}

/// What the team switched on and off. Everything is on until it is known.
final configProvider = NotifierProvider<ConfigNotifier, AppConfig>(
  ConfigNotifier.new,
);

final class ConfigNotifier extends Notifier<AppConfig> {
  @override
  AppConfig build() {
    final config = ref.watch(servicesProvider).config;
    final kept = config.current();
    final changes = kept.watch().listen((copy) {
      if (copy != null) state = copy.value;
    });
    ref.onDispose(changes.cancel);
    return kept.atHand?.value ?? const AppConfig();
  }
}

/// The choices kept on this phone, by name. Known from the first frame.
final settingsProvider =
    NotifierProvider<SettingsNotifier, Map<String, String>>(
      SettingsNotifier.new,
    );

final class SettingsNotifier extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => ref.watch(servicesProvider).saved;

  /// Shows at once and is saved behind it. Null goes back to the default.
  void set(String name, String? value) {
    state = {
      for (final MapEntry(key: saved, value: old) in state.entries)
        if (saved != name) saved: old,
      name: ?value,
    };
    unawaited(ref.read(servicesProvider).settings.set(name, value));
  }
}

/// Follows [kept] from what is at hand, so whoever listens has a value in their
/// first picture.
Stream<Copy<T>?> watchKept<T>(Kept<T> kept) => Stream.multi((listener) {
  if (kept.atHand case final copy?) listener.addSync(copy);
  final changes = kept.watch().listen(listener.add, onError: listener.addError);
  listener.onCancel = changes.cancel;
});

/// What the player has earned, as this phone knows it. Null until it does.
final progressProvider = StreamProvider<Copy<Progress>?>((ref) {
  ref.watch(accountProvider.select((account) => account?.id));
  return watchKept(ref.watch(servicesProvider).progress.mine());
});
