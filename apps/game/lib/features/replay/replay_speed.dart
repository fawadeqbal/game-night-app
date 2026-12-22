import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';

/// How fast a game is played back.
enum ReplaySpeed {
  slow(pace: 1.5, gap: Duration(milliseconds: 1600)),
  medium(pace: 1, gap: Duration(milliseconds: 750)),
  fast(pace: .45, gap: Duration(milliseconds: 160));

  const ReplaySpeed({required this.pace, required this.gap});

  /// How many times as long a move takes as in the game.
  final double pace;

  /// Between two moves.
  final Duration gap;
}

extension ReplaySpeedWords on AppLocalizations {
  Map<ReplaySpeed, String> get replaySpeeds => {
    ReplaySpeed.slow: replaySlow,
    ReplaySpeed.medium: replayMedium,
    ReplaySpeed.fast: replayFast,
  };
}

/// The speed this player likes, kept on the phone.
final replaySpeedProvider = NotifierProvider<ReplaySpeedNotifier, ReplaySpeed>(
  ReplaySpeedNotifier.new,
);

final class ReplaySpeedNotifier extends Notifier<ReplaySpeed> {
  static const _setting = 'replay_speed';

  @override
  ReplaySpeed build() {
    final saved = ref.watch(settingsProvider.select((all) => all[_setting]));
    return ReplaySpeed.values.asNameMap()[saved] ?? ReplaySpeed.medium;
  }

  void choose(ReplaySpeed speed) =>
      ref.read(settingsProvider.notifier).set(_setting, speed.name);
}
