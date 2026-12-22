import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/talk/talk_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The stickers this player can send, then a look at the packs they don't
/// have.
class StickerTray extends ConsumerWidget {
  const StickerTray({required this.onPicked, super.key});

  final ValueChanged<Sticker> onPicked;

  static const _inRow = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final progress = ref.watch(progressProvider).value?.value;
    bool isOpen(StickerPack pack) =>
        pack == StickerPack.free ||
        (progress?.owns('stickers', pack.name) ?? false);
    Widget keys(StickerPack pack) => KeyGrid(
      inRow: _inRow,
      children: [
        for (final sticker in Sticker.of(pack))
          TalkKey.art(
            StickerView(sticker, isSmall: true),
            label: words.sendThis(words.stickerText(sticker)),
            onPressed: () => onPicked(sticker),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x6,
      children: [
        for (final pack in StickerPack.values)
          if (pack == StickerPack.free)
            keys(pack)
          else
            PackSection(
              title: switch (pack) {
                StickerPack.party => words.packParty,
                _ => words.packRoyal,
              },
              lockedNote: isOpen(pack) ? null : words.stickersLocked,
              child: isOpen(pack)
                  ? keys(pack)
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: Space.x8,
                      children: [
                        for (final sticker in Sticker.of(pack).take(2))
                          StickerView(sticker, isSmall: true),
                      ],
                    ),
            ),
      ],
    );
  }
}
