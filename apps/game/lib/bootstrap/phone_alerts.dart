import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:game_night/app/alert_phone.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// Notifications on an Android phone, through Firebase Cloud Messaging.
/// Android shows them itself while the game is closed.
final class PhoneAlerts implements AlertPhone {
  PhoneAlerts._(this._settings, this._crash, this._rests, this._token);

  /// [NoAlerts] in a build without Firebase settings, and on an iPhone until
  /// Apple's key is there.
  static Future<AlertPhone> open(
    LocalSettings settings,
    CrashReporter crash, {
    List<Duration> rests = const [Duration(seconds: 1), Duration(seconds: 3)],
  }) async {
    final hasFirebase =
        defaultTargetPlatform == TargetPlatform.android &&
        Firebase.apps.isNotEmpty;
    if (!hasFirebase) return const NoAlerts();
    final token = (await settings.all())[_kept];
    final alerts = PhoneAlerts._(settings, crash, rests, token);
    await alerts.look();
    return alerts;
  }

  /// The token Firebase sends to, for as long as it does.
  static const _kept = 'alerts_phone';

  /// `send-push` knows a phone by this start. The rest is its
  /// token.
  static const _place = 'https://fcm.googleapis.com/v1/phones/';
  static const _patience = Duration(seconds: 15);

  final LocalSettings _settings;
  final CrashReporter _crash;

  /// How long to wait before each new try.
  final List<Duration> _rests;
  String? _token;

  FirebaseMessaging get _firebase => FirebaseMessaging.instance;

  @override
  AlertAccess access = AlertAccess.missing;

  @override
  Future<void> look() async {
    try {
      _allow(await _firebase.getNotificationSettings());
    } on Object catch (error) {
      debugPrint('Notifications not known: $error');
    }
  }

  void _allow(NotificationSettings settings) =>
      access = switch (settings.authorizationStatus) {
        AuthorizationStatus.authorized ||
        AuthorizationStatus.provisional => AlertAccess.allowed,
        AuthorizationStatus.deniedPermanently => AlertAccess.blocked,
        AuthorizationStatus.denied ||
        AuthorizationStatus.notDetermined => AlertAccess.askable,
      };

  @override
  Future<Result<AlertAddress?>> turnOn() async {
    try {
      if (access != AlertAccess.allowed) {
        _allow(await _firebase.requestPermission());
      }
      if (access != AlertAccess.allowed) return const Ok(null);
      await _keep(await _askForToken());
      return Ok(await address());
    } on Object catch (error, stack) {
      unawaited(_crash.record(error, stack));
      return Err(UnexpectedFailure('No notifications here: $error'));
    }
  }

  /// Google Play services fails now and then, and does it a moment later.
  Future<String> _askForToken() async {
    for (final rest in _rests) {
      try {
        return await _newToken();
      } on Object catch (error) {
        debugPrint('No notifications yet: $error');
        await Future<void>.delayed(rest);
      }
    }
    return _newToken();
  }

  /// Not `register()`, which is meant to replace it: some Android phones never
  /// finish that, or get nothing sent to the id it gives
  /// (firebase-android-sdk issue 8874).
  Future<String> _newToken() async {
    // ignore: deprecated_member_use
    final token = await _firebase.getToken().timeout(_patience);
    return token ?? (throw StateError('Firebase gave no token'));
  }

  @override
  Future<AlertAddress?> address() async => _token == null
      ? null
      : AlertAddress(endpoint: '$_place$_token', publicKey: '', secret: '');

  /// Without a connection it fails and the id stays, so the next start tries
  /// again.
  @override
  Future<void> turnOff() async {
    try {
      // ignore: deprecated_member_use
      await _firebase.deleteToken();
      await _keep(null);
    } on Object catch (error) {
      debugPrint('Notifications not stopped: $error');
    }
  }

  Future<void> _keep(String? token) {
    _token = token;
    return _settings.set(_kept, token);
  }

  @override
  Stream<String> get opened async* {
    // The one that started the game.
    if (_linkOf(await _firebase.getInitialMessage()) case final link?) {
      yield link;
    }
    yield* FirebaseMessaging.onMessageOpenedApp
        .map(_linkOf)
        .where((link) => link != null)
        .cast();
  }

  static String? _linkOf(RemoteMessage? message) =>
      message?.data['url'] as String?;
}
