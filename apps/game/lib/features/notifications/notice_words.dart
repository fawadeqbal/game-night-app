import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/intl.dart';

typedef Notice = ({String title, String? body});

extension NoticeWords on AppLocalizations {
  /// What a line of the inbox says. The server writes it in English and sends
  /// along what it is about, so the app says it in the player's own language.
  /// A kind this app doesn't know yet keeps the server's words.
  Notice notice(AppNotification line) {
    final name = line.data['name'];
    final title = line.data['title'];
    return switch ((line.kind, name, title)) {
      ('friend_request', final String name, _) => (
        title: noticeFriendRequest(name),
        body: noticeFriendRequestBody,
      ),
      ('friend_accepted', final String name, _) => (
        title: noticeFriendAccepted(name),
        body: noticeFriendAcceptedBody,
      ),
      ('invite', final String name, final String title) => (
        title: noticeInvite(name),
        body: line.data['kind'] == 'tournament'
            ? noticeInviteCup(title)
            : noticeInviteRoom(title),
      ),
      ('match_ready', final String name, final String title) => (
        title: noticeMatchReady,
        body: noticeMatchAgainst(name, title),
      ),
      ('tournament_soon', _, final String title) => (
        title: noticeCupSoon(title),
        body: noticeCupSoonBody,
      ),
      ('tournament_done', _, final String title) => (
        title: noticeCupDone(title),
        body: name is String ? noticeCupChampion(name) : noticeCupDoneBody,
      ),
      ('weekly_missed', _, final String title) => (
        title: noticeWeekMissed(title),
        body: line.data['paused'] == true
            ? noticeWeekPausedBody
            : noticeWeekMissedBody,
      ),
      ('stash', _, _) => (
        title: _reward('${line.data['source']}'),
        body: _worth(line.data) ?? noticeClaimInStash,
      ),
      ('daily', _, _) => (title: noticeDaily, body: noticeDailyBody),
      ('daily_shot', _, _) => (
        title: noticeDailyShot,
        body: noticeDailyShotBody,
      ),
      ('season_place', _, _) => (
        title: noticeSeasonOver,
        body: noticeSeasonPlace(
          '${line.data['place']}',
          '${line.data['points']}',
        ),
      ),
      ('club_removed', _, final String title) => (
        title: noticeClubRemoved(title),
        body: noticeClubRemovedBody,
      ),
      ('club_removed', _, _) => (
        title: noticeClubClosed,
        body: noticeClubRemovedBody,
      ),
      ('club_owner', _, final String title) => (
        title: noticeClubOwner(title),
        body: noticeClubOwnerBody,
      ),
      ('report_done', _, _) => (
        title: noticeReportDone,
        body: noticeReportDoneBody,
      ),
      // The answer itself is what the server sent along.
      ('support_reply', _, _) => (title: noticeSupportReply, body: line.body),
      ('support_resolved', _, _) => (
        title: noticeSupportSolved,
        body: line.body,
      ),
      ('muted', _, _) => (title: noticeMuted, body: _mutedUntil(line.data)),
      _ => (title: line.title, body: line.body),
    };
  }

  String _reward(String source) {
    final [kind, ...rest] = source.split(':');
    return switch (kind) {
      'season' => noticeRewardSeason,
      'level' when rest.isNotEmpty => noticeRewardLevel(rest.first),
      'prize' => noticeRewardPrize,
      'champion' => noticeRewardChampion,
      'challenge' => noticeRewardChallenge,
      'all_challenges' => noticeRewardChallenges,
      'gift_box' => noticeRewardGift,
      _ => noticeReward,
    };
  }

  /// Null for items, which only the stash can show.
  String? _worth(Map<String, Object?> data) {
    // Challenges share one line a day, so one's worth would be wrong.
    if ('${data['source']}'.startsWith('challenge')) return null;
    final number = NumberFormat.decimalPattern();
    final parts = [
      if (data['coins'] case final num coins when coins > 0)
        noticeCoins(number.format(coins)),
      if (data['gems'] case final num gems when gems > 0)
        noticeGems(number.format(gems)),
    ];
    return parts.isEmpty ? null : parts.join(' + ');
  }

  String? _mutedUntil(Map<String, Object?> data) =>
      switch (DateTime.tryParse('${data['until']}')) {
        null => null,
        final until => noticeMutedUntil(dayAndTime(until)),
      };
}
