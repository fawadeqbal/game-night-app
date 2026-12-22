import 'package:game_night/app/cues.dart';

/// Remembers what was played, such as `classic/roll`.
final class FakeSounds implements SoundPlayer {
  final played = <String>[];
  final loaded = <String>{};

  @override
  Future<void> load(Iterable<String> files) async => loaded.addAll(files);

  @override
  void play(String file, {double volume = 1}) => played.add(
    file.replaceFirst('assets/sounds/', '').replaceFirst('.wav', ''),
  );
}
