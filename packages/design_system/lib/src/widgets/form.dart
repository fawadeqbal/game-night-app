import 'package:flutter/services.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

const _hint = Color(0xFF757575);
const _clear = Color(0x00000000);

/// `label.f` with its `.in`: a line of text with its name above.
class GameField extends StatelessWidget {
  const GameField({
    required this.label,
    required this.controller,
    this.focusNode,
    this.hint,
    this.autofocus = false,
    this.enabled = true,
    this.maxLength,
    this.keyboard,
    this.action,
    this.autofill = const [],
    this.capitalization = TextCapitalization.none,
    this.onSubmitted,
    this.onChanged,
    this.formatters = const [],
    this.isCode = false,
    this.isBare = false,
    this.icon,
    this.leading,
    this.lines = (1, 1),
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String? hint;
  final List<TextInputFormatter> formatters;

  /// `.codein`: a code friends share, in big letters without a label above.
  final bool isCode;

  /// In a card of its own: only the box, without a label above.
  final bool isBare;

  /// At the end of the line.
  final GameIconData? icon;

  /// At the start of it, saying what goes in without a label above.
  final GameIconData? leading;

  /// How high the box is, and how high it gets for a long text. With more than
  /// one the keyboard makes new lines, and sending needs a button.
  final (int, int) lines;
  final bool autofocus;
  final bool enabled;
  final int? maxLength;
  final TextInputType? keyboard;
  final TextInputAction? action;
  final Iterable<String> autofill;
  final TextCapitalization capitalization;
  final VoidCallback? onSubmitted;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isPlain = isCode || keyboard == TextInputType.emailAddress;
    final style = isCode
        ? GameType.display(FontSizes.h1L, letterSpacing: .2)
        : GameType.body(
            FontSizes.base,
            weight: isBare ? GameFonts.extraBold : GameFonts.bold,
          );
    return Padding(
      padding: EdgeInsets.only(bottom: isBare ? 0 : Space.x14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x6,
        children: [
          if (!isCode && !isBare)
            ExcludeSemantics(
              child: Text(
                label,
                style: GameType.body(
                  FontSizes.bodyL,
                  weight: GameFonts.extraBold,
                ).copyWith(color: c.ink),
              ),
            ),
          Semantics(
            label: label,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: autofocus,
              enabled: enabled,
              minLines: lines.$1,
              maxLines: lines.$2,
              keyboardType:
                  keyboard ?? (lines.$2 > 1 ? TextInputType.multiline : null),
              textInputAction: action,
              autofillHints: autofill,
              textCapitalization: capitalization,
              autocorrect: !isPlain,
              enableSuggestions: !isPlain,
              textAlign: isCode ? TextAlign.center : TextAlign.start,
              inputFormatters: [
                ...formatters,
                if (maxLength != null)
                  LengthLimitingTextInputFormatter(maxLength),
              ],
              onChanged: onChanged,
              onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
              cursorColor: c.accent,
              style: style.copyWith(color: c.ink),
              decoration: _box(
                c,
                hint: hint,
                hintStyle: style.copyWith(color: isCode ? c.line : _hint),
                padding: (HitTarget.input - FontSizes.base * 1.5) / 2,
                icon: icon,
                leading: leading,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration _box(
  GameColors c, {
  required TextStyle hintStyle,
  required double padding,
  String? hint,
  GameIconData? icon,
  GameIconData? leading,
}) {
  OutlineInputBorder edge(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(Radii.input),
    borderSide: BorderSide(color: color, width: 2),
  );
  return InputDecoration(
    isDense: true,
    contentPadding: EdgeInsets.symmetric(
      horizontal: Space.x14,
      vertical: padding,
    ),
    hintText: hint,
    hintStyle: hintStyle,
    suffixIcon: icon == null
        ? null
        : Padding(
            padding: const EdgeInsetsDirectional.only(end: Space.x14),
            child: GameIcon(icon, size: 20, color: c.muted),
          ),
    prefixIcon: leading == null
        ? null
        : Padding(
            padding: const EdgeInsetsDirectional.only(
              start: Space.x14,
              end: Space.x8,
            ),
            child: GameIcon(leading, size: 20, color: c.muted),
          ),
    prefixIconConstraints: const BoxConstraints(),
    suffixIconConstraints: const BoxConstraints(),
    filled: false,
    fillColor: _clear,
    enabledBorder: edge(c.line),
    disabledBorder: edge(c.line),
    focusedBorder: edge(c.accent),
  );
}
