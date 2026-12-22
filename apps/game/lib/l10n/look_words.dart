import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_domain/gn_domain.dart';

/// The names of the looks and items, and how they are earned.
extension LookWords on AppLocalizations {
  String lookKind(LookKind kind) => switch (kind) {
    LookKind.dice => kindDice,
    LookKind.theme => kindBoards,
    LookKind.frame => kindFrames,
    LookKind.title => kindTitles,
    LookKind.sound => kindSounds,
    LookKind.stickers => kindStickers,
  };

  /// The id itself for one this version doesn't know.
  String lookName(LookKind kind, String id) => switch ((kind, id)) {
    (LookKind.theme, 'classic') => lookRedFelt,
    (LookKind.theme, 'emerald') => lookGreenFelt,
    (LookKind.theme, 'ocean') => lookBlueFelt,
    (LookKind.theme, 'royal') => lookRoyal,
    (LookKind.theme, 'wood') => lookWooden,
    (LookKind.sound, 'classic') => lookSettingsPack,
    (LookKind.frame, 'none') => lookNoFrame,
    (LookKind.title, 'none') => lookNoTitle,
    (LookKind.stickers, 'party') => packParty,
    (LookKind.stickers, 'royal') => packRoyal,
    (_, 'classic') => lookClassic,
    (_, 'ruby') => lookRuby,
    (_, 'ocean') => lookOcean,
    (_, 'emerald') => lookEmerald,
    (_, 'marble') => lookMarble,
    (_, 'ice') => lookIce,
    (_, 'midnight') => lookMidnight,
    (_, 'candy') => lookCandy,
    (_, 'neon') => lookNeon,
    (_, 'wood') => lookOak,
    (_, 'gold') => lookGold,
    (_, 'galaxy') => lookGalaxy,
    (_, 'lava') => lookLava,
    (_, 'sunset') => lookSunset,
    (_, 'sakura') => lookSakura,
    (_, 'desert') => lookDesert,
    (_, 'arctic') => lookArctic,
    (_, 'arcade') => lookArcade,
    (_, 'silver') => lookSilver,
    (_, 'rainbow') => lookRainbow,
    (_, 'fire') => lookFire,
    (_, 'loyal') => lookLoyal,
    (_, 'champion') => lookChampion,
    (_, 'rookie') => lookRookie,
    (_, 'regular') => lookRegular,
    (_, 'veteran') => lookVeteran,
    (_, 'winner') => lookWinner,
    (_, 'royalty') => lookRoyalty,
    (_, 'finalist') => lookFinalist,
    (_, 'collector') => lookCollector,
    (_, 'roller') => lookRoller,
    (_, 'legend') => lookLegend,
    (_, 'chimes') => lookChimes,
    _ => id,
  };

  /// A title as others read it. Null for none, and for one this version
  /// doesn't know.
  String? wornTitle((String? id, int championships) worn) => switch (worn.$1) {
    null || 'none' => null,
    'champion' when worn.$2 > 1 => titleChampions('${worn.$2}'),
    final id when LookKind.title.ids.contains(id) => lookName(
      LookKind.title,
      id,
    ),
    _ => null,
  };

  String lookQuest(LookQuest quest) => switch (quest) {
    LookQuest.winTen => questWinTen,
    LookQuest.winFifty => questWinFifty,
    LookQuest.playTwentyFive => questPlayTwentyFive,
    LookQuest.playHundred => questPlayHundred,
    LookQuest.sevenDays => questSevenDays,
    LookQuest.reachFinal => questFinal,
    LookQuest.winTournament => questTournament,
    LookQuest.ownTwelve => questOwnTwelve,
  };

  (String emoji, String name, String note) lockerItem(LockerItem item) =>
      switch (item) {
        LockerItem.boost => ('🚀', itemBoost, itemBoostNote),
        LockerItem.swap => ('🔄', itemSwap, itemSwapNote),
        LockerItem.freeze => ('🧊', itemFreeze, itemFreezeNote),
        LockerItem.reroll => ('🎲', itemReroll, itemRerollNote),
      };
}
