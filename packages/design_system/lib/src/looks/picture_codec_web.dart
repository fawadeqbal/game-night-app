import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui' as ui;
import 'dart:ui_web' as ui_web;

import 'package:flutter/services.dart';
import 'package:gn_design_system/src/looks/picture_codec.dart' as plain;

@JS('createImageBitmap')
external JSPromise<JSObject> _createImageBitmap(_Blob blob);

@JS('URL.createObjectURL')
external JSString _addressOf(_Blob blob);

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSAny> parts);
}

@JS('Worker')
extension type _Worker._(JSObject _) implements JSObject {
  external factory _Worker(JSString address);
  external set onmessage(JSFunction? told);
  external set onerror(JSFunction? told);
  external void postMessage(JSAny? said);
}

@JS()
extension type _Said._(JSObject _) implements JSObject {
  external _Answer get data;
}

@JS()
extension type _Answer._(JSObject _) implements JSObject {
  external int get number;
  external JSObject? get bitmap;
}

/// Reads the picture [asset] once.
///
/// Where the browser lets Flutter at its own decoder that is quick. Safari
/// doesn't, and there Flutter does the work itself on the one thread that also
/// draws: a game with many pictures stands still for seconds. So Safari is
/// asked in the way it does have, and away from the page, because on the page
/// it holds up the drawing as well.
Future<ui.Image> decodePicture(String asset) async {
  if (globalContext.has('ImageDecoder') ||
      !globalContext.has('createImageBitmap')) {
    return plain.decodePicture(asset);
  }
  final data = await rootBundle.load(asset);
  final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  final JSObject bitmap;
  try {
    final blob = _Blob([bytes.toJS].toJS);
    bitmap = await _Apart.decode(blob) ?? await _createImageBitmap(blob).toDart;
  } on Object {
    return plain.decodePicture(asset);
  }
  return ui_web.createImageFromImageBitmap(bitmap);
}

/// A thread of the browser that only makes pictures out of files.
abstract final class _Apart {
  static const _work = '''
onmessage = async ({data: {number, blob}}) => {
  let bitmap = null;
  try { bitmap = await createImageBitmap(blob); } catch (_) {}
  postMessage({number, bitmap}, bitmap ? [bitmap] : []);
};
''';

  static final Map<int, Completer<JSObject?>> _asked = {};
  static _Worker? _worker;
  static bool _isOut = false;
  static int _last = 0;

  /// Null when it can't be done there.
  static Future<JSObject?> decode(_Blob blob) {
    final worker = _started();
    if (worker == null) return Future.value();
    final number = ++_last;
    final answer = _asked[number] = Completer();
    worker.postMessage({'number': number, 'blob': blob}.jsify());
    return answer.future;
  }

  static _Worker? _started() {
    if (_isOut || _worker != null) return _worker;
    try {
      return _worker = _Worker(_addressOf(_Blob([_work.toJS].toJS)))
        ..onmessage = ((_Said said) {
          _asked.remove(said.data.number)?.complete(said.data.bitmap);
        }).toJS
        ..onerror = ((JSObject _) => _giveUp()).toJS;
    } on Object {
      _giveUp();
      return null;
    }
  }

  static void _giveUp() {
    _isOut = true;
    _worker = null;
    for (final answer in _asked.values) {
      answer.complete(null);
    }
    _asked.clear();
  }
}
