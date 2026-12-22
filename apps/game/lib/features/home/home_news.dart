import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Words from the team, and the reminder for a guest to save.
class HomeNews extends ConsumerWidget {
  const HomeNews({super.key});

  static const _bannerHidden = 'save_banner_hidden';
  static const _newsHidden = 'news_hidden';
  static const _bannerRest = Duration(days: 3);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final keep = ref.read(settingsProvider.notifier);
    final now = ref.watch(servicesProvider).clock.now();
    final news = ref.watch(configProvider).announcements;
    final hidden = (settings[_newsHidden] ?? '').split(' ').toSet();
    final hiddenAt = int.tryParse(settings[_bannerHidden] ?? '') ?? 0;
    final isGuest =
        ref.watch(accountProvider.select((a) => a?.isGuest)) ?? false;
    final isResting =
        now.difference(DateTime.fromMillisecondsSinceEpoch(hiddenAt)) <
        _bannerRest;

    void hide(Announcement item) => keep.set(
      _newsHidden,
      // Only those that are still there, so the list never grows old.
      [
        for (final other in news)
          if (other.id == item.id || hidden.contains(other.id)) other.id,
      ].join(' '),
    );

    final cards = [
      if (isGuest && !isResting)
        SaveBanner(
          title: words.saveProgress,
          action: words.save,
          hideLabel: words.hideForNow,
          onPressed: () => AppNavigation.of(context).open(AppScreen.save.path),
          onHide: () {
            keep.set(_bannerHidden, '${now.millisecondsSinceEpoch}');
            ref.read(toastsProvider.notifier).show(words.hiddenForDays);
          },
        ),
      for (final item in news)
        if (!hidden.contains(item.id)) _card(context, item, () => hide(item)),
    ];
    return cards.isEmpty
        ? const SizedBox.shrink()
        : Column(spacing: Space.x8, children: cards);
  }

  Widget _card(BuildContext context, Announcement item, VoidCallback onHide) {
    // Written for the web app, as `#/shop`.
    final link = item.buttonLink?.replaceFirst('#', '');
    final leads = link != null && AppScreen.at(link) != null;
    return NewsCard(
      title: item.title,
      body: item.body,
      tone: switch (item.tone) {
        'good' => NewsTone.good,
        'warn' => NewsTone.warn,
        _ => NewsTone.news,
      },
      action: leads ? item.buttonLabel : null,
      onAction: leads ? () => AppNavigation.of(context).open(link) : null,
      hideLabel: AppLocalizations.of(context).hideThis,
      onHide: onHide,
    );
  }
}
