import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/player_looks.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/features/results/results_session.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

Color seatColorOf(OutcomePlayer player) => PlayerAvatar.seatColor(player.seat);

ImageProvider? photoOf(WidgetRef ref, OutcomePlayer player) =>
    ref.watch(playerPhotoProvider(player.userId));

AvatarFrame frameOf(WidgetRef ref, OutcomePlayer player) =>
    ref.watch(playerFrameProvider(player.userId));

/// The banner of a finished game, whatever game it was.
class GameHero extends ConsumerStatefulWidget {
  const GameHero(this.result, {this.said, super.key});

  final GameResult result;

  /// What it came to in a tournament, in place of the game's own words.
  final ResultSaid? said;

  @override
  ConsumerState<GameHero> createState() => _GameHeroState();
}

class _GameHeroState extends ConsumerState<GameHero> {
  bool _showsRules = false;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final result = widget.result;
    final GameResult(:room, :outcome, :pot) = result;
    final (:tone, :headline, :why) = widget.said ?? words.saidOf(result);
    return ResultHero(
      enter: result.isNew,
      tone: tone,
      headline: headline,
      subline: why.isEmpty ? null : why,
      gameName: words.gameName(room.game),
      gameArt: GameArt(room.game.look),
      place: _placeOf(result, words),
      tag: _tagOf(result, words),
      players: [
        for (final side in outcome.sides)
          standOf(
            ref,
            words,
            room.game,
            side,
            me: outcome.mine,
            gone: result.gone,
            rules: room.rules,
          ),
      ],
      chips: [
        if (result.minutes case final minutes?)
          ResultChip(
            label: words.minutesShort('$minutes'),
            icon: const GameIcon(GameIcons.scoreClock),
          ),
        if (room.kind == RoomKind.casual && result.local == null)
          ResultChip(
            label: room.code,
            icon: const GameIcon(GameIcons.scoreHash),
          ),
        ResultChip(
          label: words.rules,
          icon: const GameIcon(GameIcons.scoreInfo),
          selected: _showsRules,
          onPressed: () => setState(() => _showsRules = !_showsRules),
        ),
      ],
      footer: _showsRules || pot != null
          ? Column(
              spacing: Space.x10,
              children: [
                if (_showsRules) FeltNote(words.rulesLine(room.rules)),
                if (pot != null)
                  _Pot(
                    pot,
                    isBack: result.isPotBack,
                    me: ref.watch(accountProvider)?.name,
                  ),
              ],
            )
          : null,
    );
  }
}

String _placeOf(GameResult result, AppLocalizations words) {
  final GameResult(:room, :local, :snapshot) = result;
  final count = snapshot.players.length;
  final place = switch (local) {
    LocalMode.computer => words.computerCount(count - 1),
    LocalMode.onePhone => words.playersOnOnePhone('$count'),
    null => room.name,
  };
  return room.round > 1 ? words.gameOfRoom('${room.round}', place) : place;
}

ResultTag _tagOf(GameResult result, AppLocalizations words) {
  if (result.local case final local?) {
    return local == LocalMode.computer
        ? ResultTag(label: words.practice, icon: const GameIcon(GameIcons.bot))
        : ResultTag(
            label: words.onePhone,
            icon: const GameIcon(GameIcons.table),
          );
  }
  final (label, icon, isGold) = switch (result.room) {
    Room(matchId: _?) => (words.titleTournament, GameIcons.trophy, true),
    Room(kind: RoomKind.ranked) => (words.titleRanked, GameIcons.medal, true),
    Room(kind: RoomKind.quick) => (words.titleQuick, GameIcons.bolt, false),
    Room(isPublic: true) => (words.kindPublic, GameIcons.resultGlobe, false),
    _ => (words.kindFriends, GameIcons.resultLobby, false),
  };
  return ResultTag(label: label, icon: GameIcon(icon), gold: isGold);
}

/// One side on the podium. [gone] have left the room since.
PodiumPlayer standOf(
  WidgetRef ref,
  AppLocalizations words,
  GameKind game,
  OutcomeSide side, {
  OutcomeSide? me,
  Set<String> gone = const {},
  GameRules? rules,
}) {
  final first = side.players.first;
  final partner = side.players.length > 1 ? side.players[1] : null;
  final hasGone = side.players.every((p) => gone.contains(p.userId));
  return PodiumPlayer(
    name: first.name,
    color: seatColorOf(first),
    image: photoOf(ref, first),
    frame: frameOf(ref, first),
    partner: partner == null
        ? null
        : PlayerFace(
            name: partner.name,
            color: seatColorOf(partner),
            image: photoOf(ref, partner),
            frame: frameOf(ref, partner),
          ),
    teamName: partner == null ? null : words.sideName(side),
    place: side.place,
    placeLabel: side.hasLeft ? '–' : words.place(side.place),
    score: game.scoreText(side.score),
    unit: side.hasLeft
        ? words.unitLeft
        : hasGone
        ? words.unitGone
        : words.unitOf(game, rules),
    me: side == me,
    left: hasGone,
    forfeit: side.hasLeft,
  );
}

/// Where the pot of a table went.
class _Pot extends StatelessWidget {
  const _Pot(this.pot, {required this.isBack, this.me});

  final PotResult pot;

  /// Everyone got their own entry back.
  final bool isBack;
  final String? me;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final isMine = pot.names.contains(me);
    final isSplit = pot.names.length > 1;
    return PotNote(
      isMine: isMine,
      coins: isMine && isSplit ? pot.each : pot.pot,
      label: switch ((isMine, isSplit)) {
        (true, false) => words.potIsMine,
        (true, true) => isBack ? words.potIsBack : words.potIsShared,
        (false, false) => words.potWentTo(words.listed(pot.names)),
        (false, true) => words.potWasSplit(words.listed(pot.names)),
      },
    );
  }
}
