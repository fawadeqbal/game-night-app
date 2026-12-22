import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/features/bump/bump.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Bump to play: what it is, its switch, and the friends who are close enough.
class BumpCard extends ConsumerWidget {
  const BumpCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final access = ref.watch(bumpAccessProvider).value;
    if (access == null || access == NearbyAccess.missing) {
      return const SizedBox.shrink();
    }
    final isOn = ref.watch(bumpOnProvider);
    final phones = ref.watch(closePhonesProvider).value ?? const [];
    final button = switch ((isOn, access)) {
      (false, _) => words.bumpTurnOn,
      (true, NearbyAccess.mustAsk) => words.bumpAllow,
      _ => null,
    };
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          CardTitle(words.bumpTitle),
          IconNote(
            text: switch ((isOn, access)) {
              (false, _) => words.bumpNote,
              (true, NearbyAccess.mustAsk) => words.bumpMustAllow,
              (true, NearbyAccess.refused) => words.bumpRefused,
              (true, NearbyAccess.off) => words.bumpBluetoothOff,
              _ => words.bumpReady,
            },
          ),
          for (final phone in phones)
            PlayerRow(
              key: ValueKey(phone.code),
              avatar: PlayerAvatar(
                userId: phone.card.userId,
                name: phone.card.name,
              ),
              name: phone.card.name,
              detail: words.bumpIsClose,
              trailing: RowButton(
                label: words.play,
                spokenLabel: words.bumpMet(phone.card.name),
                isAccent: true,
                onPressed: () => ref.read(bumpProvider.notifier).meet(phone),
              ),
            ),
          if (button != null) ...[
            GameButton(
              label: button,
              kind: GameButtonKind.secondary,
              fullWidth: true,
              onPressed: () => unawaited(chooseBump(ref, isOn: true)),
            ),
            SmallNote(words.bumpPrivacy, textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}
