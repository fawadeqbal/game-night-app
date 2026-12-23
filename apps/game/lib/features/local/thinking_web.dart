import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:game_night/features/local/thinking.dart' as here;
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:web/web.dart' as web;

export 'package:game_night/features/local/thinking.dart' hide thinkApart;

/// [here.think], and for Carrom away from the screen. A browser has no other
/// thread for Dart, so `web_worker/carrom.dart` runs beside the app. The other
/// games are worked out before anyone could notice.
Future<Object?> thinkApart(here.Thought thought) async {
  if ((thought.engine, thought.state) case (
    final CarromEngine engine,
    final CarromState state,
  )) {
    final question = CarromQuestion.ask(
      state,
      seed: thought.seed,
      level: thought.level,
    );
    try {
      final shot = await _ask(question).timeout(const Duration(seconds: 8));
      return engine.strokeOf(state, CarromShot.fromMap(shot));
    } on Object {
      // Without the worker the screen has to wait.
      _worker = null;
    }
  }
  return here.think(thought);
}

web.Worker? _worker;

Future<Map<String, Object?>> _ask(Map<String, Object?> question) {
  final worker = _worker ??= web.Worker(
    ui_web.assetManager.getAssetUrl('carrom_worker.js').toJS,
  );
  final answer = Completer<Map<String, Object?>>();
  worker
    ..onmessage = ((web.MessageEvent event) {
      final text = (event.data! as JSString).toDart;
      if (!answer.isCompleted) {
        answer.complete(jsonDecode(text) as Map<String, Object?>);
      }
    }).toJS
    ..onerror = ((web.Event _) {
      if (!answer.isCompleted) answer.completeError(StateError('No worker'));
    }).toJS
    ..postMessage(jsonEncode(question).toJS);
  return answer.future;
}
