import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/breakpoints.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// The icons of the sign-in page, which the web app doesn't have.
abstract final class SignInIcons {
  static const mail = GameIconData(
    stroke:
        'M5 5.5h14a2 2 0 0 1 2 2v9a2 2 0 0 1 -2 2h-14a2 2 0 0 1 -2 -2v-9'
        'a2 2 0 0 1 2 -2z M3.5 7.5l8.5 6 8.5-6',
  );
  static const phone = GameIconData(
    stroke:
        'M8 2.5h8a2 2 0 0 1 2 2v15a2 2 0 0 1 -2 2h-8a2 2 0 0 1 -2 -2v-15'
        'a2 2 0 0 1 2 -2z M11 18h2',
  );
  static const paste = GameIconData(
    stroke:
        'M9.5 3h5v3.5h-5z M9.5 4.5h-2a2 2 0 0 0 -2 2v12.5a2 2 0 0 0 2 2'
        'h9a2 2 0 0 0 2 -2v-12.5a2 2 0 0 0 -2 -2h-2',
  );
}

/// What the sheet is for, in two lines that take little height.
class SignInHeading extends StatelessWidget {
  const SignInHeading({
    required this.title,
    required this.body,
    this.strong,
    this.action,
    super.key,
  });

  final String title;
  final String body;

  /// The part of [body] in bold, such as an address.
  final String? strong;

  /// After [body], such as a link to change it.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final style = GameType.body(
      FontSizes.bodyL,
      height: 1.4,
    ).copyWith(color: c.muted);
    final at = strong == null ? -1 : body.indexOf(strong!);
    final words = Text.rich(
      at < 0
          ? TextSpan(text: body)
          : TextSpan(
              children: [
                TextSpan(text: body.substring(0, at)),
                TextSpan(
                  text: strong,
                  style: TextStyle(
                    color: c.ink,
                    fontWeight: GameFonts.extraBold,
                  ),
                ),
                TextSpan(text: body.substring(at + strong!.length)),
              ],
            ),
      style: style,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: GameType.display(FontSizes.h2L).copyWith(color: c.ink),
          ),
        ),
        if (action case final action?)
          Row(
            spacing: Space.x8,
            children: [
              Expanded(child: words),
              action,
            ],
          )
        else
          Padding(
            padding: const EdgeInsets.only(top: Space.x4, bottom: Space.x12),
            child: words,
          ),
      ],
    );
  }
}

/// Two things to do that matter as much, beside each other. One under the
/// other when the text is large or the phone is very narrow.
class ButtonPair extends StatelessWidget {
  const ButtonPair(this.first, this.second, {super.key});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) =>
      isLargeText(context) ||
          MediaQuery.sizeOf(context).width < Breakpoints.tiny
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x8,
          children: [first, second],
        )
      : Row(
          spacing: Space.x10,
          children: [
            Expanded(child: first),
            Expanded(child: second),
          ],
        );
}
