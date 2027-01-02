import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui' as ui;
import 'dart:ui_web' as ui_web;

import 'package:flutter/services.dart';
import 'package:gn_design_system/src/looks/picture_codec.dart' as plain;

@JS('createImageBitmap')
external JSPromise<JSObject> _createImageBitmap(_Blob blob);

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSAny> parts);
}

/// Reads the picture [asset] once.
///
/// Where the browser lets Flutter at its own decoder that is quick. Safari
/// doesn't, and there Flutter does the work itself on the one thread that also
/// draws: a game with many pictures stands still for seconds. So Safari is
/// asked in the way it does have, which works beside the drawing.
Future<ui.Image> decodePicture(String asset) async {
  if (globalContext.has('ImageDecoder') ||
      !globalContext.has('createImageBitmap')) {
    return plain.decodePicture(asset);
  }
  final data = await rootBundle.load(asset);
  final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  final JSObject bitmap;
  try {
    bitmap = await _createImageBitmap(_Blob([bytes.toJS].toJS)).toDart;
  } on Object {
    return plain.decodePicture(asset);
  }
  return ui_web.createImageFromImageBitmap(bitmap);
}
