import 'package:game_night/features/ranked/season_words.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/look_words.dart';
import 'package:gn_domain/gn_domain.dart';

/// Why coins or gems came in or went out.
extension WalletWords on AppLocalizations {
  /// A picture and the words for a [WalletEntry.reason], such as `pot:ABC234`.
  (String, String) walletReason(String reason) {
    final [kind, ...about] = reason.split(':');
    final first = about.firstOrNull ?? '';
    return switch (kind) {
      // Kept in the stash first.
      'stash' when about.isNotEmpty => walletReason(about.join(':')),
      'game' => ('🎲', _of(whyGame, first)),
      'game_boost' => ('🚀', _of(whyGameBoost, first)),
      'challenge' => (
        '✅',
        switch (challengeName(first)) {
          final name? => whyChallengeOf(name),
          null => whyChallenge,
        },
      ),
      'all_challenges' => ('🏅', whyAllChallenges),
      'daily' => ('🎁', whyDaily),
      'buy' => (
        '🛍️',
        switch ((
          LookKind.values.asNameMap()[first],
          about.elementAtOrNull(1),
        )) {
          (final look?, final id?) => whyBought(lookName(look, id)),
          _ => whyBought(first),
        },
      ),
      'item' => ('🧰', whyBought(_item(first) ?? first)),
      'swap' => ('🔄', whySwap),
      'stake' => ('🪙', _of(whyStake, first)),
      'pot' => ('💰', _of(whyPot, first)),
      'refund' => ('↩️', _of(whyRefund, first)),
      'fee' => ('🎟️', _of(whyFee, first)),
      'prize' => ('🏆', _of(whyPrize, first)),
      'champion' => ('👑', _of(whyChampion, first)),
      'season' => (
        '🏆',
        [
          whySeason,
          if (SeasonMonth.isId(first)) seasonName(SeasonMonth.parse(first)),
          if (RankTier.values.asNameMap()[about.elementAtOrNull(1)]
              case final tier?)
            tierName(tier),
        ].join(' · '),
      ),
      'level' => ('⭐', whyLevel(first)),
      'topup' => ('➕', whyTopUp),
      'exchange' => ('💎', whyExchange),
      'lucky' => ('🍀', whyLucky),
      'activity' => ('🎯', whyActivity),
      'shop' => ('🛒', whyShop),
      'gift' => ('🎁', whyGift),
      'reroll' => ('🎲', _of(whyReroll, first)),
      'gift_box' => ('🎁', whyGiftBox),
      'referral' => ('💌', whyReferral),
      'invited' => ('🎉', whyInvited),
      'box' => ('🎁', whyBox),
      'calendar' => ('📅', whyCalendar),
      // In the words of whoever gave it.
      'admin' => (
        '🎁',
        switch (about.join(':').trim()) {
          '' => whyFromTeam,
          final said => said,
        },
      ),
      _ => ('⚙️', whyOther),
    };
  }

  String? _item(String id) {
    for (final item in LockerItem.values) {
      if (item.id == id) return lockerItem(item).$2;
    }
    return null;
  }

  /// With the code of the room or tournament.
  static String _of(String what, String code) =>
      code.isEmpty ? what : '$what · $code';
}
