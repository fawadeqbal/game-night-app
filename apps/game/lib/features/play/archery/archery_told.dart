import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/archery/archery_call.dart';
import 'package:game_night/features/play/archery/archery_show.dart';
import 'package:game_night/features/play/archery/archery_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// What stands over the range without being in the way of a finger: the wind,
/// what the last arrow came to, and whose turn it is.
class ArcheryTold extends StatelessWidget {
  const ArcheryTold({
    required this.table,
    required this.state,
    required this.show,
    required this.number,
    required this.hasLanded,
    super.key,
  });

  final PlayTable table;
  final ArcheryState state;

  /// The arrow that is shown, and how many were before it.
  final ArcheryShow? show;
  final int number;
  final bool hasLanded;

  /// The points come up in the middle of this much, from the top.
  static const _popTall = 250.0;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final wind = show?.event.air.wind ?? state.air.wind;
    final distance = show?.event.arrow.distance ?? state.target.distance;
    return Stack(
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: WindPill(
            across: wind.across / 10,
            speed: wind.across == 0
                ? words.arcNoWind
                : words.arcSpeed(ArcheryWords.speedOf(wind)),
            distance: words.arcMetres('$distance'),
          ),
        ),
        // Over the face, so that the arrow can be seen in it.
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: _popTall,
          child: BoardPop(
            id: (number, hasLanded),
            pop: show != null && hasLanded
                ? words.popOf(show!.event.arrow)
                : null,
          ),
        ),
        Positioned.fill(child: ArcheryCall(table, state)),
      ],
    );
  }
}
