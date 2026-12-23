import 'dart:io';

import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/bootstrap/live_services.dart';
import 'package:game_night/bootstrap/phone_alerts.dart';
import 'package:game_night/bootstrap/phone_close_radio.dart';
import 'package:game_night/bootstrap/phone_code_scanner.dart';
import 'package:game_night/bootstrap/phone_connectivity.dart';
import 'package:game_night/bootstrap/phone_database.dart';
import 'package:game_night/bootstrap/phone_facts.dart';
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
import 'package:gn_nearby/gn_nearby.dart';
import 'package:path_provider/path_provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Everything this phone brings to the app.
Future<Services> liveServices(CrashReporter crash) async {
  const sessions = SecureSessionStore();
  final (database, connectivity) = await (
    openPhoneDatabase(getApplicationSupportDirectory, sessions, crash),
    PhoneConnectivity.create(),
  ).wait;
  return servicesOver(
    BackendConfig.fromEnvironment(),
    database: database,
    sessions: sessions,
    connectivity: connectivity,
    sharing: const PhoneSharing(),
    sounds: PhoneSounds(),
    photos: PhonePhotoPicker(),
    pictures: PhonePictureFiles(),
    isSmallPhone: isSmallPhone(),
    voicePhone: const PhoneVoice(),
    timeZone: _timeZone,
    facts: () => phoneFacts(_timeZone),
    nearby: EveryWay([
      WifiTransport(PhoneLocalNetwork()),
      if (Platform.isAndroid) RadioTransport(const PhoneNearbyRadio()),
    ]),
    proximity: BluetoothFinder(const PhoneCloseRadio()),
    scanner: const PhoneCodeScanner(),
    keepAwake: ({required on}) => WakelockPlus.toggle(enable: on),
    homeWidgets: const PhoneHomeWidgets(),
    alertPhone: await PhoneAlerts.open(SettingsStore(database), crash),
  );
}

Future<String> _timeZone() async =>
    (await FlutterTimezone.getLocalTimezone()).identifier;
