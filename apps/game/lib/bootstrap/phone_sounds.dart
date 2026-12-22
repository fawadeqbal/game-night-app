import 'dart:async';

import 'package:flutter/services.dart';
import 'package:game_night/app/cues.dart';

/// Short sounds through the phone's own player: `Sounds.kt` and
/// `Sounds.swift`. They mix with music from other apps and with voice.
final class PhoneSounds implements SoundPlayer {
  PhoneSounds();

  static const _channel = MethodChannel('game_night/sounds');
  final _loaded = <String>{};

  @override
  Future<void> load(Iterable<String> files) async {
    final missing = files.toSet().difference(_loaded);
    if (missing.isEmpty) return;
    _loaded.addAll(missing);
    await _tell('load', [...missing]);
  }

  @override
  void play(String file, {double volume = 1}) {
    unawaited(load([file]));
    unawaited(_tell('play', {'file': file, 'volume': volume}));
  }

  /// A phone that can't play them is only quiet.
  static Future<void> _tell(String method, Object what) async {
    try {
      await _channel.invokeMethod<void>(method, what);
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }
}
