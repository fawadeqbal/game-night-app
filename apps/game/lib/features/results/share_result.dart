import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/sharing.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/results/game_hero.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/features/results/results_session.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// A finished game as friends get to see it. It speaks of everyone by name:
/// "Ali wins!", also when Ali or the one who lost sends it.
@immutable
final class SharedGame {
  const SharedGame._({
    required this.game,
    required this.outcome,
    required this.link,
    this.place,
    this.how,
  });

  /// From the result on the screen.
  factory SharedGame.ofResult(GameResult result, AppLocalizations words) {
    final told = result.told;
    final isLocal = result.local != null;
    return SharedGame._(
      game: result.room.game,
      outcome: told.outcome,
      place: isLocal ? null : result.room.name,
      how: words.whyOf(told),
      link: switch (result.record) {
        final record? => InviteLink.game(record.id),
        _ when isLocal => InviteLink.site,
        _ => InviteLink.room(result.room.code),
      },
    );
  }

  /// From the player's history.
  factory SharedGame.ofRecord(GameRecord record, AppLocalizations words) {
    final outcome = GameOutcome.ofRecord(record);
    return SharedGame._(
      game: record.game,
      outcome: outcome,
      place: record.match?.tournament ?? record.roomName,
      how: words.whyOutcome(outcome, record.game),
      link: InviteLink.game(record.id),
    );
  }

  final GameKind game;

  /// With nobody looking.
  final GameOutcome outcome;

  /// The room or tournament. Null for a game on one phone.
  final String? place;
  final String? how;

  /// To the game itself, and to playing one.
  final String link;
}

/// Shows the picture of [shared] before it goes anywhere.
Future<void> showShareSheet(BuildContext context, SharedGame shared) =>
    showGameSheet(context, builder: (_) => _ShareSheet(shared));

/// The picture itself.
class SharedGameCard extends ConsumerWidget {
  const SharedGameCard(this.shared, {super.key});

  final SharedGame shared;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final SharedGame(:game, :outcome, :how) = shared;
    return ShareCard(
      invitation: words.playWithUs,
      address: Uri.parse(InviteLink.site).host,
      child: ResultHero(
        // A game worth sending is worth a cheer.
        tone: outcome.isTie ? ResultTone.tie : ResultTone.win,
        headline: words.headline(outcome).$2,
        subline: (how?.isEmpty ?? true) ? null : how,
        gameName: words.gameName(game),
        gameArt: GameArt(game.look),
        place: shared.place,
        players: [
          for (final side in outcome.sides) standOf(ref, words, game, side),
        ],
      ),
    );
  }
}

class _ShareSheet extends ConsumerStatefulWidget {
  const _ShareSheet(this.shared);

  final SharedGame shared;

  @override
  ConsumerState<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<_ShareSheet> {
  final _picture = GlobalKey();
  bool _isBusy = false;

  SharedGame get _shared => widget.shared;

  Future<void> _share(BuildContext button) async {
    final words = AppLocalizations.of(context);
    final sharing = ref.read(servicesProvider).sharing;
    final from = placeOf(button);
    setState(() => _isBusy = true);
    final png = await _draw();
    if (!mounted) return;
    setState(() => _isBusy = false);
    await sharing.share(
      '${words.shareTextOf(_shared.outcome, _shared.place)}\n${_shared.link}',
      title: words.titleGame,
      picture: png,
      from: from,
    );
  }

  /// Null when this phone can't make one: the words and the link still go.
  Future<Uint8List?> _draw() async {
    final boundary = _picture.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary) return null;
    final image = await boundary.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return bytes?.buffer.asUint8List();
  }

  Future<void> _copy() async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    await ref.read(servicesProvider).sharing.copy(_shared.link);
    toasts.show(words.linkCopied, ToastKind.ok);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return GameSheet(
      title: words.shareResult,
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          ConstrainedBox(
            // The buttons stay on the screen with it.
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * .54,
            ),
            child: FittedBox(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Radii.card),
                child: RepaintBoundary(
                  key: _picture,
                  child: SharedGameCard(_shared),
                ),
              ),
            ),
          ),
          Builder(
            builder: (button) => GameButton(
              label: words.sharePicture,
              icon: const GameIcon(GameIcons.resultShare),
              kind: GameButtonKind.gold,
              onPressed: _isBusy ? null : () => unawaited(_share(button)),
            ),
          ),
          GameButton(
            label: words.copyLink,
            onPressed: () => unawaited(_copy()),
          ),
        ],
      ),
    );
  }
}
