import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/quick/match_words.dart';
import 'package:game_night/features/quick/quick_table.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The player at a table, across from an empty chair or from the [opponent].
/// It is one card before and after they meet, so only their side changes.
class MeetingCard extends ConsumerWidget {
  const MeetingCard(
    this.table, {
    required this.status,
    this.opponent,
    this.waited,
    super.key,
  });

  final QuickTable table;
  final Widget status;
  final RoomPlayer? opponent;

  /// How long the chair is empty. It shows there and not further down, where
  /// a small phone has its buttons.
  final Duration? waited;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final QuickTable(:game, :stake, :kind, :level) = table;
    final look = MatchLook.of(ref, words, kind: kind, stake: stake);
    final account = ref.watch(accountProvider);
    final myLevel = ref.watch(
      progressProvider.select((copy) => copy.value?.value.level),
    );
    final size = MatchFace.faceSize(context);
    final isRanked = kind == RoomKind.ranked;
    final entry = CoinText.amount(stake, isStake: true);
    return MatchCard(
      colors: look.colors,
      isGrand: look.isGrand,
      isFound: opponent != null,
      emblem: Text(look.icon, style: GameType.body(FontSizes.h2L, height: 1)),
      title: look.name,
      tagline: look.tagline,
      mine: MatchFace(
        avatar: PlayerAvatar(
          userId: account?.id ?? '',
          name: account?.name ?? '',
          seat: 0,
          size: size,
          ring: MatchFace.ring,
        ),
        name: account?.name ?? '',
        note: myLevel == null ? null : LevelChip(words.levelNumber('$myLevel')),
      ),
      theirs: switch (opponent) {
        final opponent? => MatchFace(
          key: ValueKey(opponent.userId),
          avatar: StepIn(
            scale: .4,
            turn: -.35,
            child: PlayerAvatar(
              userId: opponent.userId,
              name: opponent.name,
              seat: 1,
              size: size,
              ring: MatchFace.ring,
            ),
          ),
          name: opponent.name,
        ),
        null => MatchFace(
          avatar: SearchingFace(size: size),
          name: words.searchingNow,
          note: switch (waited) {
            final waited? => _Waited(waited),
            null => null,
          },
          isWaiting: true,
        ),
      },
      prize: MatchPrize(
        art: stake > 0 ? CoinPile(tier: look.tier) : null,
        label: stake > 0 ? words.prize : words.winLabel,
        prize: isRanked
            ? const Text('+25')
            : CoinText(CoinText.amount(stake > 0 ? 2 * stake : 25)),
        note: isRanked
            ? Text(words.unitPoints)
            : stake > 0
            ? CoinText(words.entryEachRanked(entry))
            : null,
      ),
      status: status,
      place: [
        words.gameName(game),
        if (level != null) words.snakesLevel(level),
      ].join(' · '),
    );
  }
}

/// "0:12". Hearing every second would be too much.
class _Waited extends StatelessWidget {
  const _Waited(this.time);

  final Duration time;

  @override
  Widget build(BuildContext context) {
    final seconds = '${time.inSeconds % 60}'.padLeft(2, '0');
    return ExcludeSemantics(
      child: LevelChip('${time.inMinutes}:$seconds', icon: GameIcons.clock),
    );
  }
}
