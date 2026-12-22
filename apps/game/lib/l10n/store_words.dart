import 'package:game_night/l10n/gen/app_localizations.dart';

/// The names of what the shop sells. They come from the server in English,
/// where the team can change them: those it started with have a translation,
/// and others stay as they are written.
extension StoreWords on AppLocalizations {
  String offerTitle(String title) => switch (title) {
    'Pile of coins' => offerCoinsS,
    'Bag of coins' => offerCoinsM,
    'Chest of coins' => offerCoinsL,
    'Handful of gems' => offerGemsS,
    'Pouch of gems' => offerGemsM,
    'Crate of gems' => offerGemsL,
    'Lucky box' => boxLucky,
    '5 Lucky boxes' => offerFiveBoxes,
    'Golden box' => boxGolden,
    'Diamond box' => boxDiamond,
    'Dice re-roll' => itemReroll,
    '5 dice re-rolls' => offerFiveRerolls,
    'Coin boost' => itemBoost,
    'Challenge swap' => itemSwap,
    'Streak freeze' => itemFreeze,
    'Starter pack' => offerStarter,
    'Pro pack' => offerPro,
    _ => title,
  };

  String offerTag(String tag) => switch (tag) {
    'Popular' => tagPopular,
    'Best value' => tagBestValue,
    '2 a day' => tagTwoADay,
    'Save 20%' => tagSaveFifth,
    'Rare looks' => tagRareLooks,
    'One time only' => tagOneTime,
    'Once a day' => tagOnceADay,
    _ => tag,
  };

  /// Why a box gave coins instead.
  String boxNote(String note) => switch (note) {
    'You own every look, so you get coins' => boxOwnAll,
    'Your bag of these is full, so you get coins' => boxBagFull,
    _ => note,
  };
}
