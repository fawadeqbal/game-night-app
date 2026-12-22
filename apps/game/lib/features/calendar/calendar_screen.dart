import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/collect_button.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/reward_view.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/locker/balance.dart';
import 'package:game_night/features/locker/look_picture.dart';
import 'package:game_night/features/ranked/season_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/look_words.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Kept here for the page's own loading and failure.
final CopyProvider<RewardCalendar> _monthProvider = copyProvider(
  (services) => services.rewards.calendar(),
);

/// One reward for each day the player comes by this month.
class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    return GamePage(
      title: words.titleCalendar,
      onBack: AppNavigation.of(context).back,
      maxWidth: GamePage.mid,
      actions: const [BalanceButton()],
      onRefresh: () => Future.wait<void>([
        refreshAll(ref),
        ref.read(_monthProvider.notifier).refresh(),
      ]),
      child: CopyArea<RewardCalendar>(
        _monthProvider,
        icon: GameIcons.menuCal,
        builder: (calendar) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x12,
          children: [
            _Today(calendar),
            FeltNote(words.calNote),
            FeltHeading(
              words.seasonMonthName(SeasonMonth.parse(calendar.month)),
              detail: '${calendar.claims}/${calendar.days.length}',
            ),
            _Days(calendar),
          ],
        ),
      ),
    );
  }
}

class _Today extends ConsumerWidget {
  const _Today(this.calendar);

  final RewardCalendar calendar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final next = calendar.next;
    if (next == null || !calendar.isReady) {
      return CalendarHero(
        title: next == null ? words.calAll : words.calSeeYou,
        detail: words.calCollected(
          '${calendar.days.length}',
          '${calendar.claims}',
        ),
      );
    }
    final title = words.calDay('${next.day}');
    final look = next.reward.look;
    return CalendarHero(
      title: title,
      detail: next.rare ? words.calRareWaits : words.calToday,
      isRare: next.rare,
      reward: RewardView(next.reward, isOnDark: next.rare),
      action: CollectButton(
        title: title,
        done: look == null
            ? null
            : next.owned
            ? words.calDupe(words.nameOfLook(look))
            : words.calUnlocked(words.nameOfLook(look)),
        onCollect: () async {
          final taken = await ref
              .read(servicesProvider)
              .rewards
              .collectCalendar();
          return taken.map((day) => day.reward);
        },
      ),
    );
  }
}

class _Days extends StatelessWidget {
  const _Days(this.calendar);

  final RewardCalendar calendar;

  /// About as wide as a tile wants to be.
  static const double _tile = 86;

  @override
  Widget build(BuildContext context) {
    final wide = isLargeText(context) ? _tile * 1.6 : _tile;
    return LayoutBuilder(
      builder: (context, box) => TileGrid(
        columns: (box.maxWidth / wide).floor().clamp(2, 7),
        gap: Space.x8,
        children: [
          for (final (at, day) in calendar.days.indexed)
            _Day(
              day,
              at < calendar.claims
                  ? CalendarTileState.taken
                  : at == calendar.claims && calendar.isReady
                  ? CalendarTileState.now
                  : CalendarTileState.later,
            ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day(this.day, this.state);

  final CalendarDay day;
  final CalendarTileState state;

  /// The day's main picture and its short label.
  (Widget, String) _face(AppLocalizations words) {
    final Reward(:look, :items, :money) = day.reward;
    if (look != null) {
      final kind = LookKind.values.asNameMap()[look.kind];
      return (
        kind == null ? const EmojiPicture('✨') : LookPicture(kind, look.id),
        words.nameOfLook(look),
      );
    }
    if (items.entries.firstOrNull case MapEntry(key: final id, :final value)) {
      final (emoji, name, _) = words.thing(id);
      return (
        EmojiPicture(emoji),
        value > 1 ? words.calItems('$value', name) : name,
      );
    }
    return money.gems > 0
        ? (const GemIcon(size: 28), words.calGems(money.gems))
        : (
            const CoinIcon(size: 28),
            words.dailyCoins(formatShort(money.coins)),
          );
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final (picture, label) = _face(words);
    final note =
        day.owned && day.gemsIfOwned > 0 && state != CalendarTileState.taken
        ? words.calOwned(day.gemsIfOwned)
        : null;
    return CalendarTile(
      day: '${day.day}',
      picture: picture,
      label: label,
      note: note,
      rareLabel: day.rare ? words.calRare : null,
      state: state,
      spokenLabel: [
        words.calDay('${day.day}'),
        words.spokenPrize(day.reward),
        if (day.rare) words.calRare,
        ?note,
        if (state == CalendarTileState.taken) words.calTakenSpoken,
        if (state == CalendarTileState.now) words.calNowSpoken,
      ].join(', '),
    );
  }
}
