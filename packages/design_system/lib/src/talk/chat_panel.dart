import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.chats`: the chat's short sheet, so the board stays in view. The messages
/// give up their room first when the keyboard comes up.
class ChatPanel extends StatelessWidget {
  const ChatPanel({
    required this.title,
    required this.subtitle,
    required this.lines,
    required this.hint,
    required this.emoji,
    required this.stickersKey,
    required this.form,
    required this.onClose,
    this.tray,
    super.key,
  });

  final String title;
  final String subtitle;

  /// `ChatLine`s, oldest first.
  final List<Widget> lines;

  /// In place of the lines while there are none.
  final String hint;

  /// `TalkKey`s in a row that scrolls.
  final List<Widget> emoji;

  /// Stays in view at the end of that row.
  final Widget stickersKey;

  /// What the [stickersKey] opens.
  final Widget? tray;
  final Widget form;
  final VoidCallback onClose;

  static const double _tallest = 500;
  static const double _trayHeight = 148;
  static const double _side = Space.x14;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final height = MediaQuery.sizeOf(context).height;
    return SheetSurface(
      maxHeight: (height * (tray == null ? .58 : .7)).clamp(0, _tallest),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.x12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Title(title, subtitle, onClose: onClose),
            Flexible(
              child: Container(
                height: (height * .24).clamp(0, 210),
                margin: const EdgeInsets.symmetric(horizontal: _side),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: mixOklab(c.soft, c.card, .55),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: lines.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(Space.x10),
                        child: Text(
                          hint,
                          style: GameType.body(FontSizes.body)
                              .copyWith(color: c.muted),
                        ),
                      )
                    : Align(
                        alignment: Alignment.topCenter,
                        // From the newest, so that is what stays in view.
                        child: ListView.separated(
                          reverse: true,
                          shrinkWrap: true,
                          padding: const EdgeInsets.all(Space.x8),
                          itemCount: lines.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: Space.x4),
                          itemBuilder: (_, at) => lines[lines.length - 1 - at],
                        ),
                      ),
              ),
            ),
            const SizedBox(height: Space.x4),
            Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsetsDirectional.only(
                      start: _side - Space.x3,
                    ),
                    child: Row(children: emoji),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: _side - Space.x3,
                  ),
                  child: stickersKey,
                ),
              ],
            ),
            if (tray case final tray?)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: _trayHeight),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: _side),
                  child: tray,
                ),
              ),
            const SizedBox(height: Space.x4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: _side),
              child: form,
            ),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.title, this.subtitle, {required this.onClose});

  final String title;
  final String subtitle;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: Space.x16, end: 2),
      child: Row(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: Space.x8,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: GameType.display(FontSizes.h2)
                        .copyWith(color: c.ink),
                  ),
                ),
                Flexible(
                  child: Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GameType.body(
                      FontSizes.dock,
                      weight: GameFonts.extraBold,
                    ).copyWith(color: c.muted),
                  ),
                ),
              ],
            ),
          ),
          SheetCloseButton(onTap: onClose, size: 36),
        ],
      ),
    );
  }
}
