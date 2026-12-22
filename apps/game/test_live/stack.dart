import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:game_night/app/services.dart';
import 'package:game_night/bootstrap/live_services.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart' show DeviceFacts, DevicePlatform;
import 'package:gn_nearby/testing.dart';
import 'package:http/http.dart' as http;

import '../test/support/fake_profile.dart';
import '../test/support/fake_rooms.dart';
import '../test/support/fake_sounds.dart';
import '../test/support/fake_voice.dart';

/// The local Supabase from `tool/local_supabase.sh`.
abstract final class LocalStack {
  static final String url = Platform.environment['API_URL']!;
  static final String anonKey = Platform.environment['ANON_KEY']!;
  static final String _serviceKey = Platform.environment['SERVICE_ROLE_KEY']!;

  static Future<Map<String, Object?>> _post(
    String path,
    String key,
    Map<String, Object?> body,
  ) async {
    final answer = await http.post(
      Uri.parse('$url$path'),
      headers: {
        'apikey': key,
        'authorization': 'Bearer $key',
        'content-type': 'application/json',
      },
      body: jsonEncode(body),
    );
    if (answer.statusCode >= 300) {
      throw StateError('$path: ${answer.statusCode} ${answer.body}');
    }
    return (jsonDecode(answer.body) as Map).cast();
  }

  /// Makes a player and signs them in. The answer is their session, as both
  /// apps keep it.
  static Future<String> join(String name) async {
    final random = Random();
    String letters(int length) => String.fromCharCodes([
      for (var i = 0; i < length; i++) 97 + random.nextInt(26),
    ]);
    final (email, password) = ('${letters(16)}@example.com', letters(20));
    await _post('/auth/v1/admin/users', _serviceKey, {
      'email': email,
      'password': password,
      'email_confirm': true,
      'user_metadata': {'name': name},
    });
    final session = await _post('/auth/v1/token?grant_type=password', anonKey, {
      'email': email,
      'password': password,
    });
    final lasts = (session['expires_in']! as num).toInt();
    session['expires_at'] ??=
        const SystemClock().now().millisecondsSinceEpoch ~/ 1000 + lasts;
    return jsonEncode(session);
  }

  /// The daily top-up for the player of [session], who has no coins yet.
  static Future<void> topUp(String session) => _post(
    '/rest/v1/rpc/claim_topup',
    (jsonDecode(session) as Map)['access_token'] as String,
    const {},
  );

  /// All the app has on a phone, but what only a phone can give.
  static Future<Services> phoneOf(String session) => servicesOver(
    BackendConfig(url: url, anonKey: anonKey),
    // Another phone, another database.
    database: LocalDatabase.inMemory(),
    sessions: MemorySessionStore(session),
    connectivity: const _AlwaysOnline(),
    sharing: FakeSharing(),
    photos: FakePhotos(),
    pictures: FakePictures(),
    sounds: FakeSounds(),
    voicePhone: FakeVoicePhone(),
    timeZone: () async => 'Asia/Karachi',
    facts: () async => const DeviceFacts(platform: DevicePlatform.android),
    nearby: PretendAir(),
    proximity: PretendBump(),
    scanner: FakeScanner(),
    keepAwake: ({required on}) async {},
  );
}

final class _AlwaysOnline implements Connectivity {
  const _AlwaysOnline();

  @override
  bool get isOnline => true;

  @override
  Stream<bool> watch() => const Stream.empty();
}
