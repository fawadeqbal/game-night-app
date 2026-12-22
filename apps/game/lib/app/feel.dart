import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';

/// A choice between on and off, kept on this phone.
final class SwitchNotifier extends Notifier<bool> {
  SwitchNotifier(this._setting, {bool isOnFirst = true}) : _default = isOnFirst;

  final String _setting;
  final bool _default;

  @override
  bool build() =>
      switch (ref.watch(settingsProvider.select((all) => all[_setting]))) {
        'on' => true,
        'off' => false,
        _ => _default,
      };

  void choose({required bool isOn}) => ref
      .read(settingsProvider.notifier)
      .set(_setting, isOn == _default ? null : (isOn ? 'on' : 'off'));
}

/// Whether the app makes sounds.
final soundProvider = NotifierProvider<SwitchNotifier, bool>(
  () => SwitchNotifier('sound'),
);

/// A small sound for every tap.
final tapSoundProvider = NotifierProvider<SwitchNotifier, bool>(
  () => SwitchNotifier('tap_sound', isOnFirst: false),
);

/// Whether the emoji and stickers of others show up during a game.
final emotesProvider = NotifierProvider<SwitchNotifier, bool>(
  () => SwitchNotifier('emotes'),
);

/// Whether the phone may buzz.
final vibrationProvider = NotifierProvider<SwitchNotifier, bool>(
  () => SwitchNotifier('vibration'),
);

/// The sounds of the games, when nothing from the locker replaces them.
enum SoundPack { classic, stadium, quiet }

final soundPackProvider = NotifierProvider<SoundPackNotifier, SoundPack>(
  SoundPackNotifier.new,
);

final class SoundPackNotifier extends Notifier<SoundPack> {
  static const _setting = 'sound_pack';

  @override
  SoundPack build() {
    final saved = ref.watch(settingsProvider.select((all) => all[_setting]));
    return SoundPack.values.asNameMap()[saved] ?? SoundPack.classic;
  }

  void choose(SoundPack pack) =>
      ref.read(settingsProvider.notifier).set(_setting, pack.name);
}

/// How strong a buzz is.
enum BuzzKind { light, medium, heavy }

/// Buzzes the phone, unless the player switched it off. The only way to.
final buzzProvider = Provider<void Function(BuzzKind kind)>((ref) {
  final isOn = ref.watch(vibrationProvider);
  return (kind) {
    if (!isOn) return;
    unawaited(switch (kind) {
      BuzzKind.light => HapticFeedback.lightImpact(),
      BuzzKind.medium => HapticFeedback.mediumImpact(),
      BuzzKind.heavy => HapticFeedback.heavyImpact(),
    });
  };
});
