import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/bump/bump.dart';
import 'package:game_night/features/new_room/new_room.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Two friends whose phones met, and what they want to play.
class BumpSheet extends ConsumerStatefulWidget {
  const BumpSheet({super.key});

  @override
  ConsumerState<BumpSheet> createState() => _BumpSheetState();
}

class _BumpSheetState extends ConsumerState<BumpSheet> {
  GameKind? _chosen;

  /// What it shows while it goes away.
  late BumpMeeting _meeting = ref.read(bumpProvider)!;

  void _onChange(BumpMeeting? before, BumpMeeting? now) {
    if (now == null) return Navigator.of(context).pop();
    setState(() {
      // What the friend asks for comes first.
      if (now.wanted != before?.wanted) _chosen = now.wanted;
      _meeting = now;
    });
  }

  void _play(GameKind game) {
    final words = AppLocalizations.of(context);
    final me = ref.read(accountProvider)?.name ?? '';
    unawaited(
      ref
          .read(bumpProvider.notifier)
          .play(game, tableName: words.roomNameOf(me)),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<BumpMeeting?>(bumpProvider, _onChange);
    final words = AppLocalizations.of(context);
    final friend = _meeting.friend;
    final me = ref.watch(accountProvider);
    final close = ref.read(bumpProvider.notifier).close;
    final games = [
      for (final game in ref.watch(configProvider).gamesFor(PlayMode.room))
        if (playGames.containsKey(game) && game.isNearby) game,
    ];
    final game =
        [
          _chosen,
          _meeting.wanted,
          ref.watch(newRoomProvider).game,
        ].nonNulls.where(games.contains).firstOrNull ??
        games.firstOrNull;
    return GameSheet(
      title: words.bumpMet(friend.name),
      onClose: close,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          _Faces(
            key: ValueKey(_meeting.phone),
            mine: PlayerAvatar(
              userId: me?.id ?? '',
              name: me?.name ?? '',
              size: _Faces.size,
            ),
            theirs: PlayerAvatar(
              userId: friend.userId,
              name: friend.name,
              size: _Faces.size,
            ),
          ),
          Semantics(
            liveRegion: true,
            child: Lead(switch (_meeting.step) {
              BumpStep.choosing => switch (_meeting.wanted) {
                final wanted? => words.bumpWants(
                  words.gameName(wanted),
                  friend.name,
                ),
                null => words.bumpPick,
              },
              BumpStep.waiting => words.bumpWaiting(friend.name),
              BumpStep.opening => words.bumpOpening,
              BumpStep.refused => words.bumpSaidNo(friend.name),
              BumpStep.lost => words.bumpLost(friend.name),
            }),
          ),
          if (_meeting.step == BumpStep.choosing && game != null) ...[
            ChoiceField(
              label: words.bumpGame,
              value: game,
              options: {for (final game in games) game: words.gameName(game)},
              onChanged: (game) => setState(() => _chosen = game),
            ),
            GameButton(
              label: words.bumpPlay(words.gameName(game)),
              kind: GameButtonKind.gold,
              onPressed: () => _play(game),
            ),
          ],
          if (_meeting.step case BumpStep.waiting || BumpStep.opening)
            const Center(child: RollingDie()),
          GameButton(
            label: switch (_meeting.step) {
              BumpStep.choosing => words.notNow,
              BumpStep.waiting || BumpStep.opening => words.cancel,
              BumpStep.refused || BumpStep.lost => words.done,
            },
            kind: GameButtonKind.soft,
            onPressed: close,
          ),
        ],
      ),
    );
  }
}

/// Both players come in from the sides and touch, as their phones did.
class _Faces extends StatefulWidget {
  const _Faces({required this.mine, required this.theirs, super.key});

  final Widget mine;
  final Widget theirs;

  static const double size = 76;

  @override
  State<_Faces> createState() => _FacesState();
}

class _FacesState extends State<_Faces> with SingleTickerProviderStateMixin {
  /// How far each comes, in its own width.
  static const _way = 2.4;

  late final _in = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_in.isDismissed) {
      unawaited(_in.animateTo(1, duration: Motion.of(context).meet));
    }
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final come = CurvedAnimation(parent: _in, curve: Curves.easeOutBack);
    Widget from(double side, Widget face) => SlideTransition(
      textDirection: Directionality.of(context),
      position: Tween(
        begin: Offset(side * _way, 0),
        end: Offset.zero,
      ).animate(come),
      child: face,
    );
    return ExcludeSemantics(
      child: ClipRect(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.x8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [from(-1, widget.mine), from(1, widget.theirs)],
          ),
        ),
      ),
    );
  }
}
