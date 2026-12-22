import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/tables/choose_table.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The coin table picked on a form.
class CoinTableRow extends ConsumerWidget {
  const CoinTableRow({
    required this.game,
    required this.stake,
    this.room,
    this.freeNote,
    this.onPressed,
    super.key,
  });

  final GameKind game;
  final int stake;

  /// The pot of a room that is there already.
  final TablePot? room;

  /// Under the free table. Otherwise that it is for fun.
  final String? freeNote;

  /// Picks another. Null when it can't be changed.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(configProvider);
    final look = config.lookOf(stake);
    final tier = config.tierOf(stake);
    final words = AppLocalizations.of(context);
    final name = stake == 0 ? words.freeTable : look.name;
    final entry = CoinText.amount(stake, isStake: true);
    final detail = switch (room) {
      _ when stake == 0 => freeNote ?? words.friendlyNote,
      final room? => words.entryAndPot(entry, room.of(stake, isShort: true)),
      null => words.entryAndPrize(
        entry,
        TablePot.start(game).of(stake, isShort: true),
      ),
    };
    return PickedRow(
      name: name,
      detail: CoinText(detail, coinSize: 14),
      label: '$name, ${CoinText.plain(detail)}',
      light: Color(look.light),
      dark: Color(look.dark),
      isGrand: tier >= CoinTableArt.grandTier,
      art: CoinTableArt(
        light: Color(look.light),
        dark: Color(look.dark),
        tier: tier,
        isSmall: true,
      ),
      onPressed: onPressed,
    );
  }
}
