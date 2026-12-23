import 'package:gn_domain/gn_domain.dart';

/// What the web app that was at this address before has left in the browser, so
/// its players stay signed in and find things as they were.
///
/// [_read] gets a text from the website's storage.
final class OldWebApp {
  const OldWebApp(this._read);

  final String? Function(String key) _read;

  /// Set once its choices are taken over. What is chosen here counts from then.
  static const _done = 'old_web_app';

  /// Where it keeps the session of the backend at [url]. The format is the
  /// same, so both use this one place and either can go on from the other.
  static String sessionKey(String url) =>
      'sb-${Uri.parse(url).host.split('.').first}-auth-token';

  /// Its settings under the names of this app.
  Map<String, String> get settings => {
    'mode': ?_oneOf('mode', const {'light', 'dark'}),
    'language': ?_oneOf('lang', const {'en', 'ur'}),
    'board': ?_get('board'),
    'sound': ?(_get('sound') == '0' ? 'off' : null),
    'sound_pack': ?_oneOf('pack', const {'classic', 'stadium', 'quiet'}),
    'tap_sound': ?_oneOf('tapsound', const {'on'}),
    'emotes': ?_oneOf('emotes', const {'off'}),
    'vibration': ?_oneOf('haptics', const {'off'}),
    // Firebase goes on sending to the same installation.
    if (_get('push') == 'on') 'alerts_phone': ?_get('pushid'),
  };

  /// Takes the [settings] over, once, where nothing is chosen here yet.
  Future<void> moveInto(LocalSettings here) async {
    final chosen = await here.all();
    if (chosen.containsKey(_done)) return;
    for (final MapEntry(:key, :value) in settings.entries) {
      if (!chosen.containsKey(key)) await here.set(key, value);
    }
    await here.set(_done, 'moved');
  }

  String? _get(String name) {
    final value = _read('gn_$name');
    return value == null || value.isEmpty ? null : value;
  }

  String? _oneOf(String name, Set<String> known) {
    final value = _get(name);
    return known.contains(value) ? value : null;
  }
}
