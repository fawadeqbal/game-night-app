import 'package:gn_data/gn_data.dart';
import 'package:web/web.dart' as web;

/// Keeps the sign-in where the web app keeps its own: in this website's
/// storage, which other websites can't read.
final class WebSessionStore implements SessionStore {
  const WebSessionStore();

  static const _key = 'game_night.session';

  @override
  Future<String?> read() async => web.window.localStorage.getItem(_key);

  @override
  Future<void> write(String session) async =>
      web.window.localStorage.setItem(_key, session);

  @override
  Future<void> clear() async => web.window.localStorage.removeItem(_key);
}
