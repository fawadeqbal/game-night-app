import 'dart:ui' show Color;

import 'package:game_night/app/alert_phone.dart';
import 'package:game_night/app/code_scanner.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/app/home_widgets.dart';
import 'package:game_night/app/kept_photo.dart';
import 'package:game_night/app/photo_picker.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/sharing.dart';
import 'package:game_night/bootstrap/first_board.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_voice/gn_voice.dart';

/// Opens what is kept on the phone, signs the player back in and starts the
/// sync. Nothing here waits for the network, so the app opens as fast
/// without it.
Future<Services> servicesOver(
  BackendConfig config, {
  required LocalDatabase database,
  required SessionStore sessions,
  required Connectivity connectivity,
  required Sharing sharing,
  required SoundPlayer sounds,
  required PhotoPicker photos,
  required PictureFiles pictures,
  bool isSmallPhone = false,
  bool isInBrowser = false,
  AlertPhone alertPhone = const NoAlerts(),
  required VoicePhone voicePhone,
  required Future<String> Function() timeZone,
  required Future<DeviceFacts> Function()? facts,
  required NearbyTransport nearby,
  required ProximityFinder proximity,
  required CodeScanner scanner,
  required Future<void> Function({required bool on}) keepAwake,
  HomeWidgets homeWidgets = const NoHomeWidgets(),
  void Function(Color color)? paintEdges,
}) async {
  final backend = Backend.connect(config, copies: LocalCopies(database));
  final alerts = SupabaseAlertsRepository(backend);
  final auth = SupabaseAuthRepository(
    backend,
    sessions,
    beforeSignOut: () => stopAlerts(alertPhone, alerts),
  );
  await auth.restore();
  final settings = SettingsStore(database);
  await forgetFirstBoard(settings);
  final sync = PlayerSync(backend);
  final engine = sync.engine(auth, connectivity)..start();
  final clock = ServerClock(backend);
  final rooms = SupabaseRoomsRepository(backend);
  return Services(
    auth: auth,
    config: SupabaseConfigRepository(backend),
    profile: SupabaseProfileRepository(backend),
    progress: SupabaseProgressRepository(backend),
    training: SupabaseTrainingRepository(backend),
    dailyShot: SupabaseDailyShotRepository(backend),
    history: SupabaseHistoryRepository(backend),
    friends: SupabaseFriendsRepository(backend),
    notifications: SupabaseNotificationsRepository(backend),
    rewards: SupabaseRewardsRepository(backend),
    store: SupabaseStoreRepository(backend),
    online: SupabaseOnlineRepository(backend, clock),
    devices: SupabaseDevicesRepository(backend, settings, facts),
    alerts: alerts,
    alertPhone: alertPhone,
    matchmaking: SupabaseMatchmakingRepository(backend),
    rooms: rooms,
    roomChannels: SupabaseRoomChannels(backend, rooms),
    moves: SupabaseGameMoves(backend),
    voiceServers: SupabaseVoiceServersRepository(backend),
    voicePhone: voicePhone,
    nearby: nearby,
    proximity: proximity,
    scanner: scanner,
    ongoing: SupabaseOngoingRepository(backend),
    seasons: SupabaseSeasonsRepository(backend),
    tournaments: SupabaseTournamentsRepository(backend),
    weeklyCups: SupabaseWeeklyCupsRepository(backend),
    clubs: SupabaseClubsRepository(backend),
    support: SupabaseSupportRepository(backend),
    outbox: sync.outbox,
    settings: settings,
    saved: await settings.all(),
    connectivity: connectivity,
    clock: clock,
    sharing: sharing,
    sounds: sounds,
    photos: photos,
    pictures: pictures,
    isSmallPhone: isSmallPhone,
    isInBrowser: isInBrowser,
    timeZone: timeZone,
    keepAwake: keepAwake,
    homeWidgets: homeWidgets,
    paintEdges: paintEdges,
    refresh: ({all = false}) async {
      final copies = all ? engine.syncAll() : engine.syncStale();
      await (clock.sync(), copies).wait;
    },
  );
}
