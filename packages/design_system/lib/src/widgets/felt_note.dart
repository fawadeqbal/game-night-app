import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// `.tpnote`: a quiet line on the felt.
class FeltNote extends StatelessWidget {
  const FeltNote(this.text, {super.key});

  final String text;

  static const _ink = Color(0xD9FFFFFF);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: GameType.body(
      FontSizes.label,
      weight: GameFonts.bold,
    ).copyWith(color: _ink),
  );
}
