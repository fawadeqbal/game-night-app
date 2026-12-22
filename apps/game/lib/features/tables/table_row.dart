import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The coin table picked on a form.
class CoinTableRow extends ConsumerWidget {
  const CoinTableRow({
    required this.game,
    required this.stake,
    this.onPressed,
    super.key,
  });

  final GameKind game;
  final int stake;

  /// Picks another. Null when it can't be changed.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(configProvider);
    final look = config.lookOf(stake);
    final tier = config.tierOf(stake);
    final detail = AppLocalizations.of(context).entryAndPrize(
      CoinText.amount(stake, isStake: true),
      CoinText.amount(stake * 2, canGrow: game.canPotGrow, isStake: true),
    );
    return PickedRow(
      name: look.name,
      detail: CoinText(detail, coinSize: 14),
      label: '${look.name}, ${CoinText.plain(detail)}',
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
