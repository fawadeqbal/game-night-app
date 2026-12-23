import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:game_night/app/alert_phone.dart';
import 'package:game_night/bootstrap/firebase_settings.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:web/web.dart' as web;

/// Notifications in a browser, through Firebase Cloud Messaging. `web/sw.js`
/// shows them.
final class WebAlerts implements AlertPhone {
  WebAlerts._(this._settings, this._crash, this._id);

  static Future<AlertPhone> open(
    LocalSettings settings,
    CrashReporter crash,
  ) async {
    final id = (await settings.all())[_kept];
    return WebAlerts._(settings, crash, id);
  }

  /// The installation id Firebase sends to, for as long as it does.
  static const _kept = 'alerts_phone';

  /// The public half of the key pair in Firebase's Web Push certificates.
  static const _firebaseKey = String.fromEnvironment('FIREBASE_WEB_PUSH_KEY');
  static final _options = firebaseOptionsFromEnvironment(null);

  /// The service worker starts right after the page has loaded.
  static const _patience = Duration(seconds: 10);

  final LocalSettings _settings;
  final CrashReporter _crash;
  String? _id;

  @override
  AlertAccess get access {
    if (_firebaseKey.isEmpty || _options == null) return AlertAccess.missing;
    if (_isApple && !_isInstalled) return AlertAccess.needsInstall;
    final canShow =
        web.window.navigator.has('serviceWorker') &&
        web.window.has('PushManager') &&
        web.window.has('Notification');
    if (!canShow) return AlertAccess.missing;
    return switch (web.Notification.permission) {
      'granted' => AlertAccess.allowed,
      'denied' => AlertAccess.blocked,
      _ => AlertAccess.askable,
    };
  }

  /// [access] always asks the browser itself.
  @override
  Future<void> look() async {}

  /// An iPad says it is a Mac, but no Mac has a touch screen.
  static bool get _isApple {
    final navigator = web.window.navigator;
    return RegExp('iPhone|iPad|iPod').hasMatch(navigator.userAgent) ||
        navigator.platform == 'MacIntel' && navigator.maxTouchPoints > 1;
  }

  static bool get _isInstalled =>
      web.window.matchMedia('(display-mode: standalone)').matches;

  @override
  Future<Result<AlertAddress?>> turnOn() async {
    if (access != AlertAccess.allowed && access != AlertAccess.askable) {
      return const Ok(null);
    }
    try {
      // First, while the browser still counts the tap.
      final answer = await web.Notification.requestPermission().toDart;
      if (answer.toDart != 'granted') return const Ok(null);
      final worker = await web.window.navigator.serviceWorker.ready.toDart
          .timeout(_patience);
      final firebase = await _firebase();
      final place = await worker.pushManager.getSubscription().toDart;
      if (_id == null) {
        // One from before Firebase has another key, and Firebase would take it
        // for its own. The server forgets its address once it is gone.
        await place?.unsubscribe().toDart;
      }
      if (_id == null || place == null) {
        // Else Firebase thinks for days that it still has its own.
        await _forget(firebase);
      }
      final registered = firebase.onRegistered.first.timeout(_patience);
      // It may fail first, and then nobody waits for the other any more.
      registered.ignore();
      await firebase.register(
        vapidKey: _firebaseKey,
        serviceWorkerScriptPath: 'sw.js',
      );
      await _keep(await registered);
      return Ok(await address());
    } on Object catch (error, stack) {
      unawaited(_crash.record(error, stack));
      return Err(UnexpectedFailure('$error'));
    }
  }

  /// Firebase refuses it when there is nothing to forget.
  Future<void> _forget(FirebaseMessaging firebase) async {
    try {
      await firebase.unregister();
    } on Object catch (error) {
      debugPrint('Nothing to forget: $error');
    }
  }

  /// Loaded only for those who want notifications.
  Future<FirebaseMessaging> _firebase() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: _options);
    }
    return FirebaseMessaging.instance;
  }

  @override
  Future<AlertAddress?> address() async => _id == null
      ? null
      : AlertAddress(endpoint: '$phonePlace$_id', publicKey: '', secret: '');

  /// Without a connection Firebase is told at the next start, but nothing comes
  /// in any more.
  @override
  Future<void> turnOff() async {
    try {
      final worker = await web.window.navigator.serviceWorker
          .getRegistration()
          .toDart;
      final place = await worker?.pushManager.getSubscription().toDart;
      await place?.unsubscribe().toDart;
      await (await _firebase()).unregister();
      await _keep(null);
    } on Object catch (error) {
      debugPrint('Notifications not stopped: $error');
    }
  }

  Future<void> _keep(String? id) {
    _id = id;
    return _settings.set(_kept, id);
  }

  @override
  Stream<String> get opened {
    if (!web.window.navigator.has('serviceWorker')) return const Stream.empty();
    return const web.EventStreamProvider<web.MessageEvent>('message')
        .forTarget(web.window.navigator.serviceWorker)
        .map((event) {
          final said = event.data;
          if (!said.isA<JSObject>()) return null;
          final go = (said! as JSObject)['go'];
          return go.isA<JSString>() ? (go! as JSString).toDart : null;
        })
        .where((go) => go != null)
        .cast<String>();
  }
}
