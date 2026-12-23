import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/code_letters.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/friends/qr.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Joining a friend's room or tournament by its code or link.
Future<void> showJoinSheet(BuildContext context) =>
    showGameSheet(context, builder: (_) => const _JoinSheet());

class _JoinSheet extends ConsumerStatefulWidget {
  const _JoinSheet();

  @override
  ConsumerState<_JoinSheet> createState() => _JoinSheetState();
}

class _JoinSheetState extends ConsumerState<_JoinSheet> {
  final _code = TextEditingController();
  bool _isWrong = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _join() {
    final code = JoinCode.of(_code.text);
    if (!JoinCode.isValid(code)) return setState(() => _isWrong = true);
    AppNavigation.of(context).open(AppScreen.join.location(code));
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return GameSheet(
      title: words.joinTitle,
      onClose: () => Navigator.of(context).pop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Lead(words.joinBody),
          GameField(
            isCode: true,
            label: words.joinCodeLabel,
            controller: _code,
            hint: 'ABC123',
            autofocus: true,
            action: TextInputAction.go,
            capitalization: TextCapitalization.characters,
            formatters: const [CodeLetters()],
            onSubmitted: _join,
          ),
          if (_isWrong) Notice(words.joinCodeWrong),
          GameButton(
            label: words.join,
            kind: GameButtonKind.gold,
            onPressed: _join,
          ),
          const SizedBox(height: Space.x10),
          if (!ref.watch(servicesProvider).isInBrowser) ...[
            const ScanButton(),
            const SizedBox(height: Space.x10),
            GameButton(
              label: words.titleNearby,
              kind: GameButtonKind.secondary,
              fullWidth: true,
              icon: const GameIcon(GameIcons.cupUsers),
              onPressed: () =>
                  AppNavigation.of(context).open(AppScreen.nearby.path),
            ),
            const SizedBox(height: Space.x10),
          ],
          GameButton(
            label: words.browseOpenRooms,
            kind: GameButtonKind.secondary,
            fullWidth: true,
            icon: const GameIcon(GameIcons.resultGlobe),
            onPressed: () =>
                AppNavigation.of(context).open(AppScreen.openRooms.path),
          ),
        ],
      ),
    );
  }
}
