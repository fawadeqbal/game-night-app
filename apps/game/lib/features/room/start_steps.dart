import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/quick/match_words.dart';
import 'package:game_night/features/quick/meeting_card.dart';
import 'package:game_night/features/quick/quick_table.dart';
import 'package:game_night/features/room/game_start.dart';
import 'package:game_night/features/tournaments/match_lobby.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// One step after the other, each for a moment. A tap goes on to the next.
class StartSteps extends ConsumerStatefulWidget {
  const StartSteps(this.code, this.start, {super.key});

  final String code;
  final GameStart start;

  @override
  ConsumerState<StartSteps> createState() => _StartStepsState();
}

enum _Step {
  meet(Duration(milliseconds: 1600)),
  pot(Duration(milliseconds: 3000)),
  ready(Duration(milliseconds: 2000));

  const _Step(this.time);

  final Duration time;
}

class _StartStepsState extends ConsumerState<StartSteps>
    with SingleTickerProviderStateMixin {
  late final List<_Step> _steps = [
    if (widget.start.isMeeting) _Step.meet,
    if (widget.start.hasPot) _Step.pot,
    _Step.ready,
  ];

  // The time to read it is the same with reduced motion.
  late final _time = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener((status) => status.isCompleted ? _next() : null);

  int _at = 0;

  @override
  void initState() {
    super.initState();
    if (widget.start.isMeeting) ref.read(cueProvider)(Cue.turn);
    _begin();
  }

  void _begin() {
    _time.duration = _steps[_at].time;
    unawaited(_time.forward(from: 0));
  }

  void _next() {
    if (_at == _steps.length - 1) {
      return ref.read(gameStartProvider(widget.code).notifier).done();
    }
    setState(() => _at++);
    _begin();
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_at];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _next,
      child: StepPage(
        child: Semantics(
          key: ValueKey(step),
          liveRegion: true,
          child: switch (step) {
            _Step.meet => _Meet(widget.start),
            _Step.pot => _Pot(widget.start, _time, time: step.time),
            _Step.ready => _Ready(widget.start, _time),
          },
        ),
      ),
    );
  }
}

class _Meet extends ConsumerWidget {
  const _Meet(this.start);

  final GameStart start;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final me = ref.watch(accountProvider)?.id;
    return MeetingCard(
      QuickTable.of(start.room),
      status: Text(words.opponentFound),
      opponent: start.snapshot.players
          .where((player) => player.userId != me)
          .firstOrNull,
    );
  }
}

class _Pot extends ConsumerWidget {
  const _Pot(this.start, this.progress, {required this.time});

  final GameStart start;
  final Animation<double> progress;
  final Duration time;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final GameStart(:room, :snapshot) = start;
    final look = MatchLook.of(ref, words, kind: room.kind, stake: room.stake);
    return PotCard(
      colors: look.colors,
      isGrand: look.isGrand,
      title: look.name,
      tier: look.tier,
      pot: room.pot,
      entry: room.stake,
      players: _faces(context, ref, snapshot),
      potLabel: words.inThePot,
      winnerLabel: words.winnerTakes,
      progress: progress,
      time: time,
    );
  }
}

/// Everyone who plays, in the size that fits so many.
List<MatchFace> _faces(
  BuildContext context,
  WidgetRef ref,
  RoomSnapshot snapshot, {
  String? firstId,
}) {
  final words = AppLocalizations.of(context);
  final me = ref.watch(accountProvider)?.id;
  final players = snapshot.players;
  final size = MatchFace.faceSize(context, players: players.length);
  return [
    for (final player in players)
      MatchFace(
        avatar: PlayerAvatar(
          userId: player.userId,
          name: player.name,
          seat: player.seat,
          size: size,
          ring: MatchFace.ring,
        ),
        name: player.userId == me ? words.you : player.name,
        isFirst: player.userId == firstId,
      ),
  ];
}

class _Ready extends ConsumerWidget {
  const _Ready(this.start, this.progress);

  final GameStart start;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final room = start.room;
    final me = ref.watch(accountProvider)?.id;
    final look = MatchLook.of(ref, words, kind: room.kind, stake: room.stake);
    final first = start.snapshot.turnPlayer;
    return ReadyCard(
      colors: room.matchId == null ? look.colors : cupColors(context),
      isGrand: look.isGrand,
      art: GameArt(room.game.look),
      game: words.gameName(room.game),
      kind: CoinText(_kind(words, look), coinSize: 14),
      players: _faces(context, ref, start.snapshot, firstId: first?.userId),
      headline: start.isRematch ? words.rematchNews : words.getReady,
      starts: first == null
          ? ''
          : words.startsFirst(
              room.game,
              isMe: first.userId == me,
              name: first.name,
            ),
      progress: progress,
    );
  }

  /// What it is played for.
  String _kind(AppLocalizations words, MatchLook look) {
    final room = start.room;
    if (room.matchId != null) return room.name;
    if (room.stake > 0) {
      final pot = room.pot > 0
          ? room.pot
          : room.stake * start.snapshot.players.length;
      return [
        words.tablePot(CoinText.amount(pot), look.name),
        if (room.kind != RoomKind.casual) words.titleRanked,
      ].join(' · ');
    }
    return room.kind == RoomKind.casual ? words.friendlyGame : look.name;
  }
}

extension _StartWords on AppLocalizations {
  String startsFirst(
    GameKind game, {
    required bool isMe,
    required String name,
  }) => switch (game) {
    GameKind.carrom => isMe ? youBreak : someoneBreaks(name),
    GameKind.kat => isMe ? youStartLight : someoneStartsLight(name),
    GameKind.ticTacToe => isMe ? youStartX : someoneStartsX(name),
    GameKind.rung => isMe ? youCallRung : someoneCallsRung(name),
    _ => isMe ? youGoFirst : goesFirst(name),
  };
}
