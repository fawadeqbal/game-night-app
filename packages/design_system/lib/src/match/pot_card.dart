import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/match/coin_flights.dart';
import 'package:gn_design_system/src/match/coin_pile.dart';
import 'package:gn_design_system/src/match/lit_card.dart';
import 'package:gn_design_system/src/match/match_face.dart';
import 'package:gn_design_system/src/results/celebration_art.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/coin_text.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';
import 'package:material_ui/material_ui.dart';

/// `.ptcard`: everyone's entry goes into the pot, coin by coin.
class PotCard extends StatefulWidget {
  const PotCard({
    required this.colors,
    required this.title,
    required this.tier,
    required this.pot,
    required this.entry,
    required this.players,
    required this.potLabel,
    required this.winnerLabel,
    required this.progress,
    required this.time,
    this.isGrand = false,
    super.key,
  });

  final StepColors colors;

  /// The table's name.
  final String title;

  /// Of the table, for the size of its pile.
  final int tier;
  final int pot;
  final int entry;

  /// Who put it in. The card writes their entry under each of them.
  final List<MatchFace> players;

  /// "in the pot"
  final String potLabel;

  /// "Winner takes"
  final String winnerLabel;

  /// Runs through [time]. At its end, or with reduced motion, all is in.
  final Animation<double> progress;
  final Duration time;
  final bool isGrand;

  static const _coins = 4;
  static const _pause = Duration(milliseconds: 380);

  @override
  State<PotCard> createState() => _PotCardState();
}

class _PotCardState extends State<PotCard> {
  final _pile = GlobalKey();
  late final List<GlobalKey> _entries = [
    for (final _ in widget.players) GlobalKey(),
  ];
  late final List<CoinFlight> _flights = CoinFlight.waves(
    _entries,
    _pile,
    coins: PotCard._coins,
    start: PotCard._pause,
  );

  Duration get _now => MediaQuery.disableAnimationsOf(context)
      ? widget.time
      : widget.time * widget.progress.value;

  @override
  Widget build(BuildContext context) => CoinFlights(
    animation: widget.progress,
    time: widget.time,
    flights: MediaQuery.disableAnimationsOf(context) ? const [] : _flights,
    child: LitCard(
      colors: widget.colors,
      isGrand: widget.isGrand,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x14,
        children: [
          LitTitle(widget.title),
          _pot(),
          MatchFaces([
            for (final (i, player) in widget.players.indexed)
              player.withNote(_entry(i)),
          ]),
          CoinText(
            '${widget.winnerLabel} ${CoinText.amount(widget.pot)}',
            style: GameType.body(FontSizes.titleL, weight: GameFonts.black),
          ),
        ],
      ),
    ),
  );

  Widget _pot() => Semantics(
    label: '${formatShort(widget.pot)} ${widget.potLabel}',
    excludeSemantics: true,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: widget.progress,
          builder: (context, child) =>
              Transform.scale(scale: _bump(), child: child),
          child: MomentGlow(
            key: _pile,
            child: CoinPile(tier: widget.tier, width: 104),
          ),
        ),
        AnimatedBuilder(
          animation: widget.progress,
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Space.x6,
            children: [
              const CoinIcon(size: 30),
              Text(
                formatShort(
                  widget.pot *
                      CoinFlight.landed(_flights, _now) ~/
                      _flights.length,
                ),
                style: GameType.display(38).copyWith(color: LitTitle.gold),
              ),
            ],
          ),
        ),
        Text(widget.potLabel),
      ],
    ),
  );

  /// The pile jumps a little as each coin lands on it.
  double _bump() {
    const jump = Duration(milliseconds: 160);
    final now = _now;
    var since = jump;
    for (final flight in _flights) {
      final ago = now - flight.end;
      if (!ago.isNegative && ago < since) since = ago;
    }
    return 1 + .08 * (1 - since.inMicroseconds / jump.inMicroseconds);
  }

  /// `.ptp i`: a player's coins, until they fly off.
  Widget _entry(int i) => AnimatedBuilder(
    key: _entries[i],
    animation: widget.progress,
    builder: (context, child) => Opacity(
      opacity: _now < _flights[i * PotCard._coins].start ? 1 : .35,
      child: child,
    ),
    child: DecoratedBox(
      decoration: const ShapeDecoration(
        shape: StadiumBorder(),
        color: Color(0x47000000),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
        child: CoinText(
          CoinText.amount(widget.entry, isStake: true),
          style: GameType.body(
            FontSizes.label,
            weight: GameFonts.black,
          ).copyWith(color: GameColors.onFelt),
        ),
      ),
    ),
  );
}
