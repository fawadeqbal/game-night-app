import 'dart:math' as math;

import 'package:gn_design_system/src/board/page_backdrop.dart';
import 'package:gn_design_system/src/brand/title_mark.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/screen_bar.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// How much of the picture there is room for.
enum _Room {
  /// A small phone with its keyboard up: only the sheet.
  none(logo: 0, least: 12, die: 0),

  /// The keyboard is up, or the phone is on its side: the name on one line.
  little(logo: 34, least: 54, die: 0),

  /// A small phone, or one whose browser takes its share.
  some(logo: 44, least: 130, die: 34),
  plenty(logo: 58, least: 220, die: 46);

  const _Room({required this.logo, required this.least, required this.die});

  factory _Room.of(double height) => height < 350
      ? none
      : height < 520
      ? little
      : height < 600
      ? some
      : plenty;

  final double logo;

  /// Of the picture. Under this the page scrolls.
  final double least;
  final double die;
}

/// The first page: the game's name over its boards, and a sheet to sign in
/// on. The picture takes the height that the sheet leaves, so that the page
/// fits the screen, with the keyboard open too. With very large text it
/// scrolls.
class SignInPage extends StatelessWidget {
  const SignInPage({
    required this.line,
    required this.credit,
    required this.child,
    super.key,
  });

  /// Under the name.
  final String line;

  /// Who made it.
  final String credit;

  /// On the sheet.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: PageBackdrop(
        child: LayoutBuilder(
          builder: (context, box) {
            final room = _Room.of(box.maxHeight - inset);
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: inset + room.least,
                          ),
                          child: room == _Room.none
                              ? const SizedBox.shrink()
                              : _Picture(room: room, inset: inset, line: line),
                        ),
                      ),
                      _Sheet(
                        credit: credit,
                        isTight: room.die == 0,
                        child: child,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Picture extends StatelessWidget {
  const _Picture({required this.room, required this.inset, required this.line});

  final _Room room;
  final double inset;
  final String line;

  /// With large text the sheet needs the height.
  bool _hasDice(BuildContext context) => room.die > 0 && !isLargeText(context);

  @override
  Widget build(BuildContext context) => CustomMultiChildLayout(
    delegate: _PictureLayout(room, inset, hasDice: _hasDice(context)),
    children: [
      LayoutId(
        id: _Part.boards,
        child: Image.asset(
          'assets/sign_in/boards.webp',
          package: GameFonts.package,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
          frameBuilder: (context, picture, frame, wasThere) => wasThere
              ? picture
              : AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: Motion.of(context).fade,
                  child: picture,
                ),
        ),
      ),
      if (_hasDice(context)) ...[
        LayoutId(
          id: _Part.die,
          child: ExcludeSemantics(child: IdleDie(size: room.die)),
        ),
        LayoutId(
          id: _Part.otherDie,
          child: ExcludeSemantics(
            child: IdleDie(size: room.die, isSecond: true),
          ),
        ),
      ],
      LayoutId(
        id: _Part.name,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: Space.x12,
          children: [
            GameLogo(size: room.logo, isOneLine: room != _Room.plenty),
            if (room != _Room.little && !isLargeText(context))
              Text(
                line,
                textAlign: TextAlign.center,
                style: GameType.body(
                  FontSizes.bodyL,
                  weight: GameFonts.extraBold,
                  height: 1.3,
                ).copyWith(color: GameColors.onFelt),
              ),
          ],
        ),
      ),
    ],
  );
}

enum _Part { boards, die, otherDie, name }

/// The name on top and the boards under it. What doesn't fit of them goes
/// behind the sheet.
class _PictureLayout extends MultiChildLayoutDelegate {
  _PictureLayout(this.room, this.inset, {required this.hasDice});

  final _Room room;
  final double inset;
  final bool hasDice;

  /// Of the picture of the boards.
  static const _shape = 1500 / 870;
  static const double _widest = 620;

  @override
  void performLayout(Size size) {
    final name = layoutChild(
      _Part.name,
      BoxConstraints(maxWidth: math.max(0, size.width - 2 * Space.x16)),
    );
    final top = inset + (room == _Room.plenty ? Space.x18 : Space.x8);
    positionChild(_Part.name, Offset((size.width - name.width) / 2, top));

    final under = top + name.height + Space.x12;
    // A little wider than a phone, so that the outer boards run off it.
    final width = math.min(
      size.width * (room == _Room.plenty ? 1.24 : 1.08),
      _widest,
    );
    final height = width / _shape;
    layoutChild(_Part.boards, BoxConstraints.tight(Size(width, height)));
    // In the middle when there is height to spare.
    final spare = math.max<double>(0, size.height - under - height);
    final boards = under + spare / 2;
    positionChild(_Part.boards, Offset((size.width - width) / 2, boards));

    if (!hasDice) return;
    // At the front edge of the boards, and always in sight.
    final dice = math.min(boards + height * .97, size.height - Space.x16);
    for (final (part, x, y) in const [
      (_Part.die, .32, 0.0),
      (_Part.otherDie, .68, Space.x4),
    ]) {
      final die = layoutChild(part, const BoxConstraints());
      positionChild(
        part,
        Offset(
          (size.width - width) / 2 + width * x - die.width / 2,
          dice - die.height + y,
        ),
      );
    }
  }

  @override
  bool shouldRelayout(_PictureLayout old) =>
      old.room != room || old.inset != inset || old.hasDice != hasDice;
}

class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.credit,
    required this.isTight,
    required this.child,
  });

  final String credit;

  /// Every bit of height counts: less padding, and no credit.
  final bool isTight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(Radii.sheet),
        ),
        boxShadow: Shadows.sheet,
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(bottom: isTight ? Space.x8 : Space.x12),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: GamePage.narrow),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                Space.x18,
                isTight ? Space.x14 : Space.x18,
                Space.x18,
                0,
              ),
              child: DefaultTextStyle.merge(
                style: GameType.body(FontSizes.base).copyWith(color: c.ink),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    child,
                    if (!isTight)
                      Padding(
                        padding: const EdgeInsets.only(top: Space.x12),
                        child: Text(
                          credit,
                          textAlign: TextAlign.center,
                          style: GameType.body(
                            FontSizes.small,
                            weight: GameFonts.bold,
                          ).copyWith(color: c.muted),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
