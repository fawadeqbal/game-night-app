import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/sharing.dart';
import 'package:game_night/features/daily/daily_words.dart';
import 'package:game_night/features/friends/invite_links.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Sends the result to friends: how well it went, and never how it goes in.
class DailyShare extends ConsumerWidget {
  const DailyShare(this.shot, {required this.best, super.key});

  final DailyShot shot;

  /// Null when it wasn't solved.
  final DailyBest? best;

  static const _star = '⭐';

  static String textOf(
    AppLocalizations words,
    DailyShot shot,
    DailyBest? best,
  ) {
    final name = '${words.appTitle} · ${words.dailyName(shot)}';
    const link = InviteLink.dailyShot;
    return best == null
        ? words.dlyShareMissed(name, link)
        : words.dlyShareSolved(
            name,
            _star * best.stars,
            words.dailyResult(best),
            link,
          );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final text = textOf(words, shot, best);
    final share = Builder(
      builder: (context) => GameButton(
        label: words.share,
        kind: GameButtonKind.secondary,
        fullWidth: true,
        icon: const GameIcon(GameIcons.swipeShare),
        iconSize: 20,
        onPressed: () => unawaited(
          ref
              .read(servicesProvider)
              .sharing
              .share(text, title: words.titleDaily, from: placeOf(context)),
        ),
      ),
    );
    final whatsApp = GameButton(
      label: words.whatsApp,
      kind: GameButtonKind.whatsApp,
      fullWidth: true,
      icon: const GameIcon(GameIcons.whatsApp),
      iconSize: 20,
      onPressed: () => unawaited(shareOnWhatsApp(context, ref, text)),
    );
    if (isLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [whatsApp, share],
      );
    }
    return Row(
      spacing: Space.x8,
      children: [
        Expanded(flex: 4, child: share),
        Expanded(flex: 5, child: whatsApp),
      ],
    );
  }
}
