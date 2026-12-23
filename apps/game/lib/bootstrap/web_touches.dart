import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Safari on an iPhone counts the end of a touch only.
const _touches = ['pointerdown', 'touchend', 'click', 'keydown'];

/// Calls [act] in every touch, the only time when a browser surely lets a page
/// start its sound. Gives back what ends that.
void Function() onEveryTouch(void Function() act) {
  final listener = ((web.Event _) => act()).toJS;
  final early = true.toJS;
  for (final touch in _touches) {
    web.document.addEventListener(touch, listener, early);
  }
  return () {
    for (final touch in _touches) {
      web.document.removeEventListener(touch, listener, early);
    }
  };
}
