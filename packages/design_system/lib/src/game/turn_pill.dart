import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/turn_color.dart';
import 'package:gn_design_system/src/tokens/breakpoints.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

/// `.turn.mine`: it is your turn.
class YourTurnPill extends StatelessWidget {
  const YourTurnPill(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final turn = TurnTint.of(context);
    final isShort = MediaQuery.sizeOf(context).height <= Breakpoints.short;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isShort ? 14 : 16,
        vertical: isShort ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: turn?.color ?? c.accent,
        borderRadius: BorderRadius.circular(99),
        boxShadow: turn?.along,
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GameType.display(
          isShort ? FontSizes.base : FontSizes.titleL,
          letterSpacing: .02,
        ).copyWith(color: turn?.ink ?? c.accentInk, height: 1.5),
      ),
    );
  }
}

/// `.turn` and `.wait`: what another player is doing.
class PlayerPill extends StatelessWidget {
  const PlayerPill(this.text, {required this.avatar, super.key});

  final String text;

  /// 28 px.
  final Widget avatar;

  static const double avatarSize = 28;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(5, 5, 14, 5),
    decoration: BoxDecoration(
      color: const Color(0x4D000000),
      borderRadius: BorderRadius.circular(99),
    ),
    foregroundDecoration: switch (TurnTint.of(context)) {
      final turn? => BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: turn.light,
          width: 2,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
      null => null,
    },
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        ExcludeSemantics(child: avatar),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GameType.body(
              FontSizes.body,
              weight: GameFonts.extraBold,
            ).copyWith(color: GameColors.onFelt),
          ),
        ),
      ],
    ),
  );
}

/// [text] with what is between two asterisks in [marked].
TextSpan markedText(String text, TextStyle marked) => TextSpan(
  children: [
    for (final (at, part) in text.split('*').indexed)
      TextSpan(text: part, style: at.isOdd ? marked : null),
  ],
);

enum GoalTone {
  plain,

  /// A score out of reach: the number is red.
  hard,

  /// A super over: the whole pill is gold.
  extra,
}

/// `.need`: what the player has to do, under the table. Text between two
/// asterisks is a number that matters.
class GoalPill extends StatelessWidget {
  const GoalPill(this.text, {this.tone = GoalTone.plain, super.key});

  final String text;
  final GoalTone tone;

  static const _fill = Color(0xB3120C08);
  static const _hard = Color(0xFFFFB3A8);

  @override
  Widget build(BuildContext context) {
    final isExtra = tone == GoalTone.extra;
    final ink = isExtra ? GameColors.goldInk : GameColors.onFelt;
    final number = GameType.display(FontSizes.titleL, letterSpacing: 0)
        .copyWith(
          height: 1,
          color: switch (tone) {
            GoalTone.plain => GameColors.gold,
            GoalTone.hard => _hard,
            GoalTone.extra => GameColors.goldInk,
          },
        );
    return Semantics(
      liveRegion: true,
      label: text.replaceAll('*', ''),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 32),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: isExtra ? GameColors.gold : _fill,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [cssShadow(0, 6, 16, const Color(0x4D000000))],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text.rich(
            markedText(text, number),
            style: GameType.body(
              FontSizes.body,
              weight: GameFonts.extraBold,
              height: 24 / 14,
            ).copyWith(color: ink),
          ),
        ),
      ),
    );
  }
}

/// How one of a player's rolls went.
enum RollDot { left, now, done, cancelled }

/// `.prog`: a dot for every roll a player has.
class RollDots extends StatelessWidget {
  const RollDots(this.dots, {super.key});

  final List<RollDot> dots;

  static const double _size = 10;
  static const _left = Color(0x33FFFFFF);
  static const _halo = Color(0x4DFFFFFF);
  static const _cancelled = Color(0xFF2A0A10);
  static const _cancelledEdge = Color(0xFFFF7A6B);

  static const double _gap = 5;

  /// In a row. More would push the button out of the middle.
  static const _inRow = 5;

  /// Two rows fit in the bar. With more rolls, the ten that the one that is on
  /// belongs to are drawn.
  static const _most = 2 * _inRow;

  @override
  Widget build(BuildContext context) {
    final at = dots.indexOf(RollDot.now);
    final from = at < 0
        ? (dots.length - 1) ~/ _most * _most
        : at ~/ _most * _most;
    final done = TurnTint.of(context)?.light ?? GameColors.gold;
    return ExcludeSemantics(
      child: SizedBox(
        width: _inRow * _size + (_inRow - 1) * _gap,
        child: Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final dot in dots.skip(from).take(_most))
              Container(
                width: _size,
                height: _size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: switch (dot) {
                    RollDot.left => _left,
                    RollDot.now => GameColors.onFelt,
                    RollDot.done => done,
                    RollDot.cancelled => _cancelled,
                  },
                  border: dot == RollDot.cancelled
                      ? Border.all(color: _cancelledEdge, width: 2)
                      : null,
                  boxShadow: dot == RollDot.now
                      ? [cssShadow(0, 0, 0, _halo, spread: 3)]
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
