import 'package:flutter/widgets.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

extension TalkWords on AppLocalizations {
  /// In the reader's language when it is one this app knows.
  String emoteText(QuickEmote emote) => switch (emote.id) {
    'p_nice' => sayNice,
    'p_gg' => sayGoodGame,
    'p_close' => sayClose,
    'p_turn' => yourTurn,
    _ => emote.value,
  };

  String stickerText(Sticker sticker) => switch (sticker) {
    Sticker.gg => stickerGg,
    Sticker.lucky => stickerLucky,
    Sticker.toogood => stickerTooGood,
    Sticker.nexttime => stickerNextTime,
    Sticker.haha => stickerHaha,
    Sticker.ouch => stickerOuch,
    Sticker.hurry => stickerHurry,
    Sticker.wow => stickerWow,
    Sticker.party => stickerParty,
    Sticker.clutch => stickerClutch,
    Sticker.gl => stickerLuck,
    Sticker.oops => stickerOops,
    Sticker.crown => stickerCrown,
    Sticker.bow => stickerBow,
    Sticker.boss => stickerBoss,
    Sticker.gem => stickerFlawless,
  };
}

/// A [sticker] of the chat, in words the player reads.
class StickerView extends StatelessWidget {
  const StickerView(this.sticker, {this.isSmall = false, super.key});

  final Sticker sticker;
  final bool isSmall;

  /// Null for one this version of the app doesn't know.
  static StickerView? of(String id, {bool isSmall = false}) =>
      switch (Sticker.values.asNameMap()[id]) {
        final sticker? => StickerView(sticker, isSmall: isSmall),
        null => null,
      };

  @override
  Widget build(BuildContext context) => StickerArt(
    sticker.emoji,
    AppLocalizations.of(context).stickerText(sticker),
    isSmall: isSmall,
    tone: switch (sticker) {
      Sticker.ouch || Sticker.nexttime => StickerTone.red,
      Sticker.gg || Sticker.wow => StickerTone.teal,
      Sticker.party || Sticker.clutch => StickerTone.pink,
      Sticker.gl || Sticker.oops => StickerTone.blue,
      Sticker(pack: StickerPack.royal) => StickerTone.royal,
      _ => StickerTone.gold,
    },
  );
}
