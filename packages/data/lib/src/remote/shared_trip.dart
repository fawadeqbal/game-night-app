import 'dart:async';

import 'package:gn_data/src/remote/json.dart';
import 'package:supabase/supabase.dart';

/// Sends questions that are asked at nearly the same moment to the server in
/// one trip (`read_many`, migration 0084). Opening the app asks about fifteen,
/// and each trip of its own takes as long as the way to the server and back.
final class SharedTrip {
  SharedTrip(this._together, {required this._alone});

  /// How long the first question waits for others. Too short to notice.
  static const wait = Duration(milliseconds: 5);

  /// The functions without parameters that `read_many` knows.
  static const _known = {
    'my_progress',
    'app_config',
    'my_profile',
    'friends_list',
    'players_blocked',
    'weekly_cups_list',
    'inbox_counts',
    'stash_list',
    'activity_list',
    'my_calendar',
    'my_ranked',
    'club_card',
    'watch_setting',
    'store',
    'game_prices',
  };

  static bool carries(String name) => _known.contains(name);

  final Future<Object?> Function(List<String> names) _together;
  final Future<Object?> Function(String name) _alone;

  var _waiting = <String, Completer<Object?>>{};

  /// Whether the server has `read_many`. One that hasn't is not asked again.
  var _possible = true;

  /// The answer to [name], or what the server threw.
  Future<Object?> ask(String name) {
    if (!_possible) return _alone(name);
    if (_waiting.isEmpty) Timer(wait, _leave);
    return (_waiting[name] ??= Completer()).future;
  }

  Future<void> _leave() async {
    final asked = _waiting;
    _waiting = {};
    if (asked.length == 1) return _each(asked);
    final Json answers;
    try {
      answers = asJson(await _together([...asked.keys]));
    } on PostgrestException catch (error) {
      if (error.code == _noSuchFunction) _possible = false;
      // Such as one slow answer that used up the time of all.
      return _each(asked);
    } on Object catch (error, trace) {
      for (final answer in asked.values) {
        answer.completeError(error, trace);
      }
      return;
    }
    _each({
      for (final MapEntry(key: name, value: answer) in asked.entries)
        if (!_take(answer, asJsonOrNull(answers[name]))) name: answer,
    });
  }

  /// Gives [part] of what came back to who asked. False when it wasn't there.
  static bool _take(Completer<Object?> answer, Json? part) {
    switch (part) {
      case {'error': final Map<Object?, Object?> error}:
        answer.completeError(
          PostgrestException(
            message: '${error['message']}',
            code: '${error['code']}',
          ),
        );
      case {'ok': final ok}:
        answer.complete(ok);
      case _:
        return false;
    }
    return true;
  }

  void _each(Map<String, Completer<Object?>> asked) {
    for (final MapEntry(key: name, value: answer) in asked.entries) {
      answer.complete(_alone(name));
    }
  }

  static const _noSuchFunction = 'PGRST202';
}
