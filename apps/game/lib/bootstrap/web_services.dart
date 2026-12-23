import 'dart:js_interop';
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:game_night/app/code_scanner.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/bootstrap/live_services.dart';
import 'package:game_night/bootstrap/old_web_app.dart';
import 'package:game_night/bootstrap/phone_connectivity.dart';
import 'package:game_night/bootstrap/phone_sharing.dart';
import 'package:game_night/bootstrap/phone_voice.dart';
import 'package:game_night/bootstrap/web_alerts.dart';
import 'package:game_night/bootstrap/web_fonts.dart';
import 'package:game_night/bootstrap/web_photo_picker.dart';
import 'package:game_night/bootstrap/web_picture_files.dart';
import 'package:game_night/bootstrap/web_session_store.dart';
import 'package:game_night/bootstrap/web_sounds.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_nearby/gn_nearby.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:web/web.dart' as web;

/// Everything a browser brings to the app. It can't find phones nearby or
/// scan codes, so the screens leave those out.
Future<Services> liveServices(CrashReporter crash) async {
  // Every screen gets a place in the browser's history, so its Back button
  // stays in the app and reloading the page stays on the screen.
  GoRouter.optionURLReflectsImperativeAPIs = true;
  final (database, connectivity) = await (
    _openDatabase(crash),
    PhoneConnectivity.create(),
  ).wait;
  final settings = SettingsStore(database);
  await _moveIn(settings, crash);
  final config = BackendConfig.fromEnvironment();
  final services = await servicesOver(
    config,
    database: database,
    sessions: WebSessionStore(config),
    connectivity: connectivity,
    sharing: const PhoneSharing(),
    sounds: WebSounds(),
    photos: WebPhotoPicker(),
    pictures: WebPictureFiles(),
    isInBrowser: true,
    // Its browsers draw much slower than the app does on the same phone, and
    // don't tell how long a picture took. The player can still choose all.
    isSmallPhone: defaultTargetPlatform == TargetPlatform.android,
    alertPhone: await WebAlerts.open(settings, crash),
    voicePhone: const PhoneVoice(),
    timeZone: () async => (await FlutterTimezone.getLocalTimezone()).identifier,
    facts: null,
    nearby: EveryWay(const []),
    proximity: const _NothingClose(),
    scanner: const _NoScanner(),
    keepAwake: _keepAwake,
    paintEdges: _paintEdges,
  );
  await prepareUrdu(language: services.saved['language']);
  return services;
}

/// The app also opens without the choices made in the web app before it.
Future<void> _moveIn(LocalSettings settings, CrashReporter crash) async {
  try {
    await OldWebApp((key) => web.window.localStorage.getItem(key))
        .moveInto(settings);
  } on Object catch (error, stack) {
    await crash.record(error, stack);
  }
}

/// A browser that keeps nothing, such as in a private window, still gets to
/// play. It only forgets when the page closes.
Future<LocalDatabase> _openDatabase(CrashReporter crash) async {
  try {
    return await LocalDatabase.open('game');
  } on Object catch (error, stack) {
    await crash.record(error, stack);
    return LocalDatabase.inMemory();
  }
}

/// An iPhone shows the page above and below the app. `index.html` has the
/// function, because it uses the colour before the app is there.
void _paintEdges(Color color) {
  final rgb = color.toARGB32() & 0xffffff;
  _paintPage('#${rgb.toRadixString(16).padLeft(6, '0')}');
}

@JS('paintPage')
external void _paintPage(String color);

/// Not every browser can, and some refuse when the battery is low.
Future<void> _keepAwake({required bool on}) async {
  try {
    await WakelockPlus.toggle(enable: on);
  } on Object catch (error) {
    debugPrint('Screen stays as it is: $error');
  }
}

final class _NothingClose implements ProximityFinder {
  const _NothingClose();

  @override
  Future<NearbyAccess> access() async => NearbyAccess.missing;
  @override
  Future<NearbyAccess> askAccess() => access();
  @override
  Stream<Result<List<ClosePhone>>> around(CloseCard card) =>
      const Stream.empty();
  @override
  Stream<(ClosePhone, NearbyNote)> get notes => const Stream.empty();
  @override
  Stream<ClosePhone> get bumps => const Stream.empty();
  @override
  Future<bool> tell(ClosePhone phone, NearbyNote note) async => false;
}

final class _NoScanner implements CodeScanner {
  const _NoScanner();

  @override
  Future<Result<String?>> scan({required String cancel}) async =>
      const Err(UnexpectedFailure('No scanner in a browser'));
}
