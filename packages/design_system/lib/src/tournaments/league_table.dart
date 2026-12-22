import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/match/versus_badge.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// What stands over the numbers of a [LeagueTable].
typedef LeagueHeads = ({
  String player,
  String played,
  String won,
  String drawn,
  String lost,
  String difference,
  String points,
});

/// One player in a [LeagueTable].
@immutable
class LeagueLine {
  const LeagueLine({
    required this.avatar,
    required this.name,
    required this.played,
    required this.won,
    required this.drawn,
    required this.lost,
    required this.difference,
    required this.points,
    required this.spoken,
    this.tag,
    this.isMe = false,
    this.isChampion = false,
    this.onOpen,
  });

  /// [LeagueTable.avatar] wide.
  final Widget avatar;
  final String name;

  /// Their club.
  final String? tag;
  final int played;
  final int won;
  final int drawn;
  final int lost;
  final int difference;
  final int points;

  /// The numbers read out, with what they are.
  final String spoken;
  final bool isMe;
  final bool isChampion;

  /// Shows who they are.
  final VoidCallback? onOpen;

  String get _difference => difference > 0 ? '+$difference' : '$difference';
}

/// `.ltab`: the table when everyone plays everyone. With large text only the
/// numbers that decide are left.
class LeagueTable extends StatelessWidget {
  const LeagueTable({required this.heads, required this.lines, super.key});

  final LeagueHeads heads;
  final List<LeagueLine> lines;

  static const double avatar = 28;
  static const double _place = 22;
  static const double _number = 24;
  static const double _wide = 38;
  static const double _height = 48;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final head = GameType.body(
      FontSizes.label,
      weight: GameFonts.black,
    ).copyWith(color: c.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: _row(
            context,
            place: Text('#', style: head),
            player: Text(
              heads.player,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: head,
            ),
            numbers: [
              heads.played,
              heads.won,
              heads.drawn,
              heads.lost,
              heads.difference,
              heads.points,
            ],
            style: head,
            last: head,
          ),
        ),
        for (final (at, line) in lines.indexed) _line(context, at + 1, line),
      ],
    );
  }

  Widget _line(BuildContext context, int place, LeagueLine line) {
    final c = GameColors.of(context);
    final ink = line.isChampion ? GameColors.goldInk : c.ink;
    final number = GameType.body(
      FontSizes.body,
      weight: GameFonts.bold,
    ).copyWith(color: ink);
    final strong = number.copyWith(fontWeight: GameFonts.black);
    final spoken = '$place. ${line.name}. ${line.spoken}';
    final row = DecoratedBox(
      decoration: BoxDecoration(
        color: line.isChampion
            ? GameColors.gold
            : line.isMe
            ? c.accent.withValues(alpha: .16)
            : null,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _height),
        child: _row(
          context,
          place: Text('$place', style: strong),
          player: Row(
            spacing: Space.x8,
            children: [
              if (!isLargeText(context)) line.avatar,
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: line.name,
                    children: [
                      if (line.tag case final tag?)
                        TextSpan(
                          text: '  $tag',
                          style: TextStyle(
                            color: line.isChampion ? ink : c.muted,
                            fontSize: FontSizes.small,
                          ),
                        ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: strong,
                ),
              ),
            ],
          ),
          numbers: [
            '${line.played}',
            '${line.won}',
            '${line.drawn}',
            '${line.lost}',
            line._difference,
            '${line.points}',
          ],
          style: number,
          last: strong.copyWith(fontSize: FontSizes.base),
        ),
      ),
    );
    return line.onOpen == null
        ? Semantics(
            container: true,
            label: spoken,
            excludeSemantics: true,
            child: row,
          )
        : Pressable(
            onTap: line.onOpen,
            label: spoken,
            builder: (context, {required pressed}) => row,
          );
  }

  Widget _row(
    BuildContext context, {
    required Widget place,
    required Widget player,
    required List<String> numbers,
    required TextStyle style,
    required TextStyle last,
  }) {
    final isLarge = isLargeText(context);
    final scale = MediaQuery.textScalerOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x4,
        vertical: Space.x6,
      ),
      child: Row(
        children: [
          SizedBox(width: scale.scale(_place), child: place),
          Expanded(child: player),
          for (final (at, number) in numbers.indexed)
            if (!isLarge || at > 3)
              SizedBox(
                width: scale.scale(at > 3 ? _wide : _number),
                child: Text(
                  number,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  textDirection: at == 4 ? TextDirection.ltr : null,
                  style: at == numbers.length - 1 ? last : style,
                ),
              ),
        ],
      ),
    );
  }
}

/// `.clubvs`: how two clubs stand, against each other.
class ClubScore extends StatelessWidget {
  const ClubScore({required this.first, required this.second, super.key});

  final (String name, int points) first;
  final (String name, int points) second;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    Widget side((String, int) club) => Expanded(
      child: MergeSemantics(
        child: Column(
          children: [
            Text(
              club.$1,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GameType.body(
                FontSizes.base,
                weight: GameFonts.black,
              ).copyWith(color: c.ink),
            ),
            Text(
              '${club.$2}',
              style: GameType.display(
                FontSizes.h1L,
                letterSpacing: 0,
              ).copyWith(color: c.ink),
            ),
          ],
        ),
      ),
    );
    return Row(
      spacing: Space.x10,
      children: [side(first), const VersusBadge(), side(second)],
    );
  }
}
