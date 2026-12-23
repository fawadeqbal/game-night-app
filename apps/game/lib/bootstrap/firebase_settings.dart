import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// `send-push` knows what Firebase sends to by this start. The rest is the
/// installation id of a browser, or the token of a phone.
const phonePlace = 'https://fcm.googleapis.com/v1/phones/';

/// Firebase settings from `--dart-define` (see `env/README.md`), so no
/// `google-services.json` or `GoogleService-Info.plist` is committed.
///
/// Null for [platform] is a browser. Returns null when the build has no Firebase settings, or on a platform
/// without an app id; the app then runs without Crashlytics.
FirebaseOptions? firebaseOptionsFromEnvironment(TargetPlatform? platform) {
  const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  const senderId = String.fromEnvironment('FIREBASE_SENDER_ID');
  final appId = switch (platform) {
    null => const String.fromEnvironment('FIREBASE_WEB_APP_ID'),
    TargetPlatform.android => const String.fromEnvironment(
      'FIREBASE_ANDROID_APP_ID',
    ),
    TargetPlatform.iOS => const String.fromEnvironment('FIREBASE_IOS_APP_ID'),
    _ => '',
  };
  if ([apiKey, projectId, senderId, appId].any((v) => v.isEmpty)) return null;
  return FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: senderId,
    projectId: projectId,
  );
}
