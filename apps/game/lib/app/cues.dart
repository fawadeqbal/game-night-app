import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The app's sounds, in `assets/sounds`. `tools/sounds` makes them.
enum GameSound {
  tap,
  roll,

  /// The finger against the striker in Carrom.
  shot,

  /// One piece against another.
  clack,
  pocket,

  /// The string of a bow, and the arrow through the air.
  bow,

  /// An arrow into straw.
  arrow,
  tick,
  points,
  great,
  loss,
  win,
  turn,
  join,
}

/// Plays the sound files that come with the app.
abstract interface class SoundPlayer {
  /// Gets [files] ready, so they start at once.
  Future<void> load(Iterable<String> files);

  /// [volume] is from 0 to 1.
  void play(String file, {double volume = 1});
}

/// A set of sounds: from Settings, or from the locker.
abstract final class SoundPacks {
  /// Each pack's own. For the rest it sounds like the first.
  static const _own = {
    'stadium': {GameSound.great, GameSound.win, GameSound.loss},
    'arcade': _tunes,
    'chimes': _tunes,
  };
  static const _tunes = {
    GameSound.roll,
    GameSound.tick,
    GameSound.points,
    GameSound.great,
    GameSound.loss,
    GameSound.win,
    GameSound.turn,
    GameSound.join,
  };

  /// What the quiet pack says with two soft notes.
  static const _loud = {
    GameSound.great,
    GameSound.loss,
    GameSound.win,
    GameSound.join,
  };

  static String file(String pack, GameSound sound) {
    final said = pack == 'quiet' && _loud.contains(sound)
        ? GameSound.points
        : sound;
    final from = (_own[pack]?.contains(said) ?? false) ? pack : 'classic';
    return 'assets/sounds/$from/${said.name}.wav';
  }

  static Set<String> filesOf(String pack) => {
    for (final sound in GameSound.values) file(pack, sound),
  };
}

/// The pack in use. One from the locker takes the place of the one chosen in
/// Settings.
final soundsInUseProvider = Provider<String>((ref) {
  final equipped = ref.watch(
    progressProvider.select(
      (copy) => copy.value?.value.equipped[LookKind.sound.name],
    ),
  );
  return equipped == null || equipped == SoundPack.classic.name
      ? ref.watch(soundPackProvider).name
      : equipped;
});

/// What happens, as a sound and a buzz. Each moment feels the same wherever it
/// comes up.
enum Cue {
  /// Something small was chosen, such as a die to keep.
  touch(GameSound.tap, BuzzKind.light),

  /// A move or a message is on its way.
  send(null, BuzzKind.light),
  roll(GameSound.roll, BuzzKind.light),
  otherRoll(GameSound.roll, null),
  shot(GameSound.shot, BuzzKind.light),
  otherShot(GameSound.shot, null),
  knock(GameSound.clack, null),
  pocket(GameSound.pocket, BuzzKind.medium),

  /// The bow is at full draw.
  fullDraw(GameSound.tick, BuzzKind.light),

  /// The string goes, and the arrow with it.
  bow(GameSound.bow, BuzzKind.medium),

  /// An arrow goes into the target.
  arrowIn(GameSound.arrow, BuzzKind.medium),

  /// A piece is put down.
  place(GameSound.clack, null),
  points(GameSound.points, BuzzKind.light),
  otherPoints(GameSound.points, null),
  great(GameSound.great, BuzzKind.medium),
  loss(GameSound.loss, BuzzKind.heavy),
  win(GameSound.win, BuzzKind.heavy),

  /// The game is over and someone else won.
  over(GameSound.points, BuzzKind.medium),
  turn(GameSound.turn, BuzzKind.medium),

  /// Somebody waits for an answer.
  asked(GameSound.join, BuzzKind.medium),
  news(GameSound.join, null),

  /// The last seconds.
  hurry(GameSound.tick, BuzzKind.light),
  tick(GameSound.tick, null),
  refused(null, BuzzKind.medium);

  const Cue(this.sound, this.buzz);

  final GameSound? sound;
  final BuzzKind? buzz;
}

typedef GiveCue = void Function(Cue cue, {double volume});

/// Lets the player hear and feel a [Cue], as far as they want to. Silent while
/// the app is out of sight.
final cueProvider = Provider<GiveCue>((ref) {
  final play = ref.watch(playSoundProvider);
  final buzz = ref.watch(buzzProvider);
  return (cue, {volume = 1}) {
    if (cue.sound case final sound?) play(sound, volume: volume);
    if (cue.buzz case final kind?) buzz(kind);
  };
});

/// A sound by itself. With a [pack], to try that one.
final playSoundProvider =
    Provider<void Function(GameSound sound, {String? pack, double volume})>((
      ref,
    ) {
      final player = ref.watch(servicesProvider).sounds;
      final isOn = ref.watch(soundProvider);
      final inUse = ref.watch(soundsInUseProvider);
      if (isOn) unawaited(player.load(SoundPacks.filesOf(inUse)));
      return (sound, {pack, volume = 1}) {
        if (!isOn || !ref.read(isVisibleProvider)) return;
        player.play(SoundPacks.file(pack ?? inUse, sound), volume: volume);
      };
    });

/// Switches the sound, and lets the player hear that it is on.
void chooseSound(WidgetRef ref, {required bool isOn}) {
  ref.read(soundProvider.notifier).choose(isOn: isOn);
  ref.read(playSoundProvider)(GameSound.great);
}

/// Switches the vibration, and lets the player feel that it is on.
void chooseVibration(WidgetRef ref, {required bool isOn}) {
  ref.read(vibrationProvider.notifier).choose(isOn: isOn);
  ref.read(buzzProvider)(BuzzKind.heavy);
}

/// Changes the pack, and lets the player hear it.
void chooseSoundPack(WidgetRef ref, SoundPack pack) {
  ref.read(soundPackProvider.notifier).choose(pack);
  ref.read(playSoundProvider)(GameSound.great, pack: pack.name);
}

/// Gives every button the small sound of a tap, when the player wants it, and
/// has the sounds of the games ready before the first one is needed.
class TapSoundHost extends ConsumerWidget {
  const TapSoundHost({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(playSoundProvider);
    return PressFeel(
      onPress: () {
        if (!ref.read(tapSoundProvider)) return;
        ref.read(playSoundProvider)(GameSound.tap);
      },
      child: child,
    );
  }
}
