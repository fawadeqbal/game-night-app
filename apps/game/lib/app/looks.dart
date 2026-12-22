import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:material_ui/material_ui.dart';

/// Light, dark, or as the phone is set.
final modeProvider = NotifierProvider<ModeNotifier, ThemeMode>(
  ModeNotifier.new,
);

final class ModeNotifier extends Notifier<ThemeMode> {
  static const _setting = 'mode';

  @override
  ThemeMode build() {
    final saved = ref.watch(settingsProvider.select((all) => all[_setting]));
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  void choose(ThemeMode mode) => ref
      .read(settingsProvider.notifier)
      .set(_setting, mode == ThemeMode.system ? null : mode.name);
}

/// Whether the app makes sounds.
final soundProvider = NotifierProvider<SoundNotifier, bool>(SoundNotifier.new);

final class SoundNotifier extends Notifier<bool> {
  static const _setting = 'sound';
  static const _off = 'off';

  @override
  bool build() =>
      ref.watch(settingsProvider.select((all) => all[_setting])) != _off;

  void choose({required bool isOn}) =>
      ref.read(settingsProvider.notifier).set(_setting, isOn ? null : _off);
}
