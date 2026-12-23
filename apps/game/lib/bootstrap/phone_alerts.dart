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
  PhoneAlerts._(this._settings, this._id);

  /// [NoAlerts] in a build without Firebase settings, and on an iPhone until
  /// Apple's key is there.
  static Future<AlertPhone> open(LocalSettings settings) async {
    final hasFirebase =
        defaultTargetPlatform == TargetPlatform.android &&
        Firebase.apps.isNotEmpty;
    if (!hasFirebase) return const NoAlerts();
    final alerts = PhoneAlerts._(settings, (await settings.all())[_kept]);
    await alerts.look();
    return alerts;
  }

  /// The id Firebase sends to, for as long as it does.
  static const _kept = 'alerts_phone';

  /// `send-push` knows a phone by this start. The rest is its id.
  static const _place = 'https://fcm.googleapis.com/v1/phones/';
  static const _patience = Duration(seconds: 15);

  final LocalSettings _settings;
  String? _id;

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
      final registered = _firebase.onRegistered.first.timeout(_patience);
      // It may fail first, and then nobody waits for the other any more.
      registered.ignore();
      await _firebase.register();
      await _keep(await registered);
      return Ok(await address());
    } on Object catch (error) {
      return Err(UnexpectedFailure('No notifications here: $error'));
    }
  }

  @override
  Future<AlertAddress?> address() async => _id == null
      ? null
      : AlertAddress(endpoint: '$_place$_id', publicKey: '', secret: '');

  /// Without a connection it fails and the id stays, so the next start tries
  /// again.
  @override
  Future<void> turnOff() async {
    try {
      await _firebase.unregister();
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
