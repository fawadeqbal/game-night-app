import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

extension SupportWords on AppLocalizations {
  String topicName(SupportTopic topic) => switch (topic) {
    SupportTopic.account => supportAccount,
    SupportTopic.coins => supportCoins,
    SupportTopic.game => supportGame,
    SupportTopic.bug => supportBug,
    SupportTopic.player => supportPlayer,
    SupportTopic.other => supportOther,
  };

  /// How far it is, from where the player stands.
  String stageName(SupportTicket ticket) => switch (ticket.stage) {
    _ when ticket.isUnread => supportStageNew,
    SupportStage.open => supportStageOpen,
    SupportStage.inProgress => supportStageBusy,
    SupportStage.waiting => supportStageAnswered,
    SupportStage.resolved => supportStageSolved,
    SupportStage.closed => supportStageClosed,
  };

  String eventText(SupportEvent event, {required bool isMine}) =>
      switch (event) {
        SupportEvent.resolved =>
          isMine ? supportSolvedByYou : supportSolvedByUs,
        SupportEvent.reopened => supportOpenedAgain,
        SupportEvent.closed => supportStageClosed,
      };
}

RoomMood moodOf(SupportTicket ticket) => ticket.isUnread
    ? RoomMood.playing
    : ticket.stage.isDone
    ? RoomMood.finished
    : RoomMood.waiting;
