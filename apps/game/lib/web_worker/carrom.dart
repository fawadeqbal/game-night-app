import 'dart:convert';
import 'dart:js_interop';

import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:web/web.dart' as web;

/// The computer that plays Carrom, on a browser thread of its own.
/// `tool/web_build.py` turns this into `carrom_worker.js`.
void main() {
  final scope = globalContext as web.DedicatedWorkerGlobalScope;
  scope.onmessage = ((web.MessageEvent event) {
    final question = jsonDecode((event.data! as JSString).toDart);
    final shot = CarromQuestion.answer(question as Map<String, Object?>);
    scope.postMessage(jsonEncode(shot).toJS);
  }).toJS;
}
