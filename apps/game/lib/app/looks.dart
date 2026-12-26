import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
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

/// The board the app wears. The one from the locker, which also paints the app
/// before the player's things are known.
final boardProvider = NotifierProvider<BoardNotifier, Board>(BoardNotifier.new);

final class BoardNotifier extends Notifier<Board> {
  static const _setting = 'board';

  @override
  Board build() {
    final worn = ref.watch(
      progressProvider.select(
        (copy) => copy.value?.value.equipped[LookKind.theme.name],
      ),
    );
    if (worn != null && worn != ref.read(settingsProvider)[_setting]) {
      // Not while building.
      unawaited(
        Future(() {
          if (ref.mounted) {
            ref.read(settingsProvider.notifier).set(_setting, worn);
          }
        }),
      );
    }
    final id = worn ?? ref.watch(settingsProvider.select((s) => s[_setting]));
    return Board.values.asNameMap()[id] ?? Board.standard;
  }
}

/// The colour of the logo. The game's red until the player picks another.
final logoColorProvider = NotifierProvider<LogoColorNotifier, LogoColor>(
  LogoColorNotifier.new,
);

final class LogoColorNotifier extends Notifier<LogoColor> {
  static const _setting = 'logo_color';

  @override
  LogoColor build() {
    final saved = ref.watch(settingsProvider.select((all) => all[_setting]));
    return LogoColor.values.asNameMap()[saved] ?? LogoColor.standard;
  }

  void choose(LogoColor color) => ref
      .read(settingsProvider.notifier)
      .set(_setting, color == LogoColor.standard ? null : color.name);
}

/// The languages the app speaks. Null follows the phone.
final languageProvider = NotifierProvider<LanguageNotifier, Locale?>(
  LanguageNotifier.new,
);

final class LanguageNotifier extends Notifier<Locale?> {
  static const _setting = 'language';

  @override
  Locale? build() {
    final saved = ref.watch(settingsProvider.select((all) => all[_setting]));
    return saved == null ? null : Locale(saved);
  }

  void choose(Locale language) =>
      ref.read(settingsProvider.notifier).set(_setting, language.languageCode);
}
