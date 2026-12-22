import 'dart:async';
import 'dart:io';

import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:game_night/app/code_scanner.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/app/home_widgets.dart';
import 'package:game_night/app/kept_photo.dart';
import 'package:game_night/app/photo_picker.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/sharing.dart';
import 'package:game_night/bootstrap/phone_close_radio.dart';
import 'package:game_night/bootstrap/phone_code_scanner.dart';
import 'package:game_night/bootstrap/phone_connectivity.dart';
import 'package:game_night/bootstrap/phone_home_widgets.dart';
import 'package:game_night/bootstrap/phone_local_network.dart';
import 'package:game_night/bootstrap/phone_memory.dart';
import 'package:game_night/bootstrap/phone_nearby_radio.dart';
import 'package:game_night/bootstrap/phone_photo_picker.dart';
import 'package:game_night/bootstrap/phone_picture_files.dart';
import 'package:game_night/bootstrap/phone_sharing.dart';
import 'package:game_night/bootstrap/phone_sounds.dart';
import 'package:game_night/bootstrap/phone_voice.dart';
import 'package:game_night/bootstrap/secure_session_store.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_nearby/gn_nearby.dart';
import 'package:gn_voice/gn_voice.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Everything this phone brings to the app.
Future<Services> liveServices(CrashReporter crash) async {
  final (database, connectivity) = await (
    _openDatabase(crash),
    PhoneConnectivity.create(),
  ).wait;
  return servicesOver(
    BackendConfig.fromEnvironment(),
    database: database,
    sessions: const SecureSessionStore(),
    connectivity: connectivity,
    sharing: const PhoneSharing(),
    sounds: PhoneSounds(),
    photos: PhonePhotoPicker(),
    pictures: PhonePictureFiles(),
    isSmallPhone: isSmallPhone(),
    voicePhone: const PhoneVoice(),
    timeZone: () async => (await FlutterTimezone.getLocalTimezone()).identifier,
    nearby: EveryWay([
      WifiTransport(PhoneLocalNetwork()),
      if (Platform.isAndroid) RadioTransport(const PhoneNearbyRadio()),
    ]),
    proximity: BluetoothFinder(const PhoneCloseRadio()),
    scanner: const PhoneCodeScanner(),
    keepAwake: ({required on}) => WakelockPlus.toggle(enable: on),
    homeWidgets: const PhoneHomeWidgets(),
  );
}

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
  required VoicePhone voicePhone,
  required Future<String> Function() timeZone,
  required NearbyTransport nearby,
  required ProximityFinder proximity,
  required CodeScanner scanner,
  required Future<void> Function({required bool on}) keepAwake,
  HomeWidgets homeWidgets = const NoHomeWidgets(),
}) async {
  final backend = Backend.connect(config, copies: LocalCopies(database));
  final auth = SupabaseAuthRepository(backend, sessions);
  await auth.restore();
  final settings = SettingsStore(database);
  final sync = PlayerSync(backend);
  final engine = sync.engine(auth, connectivity)..start();
  final clock = ServerClock(backend);
  final rooms = SupabaseRoomsRepository(backend);
  return Services(
    auth: auth,
    config: SupabaseConfigRepository(backend),
    profile: SupabaseProfileRepository(backend),
    progress: SupabaseProgressRepository(backend),
    history: SupabaseHistoryRepository(backend),
    friends: SupabaseFriendsRepository(backend),
    notifications: SupabaseNotificationsRepository(backend),
    rewards: SupabaseRewardsRepository(backend),
    store: SupabaseStoreRepository(backend),
    online: SupabaseOnlineRepository(backend, clock),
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
    timeZone: timeZone,
    keepAwake: keepAwake,
    homeWidgets: homeWidgets,
    refresh: ({all = false}) async {
      final copies = all ? engine.syncAll() : engine.syncStale();
      await (clock.sync(), copies).wait;
    },
  );
}

/// A phone that is full or refuses the file still gets to play; it only
/// forgets when the app closes.
Future<LocalDatabase> _openDatabase(CrashReporter crash) async {
  try {
    final folder = await getApplicationSupportDirectory();
    return await LocalDatabase.open(File(p.join(folder.path, 'game.db')));
  } on Object catch (error, stack) {
    unawaited(crash.record(error, stack));
    return LocalDatabase.inMemory();
  }
}
