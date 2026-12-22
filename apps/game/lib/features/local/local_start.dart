import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/local/local_session.dart';
import 'package:game_night/features/local/local_setup.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/local/local_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_domain/gn_domain.dart';

/// What the player at [seat] is called until a name is typed.
String localPlayerName(AppLocalizations words, Account? account, int seat) =>
    (seat == 0 ? account?.name : null) ?? words.playerNumber('${seat + 1}');

/// Sits everyone down as set up last, and opens the board, [isInstead] of the
/// screen that is on.
void startLocalGame(
  BuildContext context,
  WidgetRef ref,
  LocalMode mode,
  GameRules rules, {
  bool isInstead = false,
}) {
  final words = AppLocalizations.of(context);
  final setup = ref.read(localSetupProvider);
  final account = ref.read(accountProvider);
  final (:least, :most) = LocalTable.seatsOf(rules);
  String nameOf(int seat) {
    final typed = setup.names[seat]?.trim() ?? '';
    return typed.isEmpty ? localPlayerName(words, account, seat) : typed;
  }

  final me = RoomPlayer(
    userId: account?.id ?? 'friend:1',
    name: mode == LocalMode.onePhone
        ? nameOf(0)
        : localPlayerName(words, account, 0),
    seat: 0,
  );
  final others = switch (mode) {
    LocalMode.computer => LocalTable.bots(
      (setup.computers + 1).clamp(least, most) - 1,
      ref.read(chanceProvider),
    ),
    LocalMode.onePhone => [
      for (var seat = 1; seat < setup.friends.clamp(least, most); seat++)
        LocalTable.friend(seat, nameOf(seat)),
    ],
  };
  ref
      .read(localTableProvider.notifier)
      .sitDown(
        LocalTable(
          mode: mode,
          rules: rules,
          players: [me, ...others],
          level: setup.level,
        ),
      );
  final navigation = AppNavigation.of(context);
  final location = mode.screen.location(LocalModeLook.game);
  isInstead ? navigation.replace(location) : navigation.open(location);
}
