import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Tic tac toe as this room plays it.
List<RuleStep> ticTacToeHowTo(TicTacToeRules rules, AppLocalizations words) => [
  RuleStep(
    picture: const TicTacToePicture('100210021'),
    title: words.howTttRowTitle,
    text: words.howTttRow,
  ),
  RuleStep(
    picture: const TicTacToePicture('100020000'),
    title: words.howTttTurnTitle,
    text: words.howTttTurn,
  ),
  RuleStep(
    picture: const TicTacToePicture('121122211'),
    title: words.howTttDrawTitle,
    text: words.howTttDraw,
  ),
  RuleStep(
    picture: const TicTacToeSign(TicTacToeMark.x, size: 40),
    title: words.howTttSwapTitle,
    text: words.howTttSwap,
  ),
  if (rules.timer > 0)
    RuleStep(
      picture: const GameIcon(GameIcons.clock),
      title: words.howMoveClockTitle('${rules.timer}'),
      text: words.howMoveClock,
    ),
];
