import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/instant.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/room/room_invite.dart';
import 'package:game_night/features/room/room_line.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Who is in the room, in a list or in their teams. The host can take players
/// out, move them between teams and add bots.
class LobbyPlayers extends ConsumerStatefulWidget {
  const LobbyPlayers(this.lobby, {super.key});

  final Lobby lobby;

  @override
  ConsumerState<LobbyPlayers> createState() => _LobbyPlayersState();
}

class _LobbyPlayersState extends ConsumerState<LobbyPlayers> {
  /// Picked up by the host, to be put in another place.
  String? _picked;
  bool _isAdding = false;

  Lobby get _lobby => widget.lobby;

  RoomSession get _session => ref.read(roomProvider(_lobby.room.code).notifier);

  Future<void> _ask(Future<Object?> Function() action) async {
    setState(() => _isAdding = true);
    await action();
    if (mounted) setState(() => _isAdding = false);
  }

  Future<void> _addBot() => _ask(() async {
    final result = await _session.ask((rooms, id) => rooms.addBot(id));
    if (result.failureOrNull case final failure? when mounted) {
      ref.read(toastsProvider.notifier).showFailure(failure);
    }
    return null;
  });

  Future<void> _remove(RoomPlayer player) async {
    final isBot = _lobby.bots.isBot(player.userId);
    if (!isBot && !await _askRemove(context, player.name)) return;
    if (!mounted) return;
    final instant = instantProvider.of((
      _lobby.room.code,
      RoomChoice.removed,
    ), const <String>{});
    await _session.choose(
      RoomChoice.removed,
      {...ref.read(instant), player.userId},
      (rooms, id) => isBot
          ? rooms.removeBot(id, player.userId)
          : rooms.kick(id, player.userId),
    );
  }

  void _moveTo(int place) {
    final who = _picked ?? _lobby.userId;
    setState(() => _picked = null);
    unawaited(
      _session.choose(
        RoomChoice.seats,
        _lobby.seatsWith(who, place),
        (rooms, id) => rooms.takeSeat(
          id,
          place,
          userId: who == _lobby.userId ? null : who,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final lobby = _lobby;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(
          words.rulePlayers,
          words.playersOf('${lobby.players.length}', '${lobby.places}'),
        ),
        if (lobby.room.hasTeams)
          ..._teams(words)
        else
          Column(
            spacing: Space.x8,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final player in lobby.players) _row(words, player),
              if (lobby.players.length < 2)
                EmptyRow(words.waitingForFriends, trailing: _inviteDot(words)),
            ],
          ),
        if (lobby.canAddBot) ...[
          const SizedBox(height: Space.x8),
          GameButton(
            label: words.addBot,
            kind: GameButtonKind.secondary,
            fullWidth: true,
            icon: const GameIcon(GameIcons.bot),
            iconSize: 20,
            onPressed: _isAdding ? null : () => unawaited(_addBot()),
          ),
        ],
        if (lobby.hasBots) ...[
          const SizedBox(height: Space.x8),
          SmallNote(words.botsNote),
          if (lobby.isHost) SmallNote(words.botsNoCoins),
        ],
      ],
    );
  }

  String _nameOf(AppLocalizations words, RoomPlayer player) =>
      player.userId == _lobby.userId ? words.nameYou(player.name) : player.name;

  bool _isHost(RoomPlayer player) => player.userId == _lobby.room.hostId;

  Widget _row(AppLocalizations words, RoomPlayer player) => PlayerRow(
    key: ValueKey(player.userId),
    avatar: PlayerAvatar(
      userId: player.userId,
      name: player.name,
      seat: player.seat,
    ),
    name: _nameOf(words, player),
    tag: _lobby.bots.isBot(player.userId) ? words.bot : null,
    trailing: _isHost(player)
        ? GoldPill(words.host)
        : _lobby.isHost
        ? _removeButton(words, player)
        : null,
  );

  Widget _removeButton(AppLocalizations words, RoomPlayer player) =>
      RemoveButton(
        label: words.removePlayer(player.name),
        onPressed: () => unawaited(_remove(player)),
      );

  /// On every empty seat. [partnerAt] is a seat in this player's own team.
  Widget? _inviteDot(AppLocalizations words, {int? partnerAt}) =>
      ref.watch(roomLineProvider(_lobby.room.code)).isNearby
      ? null
      : InviteDot(
          label: partnerAt == null
              ? words.inviteEmptySeat
              : words.invitePartner,
          onPressed: () => unawaited(
            inviteOnWhatsApp(context, ref, _lobby.room, partnerAt: partnerAt),
          ),
        );

  List<Widget> _teams(AppLocalizations words) {
    final lobby = _lobby;
    final mine = lobby.placeOf(lobby.userId) % 2;
    String title(int team) =>
        team == mine ? words.yourTeam : words.teamNumber('${team + 1}');
    return [
      TeamTable(
        titles: (title(0), title(1)),
        places: [
          for (final (place, player) in lobby.seats.indexed)
            player == null
                ? TeamPlace.free(
                    _picked != null
                        ? words.moveHere
                        : place % 2 == mine
                        ? words.freePlace
                        : words.sitHere,
                    onTap: () => _moveTo(place),
                    corner: _picked == null
                        ? _inviteDot(
                            words,
                            partnerAt: place % 2 == mine ? place : null,
                          )
                        : null,
                  )
                : _place(words, place, player),
        ],
      ),
      const SizedBox(height: Space.x10),
      Row(
        spacing: Space.x10,
        children: [
          Expanded(
            child: SmallNote(
              _picked != null
                  ? words.teamsPick
                  : lobby.isHost
                  ? words.teamsHostNote
                  : words.teamsNote,
            ),
          ),
          if (lobby.isHost && lobby.players.length > 2)
            GameButton(
              label: words.shuffle,
              kind: GameButtonKind.secondary,
              icon: const GameIcon(GameIcons.replayAgain),
              iconSize: 18,
              onPressed: _isAdding
                  ? null
                  : () => unawaited(
                      _ask(
                        () =>
                            _session.ask((rooms, id) => rooms.shuffleTeams(id)),
                      ),
                    ),
            ),
        ],
      ),
    ];
  }

  TeamPlace _place(AppLocalizations words, int place, RoomPlayer player) {
    final isPicked = _picked == player.userId;
    final canMove = _lobby.isHost;
    final isMe = player.userId == _lobby.userId;
    return TeamPlace.taken(
      avatar: PlayerAvatar(
        userId: player.userId,
        name: player.name,
        seat: player.seat,
      ),
      name: _nameOf(words, player),
      note: _isHost(player) ? words.host : null,
      isChosen: isPicked,
      label: !canMove
          ? _nameOf(words, player)
          : _picked != null && !isPicked
          ? words.swapWith(player.name)
          : words.movePlayer(player.name),
      onTap: !canMove
          ? null
          : _picked != null && !isPicked
          ? () => _moveTo(place)
          : () => setState(() => _picked = isPicked ? null : player.userId),
      corner: canMove && !isMe ? _removeButton(words, player) : null,
    );
  }
}

/// `h3` with a number after it.
class _Heading extends StatelessWidget {
  const _Heading(this.text, this.count);

  final String text;
  final String count;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    spacing: Space.x6,
    children: [
      Flexible(child: SectionTitle(text)),
      Text(
        count,
        style: GameType.body(
          FontSizes.base,
          weight: GameFonts.extraBold,
        ).copyWith(color: GameColors.of(context).muted),
      ),
    ],
  );
}

Future<bool> _askRemove(BuildContext context, String name) async =>
    await showGameSheet<bool>(
      context,
      builder: (context) {
        final words = AppLocalizations.of(context);
        void answer({required bool remove}) =>
            Navigator.of(context).pop(remove);
        return GameSheet(
          title: words.removePlayerAsk(name),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Lead(words.removePlayerBody),
              Row(
                spacing: Space.x10,
                children: [
                  Expanded(
                    child: GameButton(
                      label: words.keepThem,
                      kind: GameButtonKind.soft,
                      onPressed: () => answer(remove: false),
                    ),
                  ),
                  Expanded(
                    child: GameButton(
                      label: words.remove,
                      kind: GameButtonKind.danger,
                      onPressed: () => answer(remove: true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ) ??
    false;
