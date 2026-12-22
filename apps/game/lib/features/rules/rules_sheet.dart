import 'package:flutter/widgets.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/features/rules/rules_editor.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Changes the rules of a game. Nothing changes until the player saves them.
Future<void> showRulesSheet(
  BuildContext context, {
  required GameRules rules,
  required ValueChanged<GameRules> onSaved,
  bool isOffline = false,
}) => showGameSheet(
  context,
  builder: (_) =>
      _RulesSheet(rules: rules, onSaved: onSaved, isOffline: isOffline),
);

class _RulesSheet extends StatefulWidget {
  const _RulesSheet({
    required this.rules,
    required this.onSaved,
    required this.isOffline,
  });

  final GameRules rules;
  final ValueChanged<GameRules> onSaved;
  final bool isOffline;

  @override
  State<_RulesSheet> createState() => _RulesSheetState();
}

class _RulesSheetState extends State<_RulesSheet> {
  late GameRules _rules = widget.rules;

  void _save() {
    Navigator.of(context).pop();
    widget.onSaved(_rules);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final game = _rules.game;
    return GameSheet(
      title: words.customizeRules,
      onClose: () => Navigator.of(context).pop(),
      dock: GameButton(
        label: words.saveRules,
        kind: GameButtonKind.gold,
        onPressed: _save,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.x16,
        children: [
          Row(
            spacing: Space.x8,
            children: [
              GameArt(game.look, width: 32),
              Expanded(child: SheetSubject(words.gameName(game))),
            ],
          ),
          RulesEditor(
            rules: _rules,
            isOffline: widget.isOffline,
            onChanged: (rules) => setState(() => _rules = rules),
          ),
        ],
      ),
    );
  }
}
