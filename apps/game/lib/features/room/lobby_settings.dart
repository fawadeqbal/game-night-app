import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:game_night/features/rules/rules_sheet.dart';
import 'package:game_night/features/tables/choose_table.dart';
import 'package:game_night/features/tables/table_row.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/intl.dart';

/// The rules, who can join and the table, for the host to change and everyone
/// to see. And the way out.
class LobbySettings extends ConsumerStatefulWidget {
  const LobbySettings(this.lobby, {super.key});

  final Lobby lobby;

  @override
  ConsumerState<LobbySettings> createState() => _LobbySettingsState();
}

class _LobbySettingsState extends ConsumerState<LobbySettings> {
  bool _isLeaving = false;

  Lobby get _lobby => widget.lobby;
  Room get _room => _lobby.room;

  RoomSession get _session => ref.read(roomProvider(_room.code).notifier);

  /// Shows [value] at once, and says [done] when the server has it too.
  Future<void> _choose<T>(
    RoomChoice<T> what,
    T value,
    Future<Result<void>> Function(RoomsRepository rooms, String roomId) save, [
    String? done,
  ]) async {
    final toasts = ref.read(toastsProvider.notifier);
    final isSaved = await _session.choose(what, value, save);
    if (isSaved && done != null) toasts.show(done, ToastKind.ok);
  }

  Future<void> _pickTable() async {
    final stake = await chooseTable(
      context,
      game: _room.game,
      stakes: {
        0,
        _room.stake,
        ...ref.read(configProvider).stakesOf(_room.game),
      }.toList()..sort(),
      initial: _room.stake,
      room: _pot,
    );
    if (stake == null || stake == _room.stake || !mounted) return;
    await _choose(
      RoomChoice.stake,
      stake,
      (rooms, id) => rooms.setStake(id, stake),
    );
  }

  TablePot get _pot => TablePot(
    players: _lobby.players.length < 2 ? 2 : _lobby.players.length,
    canGrow: !_lobby.isFull && _room.game.canPotGrow,
  );

  Future<void> _leave({required bool close}) async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    setState(() => _isLeaving = true);
    final result = await _session.leave(close: close);
    if (result case Err(:final failure)) {
      toasts.showFailure(failure);
      if (mounted) setState(() => _isLeaving = false);
    } else {
      toasts.show(close ? words.roomClosed : words.youLeftRoom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final isHost = _lobby.isHost;
    final isGuest = ref.watch(accountProvider)?.isGuest ?? true;
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          ChosenRow.setting(
            picture: const GameIcon(GameIcons.swipeRules),
            title: words.rules,
            detail: words.rulesLine(_room.rules),
            actionLabel: isHost ? words.customize : null,
            onAction: () => unawaited(
              showRulesSheet(
                context,
                rules: _room.rules,
                onSaved: (rules) => unawaited(
                  _choose(
                    RoomChoice.rules,
                    rules,
                    (rooms, id) => rooms.setRules(id, rules),
                    words.rulesSaved,
                  ),
                ),
              ),
            ),
          ),
          LabeledField(
            label: words.whoCanJoin,
            isLarge: true,
            gap: Space.x6,
            child: isHost
                ? SplitChoice(
                    options: {
                      true: (GameIcons.resultGlobe, words.publicRoom),
                      false: (GameIcons.lock, words.inviteOnly),
                    },
                    value: _room.isPublic,
                    onChanged: (isPublic) => unawaited(
                      _choose(
                        RoomChoice.isPublic,
                        isPublic,
                        (rooms, id) => rooms.setPublic(id, public: isPublic),
                        isPublic ? words.nowPublic : words.nowInviteOnly,
                      ),
                    ),
                  )
                : IconNote(
                    icon: GameIcon(
                      _room.isPublic ? GameIcons.resultGlobe : GameIcons.lock,
                    ),
                    text: _room.isPublic ? words.publicRoom : words.inviteOnly,
                  ),
          ),
          if (isHost && !isGuest && !_lobby.hasBots)
            LabeledField(
              label: words.tableLabel,
              isLarge: true,
              child: CoinTableRow(
                game: _room.game,
                stake: _room.stake,
                room: _pot,
                onPressed: () => unawaited(_pickTable()),
              ),
            ),
          if (_room.stake == 0)
            IconNote(text: words.freeTableNote)
          else
            IconNote(
              icon: const CoinIcon(size: 20),
              text: words.potNote(
                _number(_room.stake),
                _number(_lobby.potOf(_room.stake)),
              ),
            ),
          if (isHost && _lobby.players.length > 1)
            ConfirmButton(
              label: words.leaveRoom,
              confirmLabel: words.tapAgainHand,
              kind: GameButtonKind.secondary,
              onConfirmed: () => unawaited(_leave(close: false)),
            ),
          ConfirmButton(
            label: isHost ? words.closeRoom : words.leaveRoom,
            confirmLabel: isHost ? words.tapAgainClose : words.tapAgainLeave,
            busyLabel: _isLeaving ? words.oneMoment : null,
            onConfirmed: () => unawaited(_leave(close: isHost)),
          ),
        ],
      ),
    );
  }

  static String _number(int coins) =>
      NumberFormat.decimalPattern().format(coins);
}
