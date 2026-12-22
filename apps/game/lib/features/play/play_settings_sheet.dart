import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/features/rules/how_to_play.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// What a player may want to change in the middle of a game, and the way out.
Future<void> showPlaySettingsSheet(
  BuildContext context, {
  required GameRules rules,
  required VoidCallback onLeave,
  bool hasTalk = true,
}) => showGameSheet(
  context,
  builder: (_) => _PlaySettings(rules, onLeave, hasTalk: hasTalk),
);

class _PlaySettings extends ConsumerWidget {
  const _PlaySettings(this.rules, this.onLeave, {required this.hasTalk});

  final GameRules rules;
  final VoidCallback onLeave;

  /// There are others to send emotes to.
  final bool hasTalk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    Widget onOff(
      GameIconData icon,
      String label,
      NotifierProvider<SwitchNotifier, bool> setting, {
      void Function({required bool isOn})? choose,
    }) => SettingRow(
      icon: icon,
      label: label,
      child: ChoiceChips(
        value: ref.watch(setting),
        options: {true: words.on, false: words.off},
        onChanged: (isOn) {
          (choose ?? ref.read(setting.notifier).choose)(isOn: isOn);
        },
      ),
    );
    return GameSheet(
      title: words.settings,
      onClose: navigator.pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          onOff(
            GameIcons.spk,
            words.sound,
            soundProvider,
            choose: ({required isOn}) => chooseSound(ref, isOn: isOn),
          ),
          SettingRow(
            icon: GameIcons.NOTE,
            label: words.soundPack,
            child: ChoiceChips(
              value: ref.watch(soundPackProvider),
              options: {
                SoundPack.classic: words.packClassic,
                SoundPack.stadium: words.packStadium,
                SoundPack.quiet: words.packQuiet,
              },
              onChanged: (pack) => chooseSoundPack(ref, pack),
            ),
          ),
          onOff(
            GameIcons.VIB,
            words.vibration,
            vibrationProvider,
            choose: ({required isOn}) => chooseVibration(ref, isOn: isOn),
          ),
          if (hasTalk) onOff(GameIcons.EMO_ICON, words.emotes, emotesProvider),
          GameButton(
            label: words.titleRules,
            icon: const GameIcon(GameIcons.help),
            onPressed: () => unawaited(showHowToSheet(context, rules)),
          ),
          GameButton(
            label: words.keepPlaying,
            kind: GameButtonKind.gold,
            onPressed: navigator.pop,
          ),
          GameButton(
            label: words.leaveGame,
            kind: GameButtonKind.danger,
            onPressed: () {
              navigator.pop();
              onLeave();
            },
          ),
        ],
      ),
    );
  }
}
