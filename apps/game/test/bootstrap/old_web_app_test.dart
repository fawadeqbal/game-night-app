import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/bootstrap/old_web_app.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';

void main() {
  Future<Map<String, String>> moved(
    Map<String, String> old, {
    Map<String, String> here = const {},
  }) async {
    final settings = _Settings({...here});
    await OldWebApp((key) => old[key]).moveInto(settings);
    return settings.saved..remove('old_web_app');
  }

  test('the choices of the old web app go on', () async {
    expect(
      await moved({
        'gn_mode': 'dark',
        'gn_lang': 'ur',
        'gn_board': 'royal',
        'gn_sound': '0',
        'gn_pack': 'stadium',
        'gn_tapsound': 'on',
        'gn_emotes': 'off',
        'gn_haptics': 'off',
        'gn_push': 'on',
        'gn_pushid': 'installation',
      }),
      {
        'mode': 'dark',
        'language': 'ur',
        'board': 'royal',
        'sound': 'off',
        'sound_pack': 'stadium',
        'tap_sound': 'on',
        'emotes': 'off',
        'vibration': 'off',
        'alerts_phone': 'installation',
      },
    );
  });

  test('nothing is set for a new player, or from defaults', () async {
    expect(await moved({}), isEmpty);
    expect(
      await moved({
        'gn_mode': 'system',
        'gn_sound': '1',
        'gn_haptics': 'on',
        'gn_push': 'off',
        'gn_pushid': '',
      }),
      isEmpty,
    );
  });

  test('a choice made here stays, and it moves only once', () async {
    expect(await moved({'gn_mode': 'dark'}, here: {'mode': 'light'}), {
      'mode': 'light',
    });
    final settings = _Settings({});
    final old = OldWebApp((key) => key == 'gn_mode' ? 'dark' : null);
    await old.moveInto(settings);
    await settings.set('mode', null);
    await old.moveInto(settings);
    expect(settings.saved, isNot(contains('mode')));
  });

  test('a player of the old web app is signed in', () async {
    expect(
      OldWebApp.sessionKey('https://abcdef.supabase.co'),
      'sb-abcdef-auth-token',
    );
    // As supabase-js writes it.
    final session = jsonEncode({
      'access_token':
          'e30.${base64Url.encode(utf8.encode('{"exp":4102444800}'))}.x',
      'token_type': 'bearer',
      'expires_in': 3600,
      'expires_at': 4102444800,
      'refresh_token': 'refresh',
      'user': {
        'id': 'player',
        'aud': 'authenticated',
        'email': 'ali@example.com',
        'app_metadata': {'provider': 'email'},
        'user_metadata': {'name': 'Ali'},
        'created_at': '2026-12-15T10:00:00Z',
        'is_anonymous': false,
      },
    });
    final auth = SupabaseAuthRepository(
      Backend.connect(
        const BackendConfig(url: 'http://localhost:1', anonKey: 'key'),
      ),
      MemorySessionStore(session),
    );
    addTearDown(auth.dispose);
    final account = await auth.restore();
    expect(account?.id, 'player');
    expect(account?.chosenName, 'Ali');
  });
}

final class _Settings extends Fake implements LocalSettings {
  _Settings(this.saved);

  final Map<String, String> saved;

  @override
  Future<Map<String, String>> all() async => {...saved};

  @override
  Future<void> set(String name, String? value) async =>
      value == null ? saved.remove(name) : saved[name] = value;
}
