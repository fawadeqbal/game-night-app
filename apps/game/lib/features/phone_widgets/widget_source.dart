import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/home_widgets.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/features/home/ongoing_cards.dart';
import 'package:game_night/features/locker/locker_copies.dart';
import 'package:game_night/features/ranked/ranked_copies.dart';
import 'package:game_night/features/tournaments/tournament_copies.dart';
import 'package:gn_domain/gn_domain.dart';

/// All that the widgets tell. What is null isn't known.
@immutable
final class WidgetSource {
  const WidgetSource({
    this.account,
    this.progress,
    this.prices,
    this.ranked,
    this.weekly,
    this.cups,
    this.invites = const [],
    this.live,
    this.people,
    this.ongoing = const [],
  });

  final Account? account;
  final Progress? progress;
  final PriceList? prices;
  final RankedSeason? ranked;
  final List<WeeklyCup>? weekly;
  final List<Tournament>? cups;
  final List<GameInvite> invites;
  final List<LiveGame>? live;
  final List<Person>? people;
  final List<Ongoing> ongoing;
}

/// The widgets on the home screen, as of the last look.
final placedWidgetsProvider =
    NotifierProvider<PlacedWidgets, List<PlacedWidget>>(PlacedWidgets.new);

final class PlacedWidgets extends Notifier<List<PlacedWidget>> {
  @override
  List<PlacedWidget> build() => const [];

  Future<void> look() async {
    final found = await ref.read(servicesProvider).homeWidgets.placed();
    if (!ref.mounted) return;
    _signs
      ..clear()
      ..addAll({for (final one in found) one.key: one.sign});
    state = found;
  }

  /// What each shows, by its key.
  final _signs = <String, String>{};

  bool isNew(String key, String sign) => _signs[key] != sign;

  void shown(String key, String sign) => _signs[key] = sign;
}

final _kindsProvider = Provider<Set<HomeWidgetKind>>(
  (ref) => {for (final one in ref.watch(placedWidgetsProvider)) one.kind},
);

final _liveProvider = copyProvider(
  (services) => services.friends.gamesToWatch(),
);

/// Asks the server only for what a widget on the home screen shows.
final widgetSourceProvider = Provider.autoDispose<WidgetSource>((ref) {
  bool has(HomeWidgetKind kind) =>
      ref.watch(_kindsProvider.select((kinds) => kinds.contains(kind)));
  final account = ref.watch(accountProvider);
  if (account == null) return const WidgetSource();
  final isDaily = has(HomeWidgetKind.daily) || has(HomeWidgetKind.all);
  final hasCup = has(HomeWidgetKind.cup) && !account.isGuest;
  final hasFriends = has(HomeWidgetKind.friends) && !account.isGuest;
  final hasRank = has(HomeWidgetKind.rank) && !account.isGuest;
  return WidgetSource(
    account: account,
    progress: ref.watch(progressProvider).value?.value,
    prices: isDaily ? ref.watch(pricesProvider).value : null,
    ranked: hasRank ? ref.watch(rankedProvider).value : null,
    weekly: hasCup ? ref.watch(weeklyCupsProvider).value : null,
    cups: hasCup
        ? ref
              .watch(myCupsProvider)
              .value
              ?.map((mine) => mine.tournament)
              .toList()
        : null,
    invites: hasFriends ? ref.watch(invitesProvider) : const [],
    live: hasFriends ? ref.watch(_liveProvider).value : null,
    people: hasFriends ? ref.watch(peopleProvider).value : null,
    ongoing: hasCup || has(HomeWidgetKind.play)
        ? ref.watch(ongoingProvider).value ?? const []
        : const [],
  );
});

/// Asks again for what the widgets show, such as after a game.
void askForWidgets(WidgetRef ref) {
  final kinds = ref.read(_kindsProvider);
  if (ref.read(accountProvider)?.isGuest ?? true) return;
  if (kinds.contains(HomeWidgetKind.rank)) ref.invalidate(rankedProvider);
  if (kinds.contains(HomeWidgetKind.friends)) ref.invalidate(_liveProvider);
  if (kinds.contains(HomeWidgetKind.cup)) {
    ref
      ..invalidate(weeklyCupsProvider)
      ..invalidate(myCupsProvider);
  }
}
