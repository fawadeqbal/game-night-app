import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/player_looks.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/talk/talk_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/look_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// A look, small enough for a tile. Everywhere a look is shown, it is this.
class LookPicture extends ConsumerWidget {
  const LookPicture(this.kind, this.id, {super.key});

  final LookKind kind;
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    return switch (kind) {
      LookKind.dice => DicePicture(DiceSkin.of(id)),
      LookKind.theme => BoardPicture(
        Board.fromId(id),
        skin: ref.watch(
          playerDiceProvider(ref.watch(accountProvider)?.id ?? ''),
        ),
      ),
      LookKind.frame => MyAvatar(size: 48, frame: AvatarFrame.of(id)),
      LookKind.title =>
        id == 'none'
            ? const EmojiPicture('–')
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: TitleTag(words.lookName(kind, id), isBig: true),
              ),
      LookKind.sound => EmojiPicture(switch (id) {
        'arcade' => '👾',
        'chimes' => '🔔',
        _ => '🔊',
      }),
      LookKind.stickers => FittedBox(
        fit: BoxFit.scaleDown,
        child: StickerRow(id, count: 2),
      ),
    };
  }
}

/// The first stickers of a pack.
class StickerRow extends StatelessWidget {
  const StickerRow(this.pack, {required this.count, super.key});

  final String pack;
  final int count;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: Space.x10,
    runSpacing: Space.x10,
    children: [
      for (final sticker in Sticker.values.where((s) => s.pack.name == pack))
        if (sticker.index < _first + count)
          StickerView(sticker, isSmall: count == 2),
    ],
  );

  int get _first =>
      Sticker.values.firstWhere((sticker) => sticker.pack.name == pack).index;
}
