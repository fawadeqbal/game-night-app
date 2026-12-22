import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'stack.dart';

/// How a game ended, as one of the apps shows it.
typedef Ending = ({String headline, Map<String, int> scores});

/// Someone who plays in the real web app, in a browser of their own.
final class WebPlayer {
  WebPlayer._(this._process) {
    _process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(_onLine);
    _process.stderr.transform(utf8.decoder).listen(stderr.write);
    unawaited(_process.exitCode.then((_) => _fail('The web app closed.')));
  }

  final Process _process;
  final _code = Completer<String>();
  final _ending = Completer<Ending>();

  /// What went wrong there, if anything did.
  String? problem;

  /// The room they opened.
  Future<String> get code => _code.future;
  Future<Ending> get ending => _ending.future;

  static Future<WebPlayer> join(String session, String code) =>
      _start(session, ['join', code]);

  static Future<WebPlayer> host(String session) => _start(session, ['host']);

  /// Looks for someone at the Double six table offered first.
  static Future<WebPlayer> quick(String session) => _start(session, ['quick']);

  static Future<WebPlayer> _start(String session, List<String> what) async {
    final env = Platform.environment;
    return WebPlayer._(
      await Process.start(
        'python3',
        [
          '../../tools/web_player/web_player.py',
          '--web',
          env['WEB_DIR']!,
          '--supabase-js',
          env['SUPABASE_JS']!,
          ...what,
        ],
        environment: {
          'SESSION': session,
          'API_URL': LocalStack.url,
          'ANON_KEY': LocalStack.anonKey,
        },
      ),
    );
  }

  void close() => _process.kill();

  void _onLine(String line) {
    switch (jsonDecode(line)) {
      case {'code': final String code}:
        _code.complete(code);
      case {
        'result': {
          'headline': final String head,
          'scores': final Map<String, Object?> scores,
        },
      }:
        _ending.complete((headline: head, scores: scores.cast<String, int>()));
      case final other:
        _fail('$other');
    }
  }

  void _fail(String why) {
    problem ??= why;
    for (final waiting in [_code, _ending]) {
      if (waiting.isCompleted) continue;
      waiting.future.ignore();
      waiting.completeError(StateError(why));
    }
  }
}
