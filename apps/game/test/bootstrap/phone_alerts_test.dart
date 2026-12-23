import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:firebase_messaging_platform_interface/firebase_messaging_platform_interface.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/alert_phone.dart';
import 'package:game_night/bootstrap/phone_alerts.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

void main() {
  late _Firebase firebase;
  late _Settings settings;
  late RecordingCrashReporter crash;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
    // The app keeps the first one it gets.
    FirebaseMessagingPlatform.instance = firebase = _Firebase();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('game_night/alerts'),
          firebase.answerNative,
        );
  });
  setUp(() {
    firebase.reset();
    settings = _Settings();
    crash = RecordingCrashReporter();
  });
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  Future<AlertPhone> open() => PhoneAlerts.open(
    settings,
    crash,
    rests: const [Duration.zero, Duration.zero],
  );

  test('asks, and says where Firebase finds this phone', () async {
    final phone = await open();
    expect(phone.access, AlertAccess.askable);
    expect(await phone.address(), isNull);
    expect(firebase.asked, 0);

    final result = await phone.turnOn();
    final address = (result as Ok<AlertAddress?>).value!;
    expect(firebase.asked, 1);
    expect(phone.access, AlertAccess.allowed);
    expect(address.endpoint, 'https://fcm.googleapis.com/v1/phones/phone-1');
    expect(address.publicKey, isEmpty);
    expect((await (await open()).address())?.endpoint, address.endpoint);
  });

  for (final (answer, access) in [
    (AuthorizationStatus.denied, AlertAccess.askable),
    (AuthorizationStatus.deniedPermanently, AlertAccess.blocked),
  ]) {
    test('registers nothing after a no (${answer.name})', () async {
      firebase.answer = answer;
      final phone = await open();
      expect((await phone.turnOn() as Ok<AlertAddress?>).value, isNull);
      expect(phone.access, access);
      expect(firebase.isRegistered, isFalse);
    });
  }

  test('sees what was changed in the settings of the phone', () async {
    final phone = await open();
    firebase.status = AuthorizationStatus.authorized;
    await phone.look();
    expect(phone.access, AlertAccess.allowed);
  });

  test('turning off without a connection is finished later', () async {
    final phone = await open();
    await phone.turnOn();
    firebase.isOffline = true;
    await phone.turnOff();
    expect(await phone.address(), isNotNull);

    firebase.isOffline = false;
    final later = await open();
    await later.turnOff();
    expect(firebase.isRegistered, isFalse);
    expect(await later.address(), isNull);
    expect(settings.values, isEmpty);
  });

  test('tries again when Google Play services fails at first', () async {
    firebase.failures = 2;
    final result = await (await open()).turnOn();
    expect((result as Ok<AlertAddress?>).value, isNotNull);
    expect(crash.reports, isEmpty);
  });

  test('is an error that is reported when it keeps failing', () async {
    firebase.isOffline = true;
    final phone = await open();
    expect(
      (await phone.turnOn()).failureOrNull?.message,
      'token: SERVICE_NOT_AVAILABLE',
    );
    expect(phone.access, AlertAccess.allowed);
    expect(await phone.address(), isNull);
    expect(crash.reports, hasLength(1));
  });

  test('does not ask again when Google Play services is stuck', () async {
    firebase
      ..isStuck = true
      ..failures = 1;
    final result = await (await open()).turnOn();
    expect(result.failureOrNull?.message, 'token: no answer');
    expect(firebase.isRegistered, isFalse);
  });

  test('leads where the one that started the game says', () async {
    firebase.first = const RemoteMessage(data: {'url': '#/friends'});
    expect(await (await open()).opened.first, '#/friends');
  });

  test('is not there yet on an iPhone', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect((await open()).access, AlertAccess.missing);
  });
}

final class _Settings extends Fake implements LocalSettings {
  final values = <String, String>{};

  @override
  Future<Map<String, String>> all() async => values;

  @override
  Future<void> set(String name, String? value) async =>
      value == null ? values.remove(name) : values[name] = value;
}

final class _Firebase extends FirebaseMessagingPlatform {
  late AuthorizationStatus status;
  late AuthorizationStatus answer;
  late bool isOffline;
  late bool isRegistered;
  late bool isStuck;
  late int asked;

  /// How many times it fails before it works.
  late int failures;
  RemoteMessage? first;

  void reset() {
    status = AuthorizationStatus.notDetermined;
    answer = AuthorizationStatus.authorized;
    isOffline = isRegistered = isStuck = false;
    asked = failures = 0;
    first = null;
  }

  NotificationSettings get _settings => NotificationSettings(
    alert: AppleNotificationSetting.notSupported,
    announcement: AppleNotificationSetting.notSupported,
    authorizationStatus: status,
    badge: AppleNotificationSetting.notSupported,
    carPlay: AppleNotificationSetting.notSupported,
    lockScreen: AppleNotificationSetting.notSupported,
    notificationCenter: AppleNotificationSetting.notSupported,
    showPreviews: AppleShowPreviewSetting.notSupported,
    timeSensitive: AppleNotificationSetting.notSupported,
    criticalAlert: AppleNotificationSetting.notSupported,
    sound: AppleNotificationSetting.notSupported,
    providesAppNotificationSettings: AppleNotificationSetting.notSupported,
  );

  @override
  FirebaseMessagingPlatform delegateFor({required FirebaseApp app}) => this;

  @override
  FirebaseMessagingPlatform setInitialValues({bool? isAutoInitEnabled}) => this;

  @override
  Future<NotificationSettings> getNotificationSettings() async => _settings;

  @override
  Future<NotificationSettings> requestPermission({
    bool alert = true,
    bool announcement = false,
    bool badge = true,
    bool carPlay = false,
    bool criticalAlert = false,
    bool provisional = false,
    bool sound = true,
    bool providesAppNotificationSettings = false,
  }) async {
    asked++;
    status = answer;
    return _settings;
  }

  /// What `Alerts.kt` does.
  Future<String> answerNative(MethodCall call) async {
    expect(call.method, 'register');
    if (isOffline || failures-- > 0) {
      throw PlatformException(
        code: 'token',
        message: isStuck ? 'no answer' : 'SERVICE_NOT_AVAILABLE',
        details: isStuck,
      );
    }
    isRegistered = true;
    return 'phone-1';
  }

  @override
  Future<void> deleteToken({String? senderId}) async {
    if (isOffline) throw Exception('No connection');
    isRegistered = false;
  }

  @override
  Future<RemoteMessage?> getInitialMessage() async => first;
}
