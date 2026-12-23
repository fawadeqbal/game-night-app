import 'package:game_night/bootstrap/old_web_app.dart';
import 'package:gn_data/gn_data.dart';
import 'package:web/web.dart' as web;

/// Keeps the sign-in in this website's storage, which other websites can't
/// read. It is the very place of the web app that was here before, so its
/// players are signed in.
final class WebSessionStore implements SessionStore {
  WebSessionStore(BackendConfig config)
    : _key = OldWebApp.sessionKey(config.url);

  final String _key;

  /// The place of the versions before 1.7.6, which only testers had.
  static const _early = 'game_night.session';

  @override
  Future<String?> read() async =>
      web.window.localStorage.getItem(_key) ??
      web.window.localStorage.getItem(_early);

  @override
  Future<void> write(String session) async {
    web.window.localStorage.setItem(_key, session);
    web.window.localStorage.removeItem(_early);
  }

  @override
  Future<void> clear() async {
    web.window.localStorage.removeItem(_key);
    web.window.localStorage.removeItem(_early);
  }
}
