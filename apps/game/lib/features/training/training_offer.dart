import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/history/history_screen.dart';
import 'package:game_night/features/training/training_progress.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Before their first Carrom game, offers a new player to learn the first
/// shot. Once, and never to someone who has played or trained. True when the
/// game can start.
Future<bool> offerTraining(
  BuildContext context,
  WidgetRef ref,
  GameKind game,
) async {
  final player = ref.read(accountProvider)?.id;
  if (game != GameKind.carrom || player == null) return true;
  final setting = 'training_offered_$player';
  final settings = ref.read(settingsProvider.notifier);
  if (ref.read(settingsProvider).containsKey(setting)) return true;
  if (ref.read(trainingProvider).stars.isNotEmpty) return true;
  // Listening keeps it alive until the answer is there.
  final listening = ref.listenManual(myGamesProvider, (_, _) {});
  final history = await ref.read(myGamesProvider.future);
  listening.close();
  if (!context.mounted) return false;
  settings.set(setting, 'yes');
  if (history.games.any((one) => one.$1.game == GameKind.carrom)) return true;
  final choice = await showGameSheet<bool>(
    context,
    builder: (_) => const _Offer(),
  );
  if (!context.mounted) return false;
  if (choice ?? false) {
    AppNavigation.of(context)
        .open(AppScreen.training.location(CarromLessons.all.first.id));
  }
  // Closing the sheet starts nothing.
  return choice == false;
}

class _Offer extends StatelessWidget {
  const _Offer();

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return GameSheet(
      title: words.trnOfferTitle,
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          Lead(words.trnOffer),
          GameButton(
            label: words.trnOfferLearn,
            kind: GameButtonKind.gold,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          GameButton(
            label: words.trnOfferPlay,
            kind: GameButtonKind.soft,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}
