import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/daily/daily_answer_screen.dart';
import 'package:game_night/features/daily/daily_play_screen.dart';
import 'package:game_night/features/daily/daily_progress.dart';
import 'package:game_night/features/daily/daily_screen.dart';
import 'package:game_night/features/daily/daily_welcome.dart';

/// The Daily Shot: its page, its board or the answer of the day before. Who
/// comes from a friend's link and has no account can begin here.
class DailyGate extends ConsumerStatefulWidget {
  const DailyGate(this.part, {super.key});

  static const play = 'play';
  static const answer = 'answer';

  final String? part;

  @override
  ConsumerState<DailyGate> createState() => _DailyGateState();
}

class _DailyGateState extends ConsumerState<DailyGate> {
  /// The day on the board. It stays when the clock strikes twelve, so nobody
  /// loses the board in the middle of a try.
  String? _day;

  @override
  Widget build(BuildContext context) {
    if (ref.watch(accountProvider) == null) return const DailyWelcome();
    final daily = ref.watch(dailyProvider);
    switch (widget.part) {
      case DailyGate.play:
        if (daily != null && daily.canPlay) _day ??= daily.today?.day;
        if (_day case final day?) {
          return DailyPlayScreen(day, key: ValueKey(day));
        }
      case DailyGate.answer:
        _day ??= daily?.last?.shot.day;
        if (_day case final day?) {
          return DailyAnswerScreen(day, key: ValueKey(day));
        }
    }
    return const DailyScreen();
  }
}
