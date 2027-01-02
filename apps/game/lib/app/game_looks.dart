import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

extension GameLooks on GameKind {
  /// Its picture and colours.
  GameLook get look => switch (this) {
    GameKind.doubleSix => GameLook.doubleSix,
    GameKind.snakes => GameLook.snakes,
    GameKind.carrom => GameLook.carrom,
    GameKind.kat => GameLook.kat,
    GameKind.ludo => GameLook.ludo,
    GameKind.ticTacToe => GameLook.ticTacToe,
    GameKind.rung => GameLook.rung,
    GameKind.callBreak => GameLook.callBreak,
    GameKind.bluff => GameLook.bluff,
    GameKind.archery => GameLook.archery,
  };

  /// More than two can put coins in, so the pot may grow past twice the entry.
  bool get canPotGrow => this != GameKind.kat && this != GameKind.ticTacToe;
}
