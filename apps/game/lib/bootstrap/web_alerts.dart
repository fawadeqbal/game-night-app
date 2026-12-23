import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/foundation.dart';
import 'package:game_night/app/alert_phone.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:web/web.dart' as web;

/// Notifications through the browser's push service. `web/sw.js` shows them.
final class WebAlerts implements AlertPhone {
  /// The public half of the key the server signs them with.
  static const _serverKey = String.fromEnvironment('VAPID_PUBLIC_KEY');

  /// The service worker starts right after the page has loaded.
  static const _patience = Duration(seconds: 10);

  @override
  AlertAccess get access {
    if (_serverKey.isEmpty) return AlertAccess.missing;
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
      final key = base64Url.decode(base64Url.normalize(_serverKey));
      final place =
          await worker.pushManager.getSubscription().toDart ??
          await worker.pushManager
              .subscribe(
                web.PushSubscriptionOptionsInit(
                  userVisibleOnly: true,
                  applicationServerKey: key.toJS,
                ),
              )
              .toDart;
      return Ok(_addressOf(place));
    } on Object catch (error) {
      return Err(UnexpectedFailure('No notifications here: $error'));
    }
  }

  @override
  Future<AlertAddress?> address() async {
    final place = await _current();
    return place == null ? null : _addressOf(place);
  }

  @override
  Future<void> turnOff() async {
    try {
      await (await _current())?.unsubscribe().toDart;
    } on Object catch (error) {
      debugPrint('Notifications not stopped: $error');
    }
  }

  /// Not `ready`, which waits for ever where there is no service worker.
  Future<web.PushSubscription?> _current() async {
    if (access == AlertAccess.missing || access == AlertAccess.needsInstall) {
      return null;
    }
    try {
      final worker = await web.window.navigator.serviceWorker
          .getRegistration()
          .toDart;
      return await worker?.pushManager.getSubscription().toDart;
    } on Object catch (error) {
      debugPrint('Notifications not found: $error');
      return null;
    }
  }

  static AlertAddress _addressOf(web.PushSubscription place) {
    String key(String name) => base64Url
        .encode(place.getKey(name)!.toDart.asUint8List())
        .replaceAll('=', '');
    return AlertAddress(
      endpoint: place.endpoint,
      publicKey: key('p256dh'),
      secret: key('auth'),
    );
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
